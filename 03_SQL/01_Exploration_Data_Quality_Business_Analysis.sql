/*
    TECHSQUARE E-COMMERCE ANALYTICS
    01_Exploration_Data_Quality_Business_Analysis.sql

    Purpose:
    Explore the source tables, assess data quality, and answer the
    business questions used in the e-commerce analysis.

    Run after the source tables and dbo.ECOMMERCE_SALES_DATA have been
    created in DB_E_COMMERCE.

    Notes:
    - This script is read-only; destructive UPDATE/ALTER statements were removed.
    - Repeated order IDs are inspected rather than automatically treated as duplicates.
    - Financial totals are cast to DECIMAL/BIGINT where needed to avoid INT overflow.
*/

USE DB_E_COMMERCE;
GO

/*
1.In 2021,In which month was the highest total transcation value (after discount) recorded?
2.In 2022, which category generated the highest transaction value?
3.Compare transcation values for each category in 2021 and 2022. Identify categories with increased or decreased transcation
4.Show the top 5 most popular payment method used in 2022(Based on total unique orders).
5.Rank the following 5 products by transcation value:Samsung, Apple,sony, huwaei, and lenovo.
*/

--1.In 2021,In which month was the highest total transcation value (after discount) recorded?

Select Month(order_date) as Month_number,
	   SUM(CAST(after_discount AS DECIMAL(20,2))) AS Total_Transcation
From order_detail
where Year(order_date)=2021 And is_valid=1
Group By Month(Order_date)
Order By Sum(after_discount) Desc ;



--ans:August has the highest total transaction

--2.In 2022, which category generated the highest transaction value?
Select sd.category ,
	   SUM(CAST(od.after_discount AS DECIMAL(20,2))) AS Total_transcation
From Order_Detail As od
Left Join Sku_detail As sd
On Od.sku_id=sd.id
Where Year(od.order_date)=2022 And od.is_valid=1
Group by sd.category 
Order by sum(od.after_discount)Desc;

--Result is returned by the query; interpret using the current dataset.


--3.Compare transcation values for each category in 2021 and 2022. 
--Identify categories with increased or decreased transcation

With Transaction_2021 As
(Select Sd.category,
	   SUM(CAST(od.after_discount AS DECIMAL(20,2))) AS total_transcation_2021
From  order_detail as od
left join Sku_detail as sd
On od.sku_id=sd.id
Where od.is_valid=1 and Year(od.order_date)=2021 
Group By sd.category),
Transaction_2022 As 
(Select Sd.category,
	   SUM(CAST(od.after_discount AS DECIMAL(20,2))) AS total_transcation_2022
From  order_detail as od
left join Sku_detail as sd
On od.sku_id=sd.id
Where od.is_valid=1 and Year(od.order_date)=2022 
Group By sd.category
)
SELECT
    COALESCE(T1.category, T2.category) AS category,
    T1.total_transcation_2021,
    T2.total_transcation_2022,
    COALESCE(T2.total_transcation_2022, 0) - COALESCE(T1.total_transcation_2021, 0) AS Difference_Value,
    CASE
        WHEN COALESCE(T2.total_transcation_2022, 0) > COALESCE(T1.total_transcation_2021, 0) THEN 'Increased'
        WHEN COALESCE(T2.total_transcation_2022, 0) < COALESCE(T1.total_transcation_2021, 0) THEN 'Decreased'
        ELSE 'No Change'
    END AS Status
From Transaction_2021 as T1
FULL OUTER JOIN Transaction_2022 as T2
    ON T1.category = T2.category;

--4.Show the top 5 most popular payment method used in 2022(Based on total unique orders).

Select Top 5 Pd.payment_method,
	Count(Distinct Od.id) As Unique_order_details 
From order_detail As Od
Left Join Payment_detail As Pd
On Od.Payment_id=Pd.id
Where Od.is_valid=1 And Year(od.order_Date)=2022
Group By Pd.payment_method
Order By Count(Distinct Od.id)Desc;

--The query returns the five most-used payment methods in 2022.

--5.Rank the following 5 products by transcation value:Samsung, Apple,sony, huwaei, and lenovo.

With Product_sales As (
Select Case
		 When Lower(sd.sku_name) Like '%samsung%' Then 'samsung'
	     When Lower(sd.sku_name) Like '%apple%'
		 Or Lower(sd.sku_name) Like '%iphone%'
		 Or Lower(sd.sku_name) Like '%macbook%' Then 'apple'
		 When Lower(sd.sku_name) Like '%sony%' Then 'sony'
		 When Lower(sd.sku_name) Like '%huawei%'Then 'huawei'
		 When Lower(sd.sku_name) Like '%lenovo%' Then 'Lenovo'
		 Else 'Other'
		End as Product_name,
	  SUM(CAST(od.after_discount AS DECIMAL(20,2))) AS transaction_value
From Order_detail as Od
Left Join Sku_detail as sd
On Od.Sku_id=Sd.id
Where od.is_valid=1
Group By Case
		 When Lower(sd.sku_name) Like '%samsung%' Then 'samsung'
	     When Lower(sd.sku_name) Like '%apple%'
		 Or Lower(sd.sku_name) Like '%iphone%'
		 Or Lower(sd.sku_name) Like '%macbook%' Then 'apple'
		 When Lower(sd.sku_name) Like '%sony%' Then 'sony'
		 When Lower(sd.sku_name) Like '%huawei%'Then 'huawei'
		 When Lower(sd.sku_name) Like '%lenovo%' Then 'Lenovo'
		 Else 'Other'
		End 
)
Select * 
From Product_sales 
Where Product_name <> 'Other'
Order By transaction_value Desc ;

--The query ranks the five requested brands by transaction value.

--Null/Duplicate values

--FINDING NULL VALUES?

--Customer Detail

Select Sum(Case When id Is null Then 1 else 0 End) as Id_null,
	   Sum(Case When registered_Date Is null Then 1 Else 0 End ) As Registered_date_null
From Customer_detail;	

--Payment detail

Select Sum(Case When id Is null Then 1 else 0 End) as Id_null,
	   Sum(Case When Payment_method Is null Then 1 Else 0 End ) As Payment_method_null
From Payment_Detail;	  

--Sku_detail

Select Sum(Case When id Is null Then 1 else 0 End) as Id_null,
	   Sum(Case When Sku_name Is null Then 1 Else 0 End ) As Sku_name_null,
	   Sum(Case When Base_price Is null then 1 Else 0 end) As Base_price_null,
	   Sum(Case When Cogs Is Null then 1 Else 0 End ) as Cogs_null,
	   Sum(Case When Category Is Null Then 1 Else 0 End ) As Category_null
From Sku_Detail;	

-- Order Detail

Select Sum( Case When Id is Null Then 1 else 0 End) As Id_Null,
	   Sum( Case When Customer_Id is Null Then 1 else 0 End) As Customer_Id_Null,
	   Sum( Case When Order_Date is Null Then 1 else 0 End) As Order_Date_Null,
	   Sum( Case When Sku_Id is Null Then 1 else 0 End) As Sku_Id_Null,
	   Sum( Case When Price is Null Then 1 else 0 End) As Price_Null,
	   Sum( Case When Qty_Ordered is Null Then 1 else 0 End) As Qty_Ordered_Null,
	   Sum( Case When Before_Discount is Null Then 1 else 0 End) As Before_Discount_Null ,
	   Sum( Case When Discount_amount is Null Then 1 else 0 End) As Discount_amount_Null,
	   Sum( Case When After_discount is Null Then 1 else 0 End) As After_discount_Null,
	   Sum( Case When IS_Gross is Null Then 1 else 0 End) As Is_Gross_Null,
	   Sum( Case When Is_Valid is Null Then 1 else 0 End) As Is_Valid_Null,
	   Sum( Case When Is_net is Null Then 1 else 0 End) As Is_Net_Null,
	   Sum( Case When Payment_Id is Null Then 1 else 0 End) As Payment_Id_Null
From Order_detail; 

--Finding Duplicates ?

--Sku_detail

SELECT ID,SKU_NAME,BASE_PRICE,COGS,CATEGORY,COUNT(*)
FROM SKU_DETAIL 
GROUP BY ID,SKU_NAME,BASE_PRICE,COGS,CATEGORY
HAVING COUNT(*) > 1;

--ORDER DETAIL

SELECT ID,CUSTOMER_ID,ORDER_DATE,SKU_ID,PRICE,QTY_ORDERED,
	   BEFORE_DISCOUNT,DISCOUNT_AMOUNT,AFTER_DISCOUNT,
	   IS_GROSS,IS_VALID,IS_NET,PAYMENT_ID,
       COUNT(*)
FROM ORDER_DETAIL
GROUP BY ID,CUSTOMER_ID,ORDER_DATE,SKU_ID,PRICE,QTY_ORDERED,
	   BEFORE_DISCOUNT,DISCOUNT_AMOUNT,AFTER_DISCOUNT,
	   IS_GROSS,IS_VALID,IS_NET,PAYMENT_ID
HAVING COUNT(*) > 1;

--CUSTOMER DETAIL

SELECT ID,REGISTERED_DATE,COUNT(*)
FROM CUSTOMER_DETAIL
GROUP BY ID,REGISTERED_DATE
HAVING COUNT(*) > 1;

--PAYMENT DETAIL

SELECT ID,PAYMENT_METHOD,COUNT(*)
FROM PAYMENT_DETAIL 
GROUP BY ID,PAYMENT_METHOD 
HAVING COUNT(*) > 1;

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'ecommerce_sales_data'
ORDER BY ORDINAL_POSITION;

SELECT COUNT(*) AS Total_Rows
FROM ECOMMERCE_SALES_DATA;

--2. First, let's validate the data

--Query 1 — Total records and customers?

SELECT
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT CUSTOMER_ID) AS Unique_Customers,
    COUNT(DISTINCT ID) AS Unique_Transactions
FROM ECOMMERCE_SALES_DATA;

--Query 2 — Date range

SELECT
    MIN(ORDER_DATE) AS First_Order,
    MAX(ORDER_DATE) AS Last_Order
FROM ECOMMERCE_SALES_DATA;

--Query 3 — Transaction flags

SELECT
    IS_GROSS,
    IS_VALID,
    IS_NET,
    COUNT(*) AS Record_Count
FROM ECOMMERCE_SALES_DATA
GROUP BY IS_GROSS, IS_VALID, IS_NET
ORDER BY Record_Count DESC;

--Investigate duplicate IDs

SELECT
    ID,
    COUNT(*) AS Occurrences
FROM ECOMMERCE_SALES_DATA
GROUP BY ID
HAVING COUNT(*) > 1
ORDER BY Occurrences DESC;

SELECT
    IS_NET,
    COUNT(*) AS Records,
    SUM(AFTER_DISCOUNT) AS Total_Revenue
FROM ECOMMERCE_SALES_DATA
WHERE IS_VALID = 1
GROUP BY IS_NET;

--This lets us inspect repeated order IDs and determine whether they represent multiple products or actual duplicate records.

--When SQL Server performs SUM() on an INT column, the result is also an INT.
--Your total exceeds the INT limit (2,147,483,647), causing Arithmetic Overflow.

SELECT
    IS_GROSS,
    IS_VALID,
    IS_NET,
    COUNT(*) AS Records,
    SUM(CAST(BEFORE_DISCOUNT AS BIGINT)) AS Before_Discount,
    SUM(CAST(DISCOUNT_AMOUNT AS DECIMAL(20,2))) AS Discount,
    SUM(CAST(AFTER_DISCOUNT AS DECIMAL(20,2))) AS After_Discount
FROM ECOMMERCE_SALES_DATA
GROUP BY
    IS_GROSS,
    IS_VALID,
    IS_NET
ORDER BY
    IS_GROSS,
    IS_VALID,
    IS_NET;

--Check the discount calculation,I noticed that the grouped totals don't reconcile perfectly with:
--BEFORE_DISCOUNT - DISCOUNT_AMOUNT = AFTER_DISCOUNT
--Lets inspect individual records before deciding which revenue figure to use.

SELECT TOP 20
    ID,
    PRICE,
    QTY_ORDERED,
    BEFORE_DISCOUNT,
    DISCOUNT_AMOUNT,
    AFTER_DISCOUNT,

CAST(BEFORE_DISCOUNT AS DECIMAL(20,2))
    - CAST(DISCOUNT_AMOUNT AS DECIMAL(20,2)) AS EXPECTED_AFTER_DISCOUNT,

CAST(AFTER_DISCOUNT AS DECIMAL(20,2))
    - (
        CAST(BEFORE_DISCOUNT AS DECIMAL(20,2))
        - CAST(DISCOUNT_AMOUNT AS DECIMAL(20,2))
      ) AS DIFFERENCE

FROM ECOMMERCE_SALES_DATA

WHERE ABS(
    CAST(AFTER_DISCOUNT AS DECIMAL(20,2))
    - (
        CAST(BEFORE_DISCOUNT AS DECIMAL(20,2))
        - CAST(DISCOUNT_AMOUNT AS DECIMAL(20,2))
      )
) > 0.01

ORDER BY ABS(
    CAST(AFTER_DISCOUNT AS DECIMAL(20,2))
    - (
        CAST(BEFORE_DISCOUNT AS DECIMAL(20,2))
        - CAST(DISCOUNT_AMOUNT AS DECIMAL(20,2))
      )
) DESC;

--Check whether this pattern occurs elsewhere

SELECT
    COUNT(*) AS Anomaly_Count,
    SUM(CASE WHEN IS_VALID = 0 THEN 1 ELSE 0 END) AS Invalid_Records,
    SUM(CASE WHEN IS_VALID = 1 THEN 1 ELSE 0 END) AS Valid_Records
FROM ECOMMERCE_SALES_DATA
WHERE DISCOUNT_AMOUNT = 0
  AND AFTER_DISCOUNT > BEFORE_DISCOUNT;

--Good. We found 3 records where the after-discount amount exceeds the before-discount amount despite zero discount.
-- 2 are marked invalid.
-- 1 is marked valid.
--This suggests the anomaly is uncommon, but the valid record deserves attention.
--Let's inspect all three records:

SELECT
    ID,
    CUSTOMER_ID,
    ORDER_DATE,
    PRICE,
    QTY_ORDERED,
    BEFORE_DISCOUNT,
    DISCOUNT_AMOUNT,
    AFTER_DISCOUNT,
    IS_VALID,
    IS_NET
FROM ECOMMERCE_SALES_DATA
WHERE DISCOUNT_AMOUNT = 0
  AND AFTER_DISCOUNT > BEFORE_DISCOUNT
ORDER BY IS_VALID DESC;


--Understand the transaction flags
--Before calculating customer lifetime value, we need to understand why some records are valid but not net.

SELECT TOP 15
    ID,
    CUSTOMER_ID,
    PRICE,
    COGS,
    QTY_ORDERED,
    BEFORE_DISCOUNT,
    DISCOUNT_AMOUNT,
    AFTER_DISCOUNT,
    IS_VALID,
    IS_NET
FROM ECOMMERCE_SALES_DATA
WHERE IS_VALID = 1
  AND IS_NET = 0
ORDER BY ORDER_DATE;

--Compare all three flag combinations
--Run this query to inspect the proportion of records with missing financial values:

SELECT
    IS_VALID,
    IS_NET,
    COUNT(*) AS Total_Records,

    SUM(CASE WHEN BEFORE_DISCOUNT IS NULL THEN 1 ELSE 0 END)
        AS Missing_Before_Discount,

    SUM(CASE WHEN AFTER_DISCOUNT IS NULL THEN 1 ELSE 0 END)
        AS Missing_After_Discount,

    SUM(CASE WHEN COGS IS NULL THEN 1 ELSE 0 END)
        AS Missing_COGS

FROM ECOMMERCE_SALES_DATA
GROUP BY IS_VALID, IS_NET
ORDER BY IS_VALID, IS_NET;

--Check whether IS_NET records contain different transaction patterns

SELECT
    IS_VALID,
    IS_NET,
    COUNT(*) AS Records,
    COUNT(DISTINCT ID) AS Unique_Orders,
    COUNT(DISTINCT CUSTOMER_ID) AS Unique_Customers,
    SUM(QTY_ORDERED) AS Total_Quantity
FROM ECOMMERCE_SALES_DATA
GROUP BY IS_VALID, IS_NET
ORDER BY IS_VALID, IS_NET;
