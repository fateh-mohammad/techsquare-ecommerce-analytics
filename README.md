# TechSquare E-Commerce Sales & Customer Intelligence

An end-to-end e-commerce analytics project focused on sales performance, customer intelligence, customer segmentation, retention analysis and product profitability using SQL Server, Python and Power BI.

This project transforms raw e-commerce data into actionable business insights through data exploration, data quality assessment, analytical SQL queries, machine learning and interactive business intelligence dashboards.

---

## Project Overview

E-commerce businesses generate large volumes of transactional and customer data. Converting this information into meaningful business decisions requires structured data preparation, analytical techniques and effective reporting.

This project explores an e-commerce business dataset to understand sales performance, customer purchasing behaviour, customer retention, product profitability and discount effectiveness.

The objective is to demonstrate an end-to-end analytics workflow, from raw data exploration to business intelligence reporting.

## Business Objectives

- Evaluate overall sales and revenue performance.
- Analyse customer purchasing behaviour and customer value.
- Identify repeat customers and purchasing patterns.
- Examine customer retention and cohort performance.
- Evaluate product profitability and discount effectiveness.
- Perform customer segmentation using machine learning.
- Translate analytical findings into actionable business recommendations.

---

## Technology Stack

| Technology | Purpose |
|---|---|
| SQL Server | Data exploration, data quality checks, transformations and business analysis |
| Python | Customer segmentation and machine learning |
| Pandas | Data manipulation and preparation |
| Scikit-learn | K-Means clustering |
| Jupyter Notebook | Python analysis and model development |
| Power BI | Interactive dashboards and business reporting |
| Excel | Supporting analytical data |

---

## Repository Structure

```text
techsquare-ecommerce-analytics/
│
├── 01_Project_Documentation/
│   ├── Project_Overview.md
│   ├── Data_Dictionary.md
│   └── SQL_Methodology.md
│
├── 02_Datasets/
│   ├── customer_detail.csv
│   ├── order_detail.csv
│   ├── payment_detail.csv
│   └── customer_segmentation_data.csv
│
├── 03_SQL/
│   ├── exploration data quality business analysis.sql
│   ├── create analysis view.sql
│   └── README.md
│
├── 04_Power_BI/
│   └── Power BI Dashboard.pbix
│
├── 05_Python/
│   ├── customer segment.xlsx
│   └── ML model.ipynb
│
├── 06_Dashboard_Previews/
│   ├── Executive_Summary.png
│   ├── Customer_Intelligence.png
│   ├── Customer_Retention.png
│   ├── Product_Profitability.png
│   └── square dashboard preview.pdf
│
├── 07_Business_Insights/
│   ├── Business_Recommendations.md
│   └── Dashboard_Insights.md
│
└── README.md
```

---

## Power BI Dashboard Preview

The Power BI report consists of four analytical pages designed to provide insights into different aspects of e-commerce business performance.

### 1. Executive Summary

Provides an overview of overall business performance, including revenue, profit, sales volume and key performance indicators.

![Executive Summary](06_Dashboard_Previews/Executive_Summary.png)

### 2. Customer Intelligence

Examines customer value, purchasing behaviour and customer-level performance.

![Customer Intelligence](06_Dashboard_Previews/Customer_Intelligence.png)

### 3. Customer Retention & Cohort Analysis

Explores repeat purchasing behaviour, customer retention and cohort-based purchasing patterns.

![Customer Retention](06_Dashboard_Previews/Customer_Retention.png)

### 4. Product & Discount Profitability

Evaluates product performance, profitability and the impact of discounts on business outcomes.

![Product Profitability](06_Dashboard_Previews/Product_Profitability.png)

**Full dashboard preview:** Available as a PDF in `06_Dashboard_Previews/`.

---

## Key Business Metrics

The following metrics represent the reported results from the completed analysis.

| KPI | Result |
|---|---:|
| Valid Customers | 2,864 |
| Revenue After Discount | 3.67 Billion |
| Revenue Before Discount | 4.00 Billion |
| Net Profit | 820.24 Million |
| Profit Margin | 22.35% |
| Average Order Value (Executive Summary) | 930.70K |
| Repeat Customers | 400 |
| Repeat Purchase Rate | 13.97% |
| One-Time Customers | 2,464 |
| Total Units Sold | 8,307 |
| Total Discounts | 15.90 Million |

### Additional Customer Intelligence Metrics

| Metric | Result |
|---|---:|
| Average Customer Revenue | 1.28 Million |
| Average Orders per Customer | 1.38 |

*Note: Average Order Value and Average Customer Revenue are different measures reported on their respective dashboard pages.*

---

## SQL Analysis

SQL Server was used as the foundation for data exploration, data preparation and business analysis.

Key activities included:

- Exploring customer, order and payment datasets.
- Performing data quality checks.
- Examining data consistency and identifying potential issues.
- Preparing consolidated analytical data.
- Creating SQL analysis views.
- Developing business queries to evaluate sales and customer performance.
- Generating customer-level data for segmentation.

The SQL scripts are available in `03_SQL/`.

---

## Python & Customer Segmentation

Python was used to perform customer segmentation through K-Means clustering.

The workflow included:

- Preparing customer-level analytical data.
- Exploring customer characteristics.
- Applying K-Means clustering.
- Examining customer groups and their characteristics.
- Supporting customer segmentation analysis.

**Important:** The K-Means output is a separate analytical component and was not used as a Power BI data source.

Cluster IDs are algorithmically assigned and should not be interpreted as meaningful customer categories without reviewing the characteristics of each cluster.

Python notebook and supporting files are available in `05_Python/`.

---

## Data Footprint

The consolidated data analysis recorded the following checks:

| Data Check | Result |
|---|---:|
| Consolidated Records | 5,884 |
| Distinct Customer IDs | 3,998 |
| Distinct Transaction IDs | 5,764 |

The customer population used in dashboard analysis differs from the raw distinct-customer count because the dashboard uses valid customer records.

---

## Business Value

**Sales Performance**
- Evaluates revenue generation and overall sales performance.
- Provides visibility into discounted and non-discounted revenue.

**Customer Intelligence**
- Identifies repeat and one-time purchasing behaviour.
- Helps understand customer contribution and purchasing patterns.

**Customer Retention**
- Examines customer retention through cohort analysis.
- Provides insights into repeat purchasing behaviour.

**Product Profitability**
- Evaluates product-level profitability.
- Examines the relationship between discounts and profit performance.

**Customer Segmentation**
- Uses machine learning to group customers based on analytical characteristics.
- Supports more structured customer analysis.

---

## Reproduction Workflow

1. Load the source datasets into the `DB_E_COMMERCE` SQL Server database.
2. Perform SQL-based data exploration and quality checks.
3. Prepare the consolidated `dbo.ECOMMERCE_SALES_DATA` analytical table through the ETL process.
4. Generate customer-level segmentation input using SQL.
5. Perform K-Means customer segmentation using Python.
6. Execute business analysis queries and create analytical views.
7. Connect Power BI to the relevant SQL Server tables and views.
8. Develop interactive dashboards to communicate business performance and insights.

---

## Project Documentation

Additional documentation is available in the repository.

**01_Project_Documentation**
- Project Overview
- Data Dictionary
- SQL Methodology

**07_Business_Insights**
- Business Recommendations
- Dashboard Insights

These documents provide further details about the analytical approach, data structure, dashboard findings and business recommendations.

---

## Scope & Analytical Considerations

- The K-Means segmentation output is a separate analytical component and is not a Power BI data source.
- K-Means cluster IDs are arbitrary and require interpretation through cluster profiles.
- Profit calculations assume COGS is a per-unit cost and multiply it by quantity.
- The source currency should be verified before assigning a currency symbol to financial metrics.
- Dashboard customer analysis uses valid records, explaining the difference between raw distinct customers and the valid customer population.

---

## Acknowledgement

This project was developed as part of a data analytics learning and portfolio initiative.

Credit to the original project reference and learning resources should be given to their respective creators. The project implementation, analytical documentation and portfolio presentation are organised in this repository.

---

## Conclusion

TechSquare E-Commerce Sales & Customer Intelligence demonstrates an end-to-end analytical approach combining SQL, Python, machine learning and Power BI.

By integrating data exploration, customer segmentation, business analysis and interactive reporting, the project demonstrates how raw transactional data can be transformed into meaningful insights that support business decision-making.

---

**Tools:** SQL Server | Python | Power BI | Excel

**Project Category:** E-Commerce Analytics | Business Intelligence | Customer Analytics
