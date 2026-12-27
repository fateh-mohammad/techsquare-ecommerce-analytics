# SQL Methodology

1. **Exploration and quality checks:** inspect source-table records, row counts, nulls, duplicate keys and the consolidated-table profile.
2. **Data consolidation:** combine order details with payment and SKU details using the project joins; replace null discount amounts with zero; derive a brand grouping from SKU text. The `SELECT INTO` statement creates the consolidated table and is intended as a one-time ETL step.
3. **Customer feature engineering:** use valid records to aggregate one row per customer for the separate Python segmentation workflow.
4. **Historical customer value:** aggregate line items to customer + transaction + date before calculating customer order counts, revenue and average order value.
5. **RFM analysis:** recency is measured against the project snapshot date **8 December 2022**; frequency uses distinct valid transaction IDs; monetary value uses after-discount revenue. Recency/monetary use quintiles and frequency uses explicit bands.
6. **Repeat purchase:** repeat customers have more than one distinct valid transaction; one-time customers have exactly one.
7. **Product profitability:** profit = after-discount revenue − (COGS × quantity); margin = profit / revenue. This assumes COGS is a per-unit cost.
8. **Discount analysis:** discount levels are grouped into No Discount, Low (up to 10%), Medium (over 10% to 25%) and High (over 25%).
9. **Cohort retention:** cohort month is the customer's first valid purchase month; monthly activity is based on distinct customer-months; retention = active customers / original cohort size.

## Interpretation caveats
- Raw source populations and valid dashboard populations differ.
- Confirm the dataset's currency convention from the original source before naming a currency.
- Discount-level margin comparisons are descriptive; they do not prove that discounts caused a change in profitability.
