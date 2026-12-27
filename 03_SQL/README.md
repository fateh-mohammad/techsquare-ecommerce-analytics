# TechSquare E-Commerce Analytics — SQL Scripts

These are the two cleaned SQL scripts prepared from the two SQL files supplied for the project.

## Files and run order

1. `01_Exploration_Data_Quality_Business_Analysis.sql`
   - Source-table null and duplicate checks
   - Business questions: monthly transaction value, category performance, year-over-year category comparison, payment methods, and brand ranking
   - Consolidated-table validation, transaction-flag analysis, and financial anomaly checks

2. `02_Create_Analysis_Views.sql`
   - Creates the six reusable views used by the Power BI analysis:
     - `vw_Historical_Customer_Value`
     - `vw_RFM_Segmentation`
     - `vw_Customer_Retention`
     - `vw_Cohort_Retention`
     - `vw_Product_Profitability`
     - `vw_Discount_Profitability`

## Prerequisites

- SQL Server database: `DB_E_COMMERCE`
- Source tables: `customer_detail`, `order_detail`, `payment_detail`, and `sku_detail`
- Consolidated table: `dbo.ECOMMERCE_SALES_DATA`

The two supplied files do not contain the complete ETL statement that creates `dbo.ECOMMERCE_SALES_DATA`; these scripts therefore assume that table has already been created.

## Important cleanup decisions

- Removed the unconditional `CREATE DATABASE` command so the script does not fail when the database already exists.
- Removed exploratory `SELECT *` dumps and duplicate alternative query attempts.
- Removed `UPDATE` and `ALTER TABLE` statements that modified the source `order_detail` table.
- Corrected two missing SQL comment markers in the source notes.
- Kept the source analysis logic and the six view definitions.
- Removed a diagnostic query that referenced `SUM(Profit)`, because `Profit` is not a documented column in `ECOMMERCE_SALES_DATA`.
- The brand/category results are data-dependent; run the queries to obtain current results.

## Before running

Open each `.sql` file in SQL Server Management Studio (SSMS), confirm the database and table names match your environment, then execute in the order above. The first script contains exploratory queries and can be run more than once. The second uses `CREATE OR ALTER VIEW`.
