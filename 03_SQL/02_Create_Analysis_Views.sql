/*
    TECHSQUARE E-COMMERCE ANALYTICS
    02_Create_Analysis_Views.sql

    Purpose:
    Create the six reusable SQL Server views used by the Power BI report.

    Prerequisite:
    dbo.ECOMMERCE_SALES_DATA must already exist in DB_E_COMMERCE.

    Notes:
    - CREATE OR ALTER VIEW requires SQL Server 2016 SP1 or later.
    - RFM recency uses the fixed project snapshot date 2022-12-08.
    - Product and discount profitability assume COGS is a per-unit cost.
    - The original trailing diagnostic query referenced a Profit column that
      is not present in the documented consolidated table; it was removed.
*/

USE DB_E_COMMERCE;
GO

/* 1. Historical Customer Value
   Order-level revenue is aggregated first because an order can contain
   multiple product-line rows. This is historical value, not predictive CLV.
*/

CREATE OR ALTER VIEW dbo.vw_Historical_Customer_Value
AS
WITH Order_Level AS
(
    SELECT
        CUSTOMER_ID,
        ID,
        ORDER_DATE,
        SUM(CAST(AFTER_DISCOUNT AS DECIMAL(20,2))) AS Order_Revenue
    FROM dbo.ECOMMERCE_SALES_DATA
    WHERE IS_VALID = 1
    GROUP BY CUSTOMER_ID, ID, ORDER_DATE
)
SELECT
    CUSTOMER_ID,
    COUNT(*) AS Total_Orders,
    SUM(Order_Revenue) AS Total_Revenue,
    AVG(Order_Revenue) AS Average_Order_Value,
    MIN(ORDER_DATE) AS First_Purchase,
    MAX(ORDER_DATE) AS Last_Purchase
FROM Order_Level
GROUP BY CUSTOMER_ID;
GO

/* 2. RFM Customer Segmentation
   Frequency bands preserve the corrected business thresholds.
*/
CREATE OR ALTER VIEW dbo.vw_RFM_Segmentation
AS
WITH Order_Level AS
(
    SELECT
        CUSTOMER_ID,
        ID,
        ORDER_DATE,
        SUM(CAST(AFTER_DISCOUNT AS DECIMAL(20,2))) AS Order_Revenue
    FROM dbo.ECOMMERCE_SALES_DATA
    WHERE IS_VALID = 1
    GROUP BY CUSTOMER_ID, ID, ORDER_DATE
),
Customer_RFM AS
(
    SELECT
        CUSTOMER_ID,
        DATEDIFF(DAY, MAX(ORDER_DATE), CAST('2022-12-08' AS DATE)) AS Recency_Days,
        COUNT(*) AS Frequency,
        SUM(Order_Revenue) AS Monetary
    FROM Order_Level
    GROUP BY CUSTOMER_ID
),
RFM_Scores AS
(
    SELECT
        *,
        6 - NTILE(5) OVER (ORDER BY Recency_Days DESC) AS R_Score,
        CASE
            WHEN Frequency = 1 THEN 1
            WHEN Frequency BETWEEN 2 AND 3 THEN 2
            WHEN Frequency BETWEEN 4 AND 5 THEN 3
            WHEN Frequency BETWEEN 6 AND 10 THEN 4
            ELSE 5
        END AS F_Score,
        NTILE(5) OVER (ORDER BY Monetary ASC) AS M_Score
    FROM Customer_RFM
),
Customer_Segments AS
(
    SELECT
        *,
        CASE
            WHEN R_Score >= 4 AND F_Score >= 4 AND M_Score >= 4
                THEN 'Champions'
            WHEN R_Score >= 3 AND F_Score >= 4
                THEN 'Loyal Customers'
            WHEN R_Score >= 4 AND F_Score BETWEEN 2 AND 3
                THEN 'Potential Loyalists'
            WHEN R_Score = 5 AND F_Score = 1
                THEN 'New Customers'
            WHEN R_Score BETWEEN 2 AND 3 AND F_Score >= 2
                THEN 'Needs Attention'
            WHEN R_Score <= 2 AND F_Score >= 3
                THEN 'At Risk'
            WHEN R_Score = 1 AND F_Score <= 2
                THEN 'Lost Customers'
            ELSE 'Hibernating'
        END AS Customer_Segment
    FROM RFM_Scores
)
SELECT
    CUSTOMER_ID,
    Recency_Days,
    Frequency,
    Monetary,
    R_Score,
    F_Score,
    M_Score,
    CONCAT(R_Score, F_Score, M_Score) AS RFM_Score,
    Customer_Segment
FROM Customer_Segments;
GO

/* 3. Customer Retention and Repeat Purchase Summary */

CREATE OR ALTER VIEW dbo.vw_Customer_Retention
AS
WITH Customer_Orders AS
(
    SELECT
        CUSTOMER_ID,
        COUNT(DISTINCT ID) AS Total_Orders
    FROM dbo.ECOMMERCE_SALES_DATA
    WHERE IS_VALID = 1
    GROUP BY CUSTOMER_ID
)
SELECT
    COUNT(*) AS Total_Customers,
    SUM(CASE WHEN Total_Orders > 1 THEN 1 ELSE 0 END) AS Repeat_Customers,
    SUM(CASE WHEN Total_Orders = 1 THEN 1 ELSE 0 END) AS One_Time_Customers,
    CAST(
        100.0 * SUM(CASE WHEN Total_Orders > 1 THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS Repeat_Purchase_Rate,
    CAST(
        100.0 * SUM(CASE WHEN Total_Orders = 1 THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS One_Time_Purchase_Rate
FROM Customer_Orders;
GO

/* 4. Monthly Cohort Retention
   Monthly activity retention: a customer is counted in a month if they
   made a valid purchase in that month. Returning after a skipped month
   is counted as active in the later month.
*/
CREATE OR ALTER VIEW dbo.vw_Cohort_Retention
AS
WITH Customer_First_Purchase AS
(
    SELECT
        CUSTOMER_ID,
        MIN(ORDER_DATE) AS First_Purchase_Date
    FROM dbo.ECOMMERCE_SALES_DATA
    WHERE IS_VALID = 1
    GROUP BY CUSTOMER_ID
),
Customer_Cohorts AS
(
    SELECT
        CUSTOMER_ID,
        DATEFROMPARTS(
            YEAR(First_Purchase_Date),
            MONTH(First_Purchase_Date),
            1
        ) AS Cohort_Month
    FROM Customer_First_Purchase
),
Monthly_Activity AS
(
    SELECT DISTINCT
        CUSTOMER_ID,
        DATEFROMPARTS(
            YEAR(ORDER_DATE),
            MONTH(ORDER_DATE),
            1
        ) AS Activity_Month
    FROM dbo.ECOMMERCE_SALES_DATA
    WHERE IS_VALID = 1
),
Cohort_Activity AS
(
    SELECT
        C.Cohort_Month,
        M.Activity_Month,
        DATEDIFF(MONTH, C.Cohort_Month, M.Activity_Month) AS Cohort_Index,
        COUNT(DISTINCT C.CUSTOMER_ID) AS Active_Customers
    FROM Customer_Cohorts AS C
    INNER JOIN Monthly_Activity AS M
        ON C.CUSTOMER_ID = M.CUSTOMER_ID
    GROUP BY
        C.Cohort_Month,
        M.Activity_Month
),
Cohort_Size AS
(
    SELECT
        Cohort_Month,
        COUNT(*) AS Total_Customers
    FROM Customer_Cohorts
    GROUP BY Cohort_Month
)
SELECT
    A.Cohort_Month,
    A.Activity_Month,
    A.Cohort_Index,
    S.Total_Customers,
    A.Active_Customers,
    CAST(
        100.0 * A.Active_Customers / NULLIF(S.Total_Customers, 0)
        AS DECIMAL(10,2)
    ) AS Retention_Rate
FROM Cohort_Activity AS A
INNER JOIN Cohort_Size AS S
    ON A.Cohort_Month = S.Cohort_Month;
GO

/* 5. Product Profitability
   Assumption retained from the original analysis:
   COGS is cost per unit, so total cost = COGS * QTY_ORDERED.
*/
CREATE OR ALTER VIEW dbo.vw_Product_Profitability
AS
WITH Product_Performance AS
(
    SELECT
        SKU_NAME,
        CATEGORY,
        BRAND,
        SUM(QTY_ORDERED) AS Units_Sold,
        SUM(CAST(AFTER_DISCOUNT AS DECIMAL(20,2))) AS Total_Revenue,
        SUM(CAST(COGS AS DECIMAL(20,2)) * QTY_ORDERED) AS Total_Cost
    FROM dbo.ECOMMERCE_SALES_DATA
    WHERE IS_VALID = 1
    GROUP BY
        SKU_NAME,
        CATEGORY,
        BRAND
)
SELECT
    SKU_NAME,
    CATEGORY,
    BRAND,
    Units_Sold,
    Total_Revenue,
    Total_Cost,
    Total_Revenue - Total_Cost AS Total_Profit,
    CAST(
        100.0 * (Total_Revenue - Total_Cost)
        / NULLIF(Total_Revenue, 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percentage
FROM Product_Performance;
GO

/* 6. Discount vs Profitability */
CREATE OR ALTER VIEW dbo.vw_Discount_Profitability
AS
WITH Discount_Analysis AS
(
    SELECT
        CASE
            WHEN DISCOUNT_AMOUNT = 0 THEN 'No Discount'
            WHEN DISCOUNT_AMOUNT <= 1000 THEN 'Low Discount'
            WHEN DISCOUNT_AMOUNT <= 5000 THEN 'Medium Discount'
            ELSE 'High Discount'
        END AS Discount_Bucket,
        COUNT(*) AS Total_Transactions,
        SUM(QTY_ORDERED) AS Units_Sold,
        SUM(CAST(BEFORE_DISCOUNT AS DECIMAL(20,2))) AS Gross_Revenue,
        SUM(CAST(DISCOUNT_AMOUNT AS DECIMAL(20,2))) AS Total_Discount,
        SUM(CAST(AFTER_DISCOUNT AS DECIMAL(20,2))) AS Net_Revenue,
        SUM(CAST(COGS AS DECIMAL(20,2)) * QTY_ORDERED) AS Total_Cost
    FROM dbo.ECOMMERCE_SALES_DATA
    WHERE IS_VALID = 1
    GROUP BY
        CASE
            WHEN DISCOUNT_AMOUNT = 0 THEN 'No Discount'
            WHEN DISCOUNT_AMOUNT <= 1000 THEN 'Low Discount'
            WHEN DISCOUNT_AMOUNT <= 5000 THEN 'Medium Discount'
            ELSE 'High Discount'
        END
)
SELECT
    Discount_Bucket,
    Total_Transactions,
    Units_Sold,
    Gross_Revenue,
    Total_Discount,
    Net_Revenue,
    Total_Cost,
    Net_Revenue - Total_Cost AS Total_Profit,
    CAST(
        100.0 * (Net_Revenue - Total_Cost)
        / NULLIF(Net_Revenue, 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percentage
FROM Discount_Analysis;
GO


/* Optional validation: run these after the views are created. */
SELECT TOP (10) * FROM dbo.vw_Historical_Customer_Value;
SELECT TOP (10) * FROM dbo.vw_RFM_Segmentation;
SELECT * FROM dbo.vw_Customer_Retention;
SELECT TOP (20) * FROM dbo.vw_Cohort_Retention ORDER BY Cohort_Month, Cohort_Index;
SELECT TOP (10) * FROM dbo.vw_Product_Profitability ORDER BY Total_Profit DESC;
SELECT * FROM dbo.vw_Discount_Profitability;
