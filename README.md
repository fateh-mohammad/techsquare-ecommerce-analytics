# TechSquare E-Commerce Sales & Customer Intelligence

An end-to-end e-commerce analytics portfolio project using SQL Server, Python and Power BI.

## Repository structure

```text
TechSquare/
├── SQL/
│   ├── 01_Exploration_Data_Quality_Business_Analysis.sql
│   ├── 02_Create_Analysis_Views.sql
│   └── README.md
├── PowerBI/
│   └── <your final .pbix file>
├── Python/
│   ├── Customer Segmentation Data.csv
│   ├── ml_model.ipynb
│   └── Customer Segment.xls
├── Datasets/
│   ├── <original customer, order, payment and SKU files>
│   └── README.md
├── Dashboard_Preview/
│   └── TechSquare_Dashboard_Preview.pdf
├── Documentation/
│   ├── Project_Overview.md
│   ├── Data_Dictionary.md
│   ├── SQL_Methodology.md
│   ├── Dashboard_Insights.md
│   └── Business_Recommendations.md
└── README.md
```

## Project objective

Analyze sales, customer value, repeat purchasing, cohort retention, product profitability and discount effectiveness.

## Technology
- SQL Server
- Python (Pandas, scikit-learn, Jupyter Notebook)
- Power BI

## Dashboard pages
1. Executive Summary
2. Customer Intelligence
3. Customer Retention & Cohort Analysis
4. Product & Discount Profitability

## Headline results
| Metric | Reported result |
|---|---:|
| Valid customers | 2,864 |
| After-discount revenue | 3.67bn |
| Before-discount revenue | 4.00bn |
| Net profit | 820.24M |
| Profit margin | 22.35% |
| Executive Summary AOV | 930.70K |
| Repeat customers | 400 |
| Repeat purchase rate | 13.97% |
| One-time customers | 2,464 |
| Total units | 8,307 |
| Total discounts | 15.90M |

Customer Intelligence separately reports average customer revenue of 1.28M and average orders per customer of 1.38. These are page-specific measures and should not be confused with the Executive Summary AOV.

## Data footprint
Recorded consolidated-table checks: 5,884 records, 3,998 distinct customer IDs and 5,764 distinct transaction IDs. Dashboard customer analysis uses valid records, so the customer population differs from the raw distinct-customer count.

## Reproduction overview
1. Load the four source tables into `DB_E_COMMERCE`.
2. Run the SQL exploration and data-quality queries.
3. Create the consolidated `dbo.ECOMMERCE_SALES_DATA` table using the ETL process.
4. Generate the customer-level segmentation input using SQL.
5. Run the Python notebook/script to perform K-means segmentation.
6. Run the business analysis and view scripts.
7. Connect Power BI to the relevant SQL Server tables/views.

## Important notes
- The K-means output is a separate analytical component; it was not used as a Power BI data source.
- K-means cluster IDs are arbitrary. Review cluster profiles before interpreting segment labels.
- Profit calculations assume COGS is a per-unit cost and multiply it by quantity.
- Confirm the source currency before naming a currency in the project.
- Credit Hafiz Darma's original repository/tutorial with its exact URL. Check the repository licence before publicly redistributing its datasets.
- Do not publish database passwords, private connection details or credentials embedded in the PBIX.

See the `Documentation/` folder for the project overview, data dictionary, SQL methodology, dashboard insights and business recommendations.
