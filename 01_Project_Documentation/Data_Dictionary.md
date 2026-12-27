# Data Dictionary

## Consolidated table: `dbo.ECOMMERCE_SALES_DATA`

| Field | Meaning |
|---|---|
| `ID` | Transaction/order-line identifier from order details; distinct IDs are counted as orders in customer analysis. |
| `CUSTOMER_ID` | Customer key. |
| `ORDER_DATE` | Transaction date. |
| `PRICE` | Product price from SKU details. |
| `COGS` | Cost field; profitability analysis assumes this is a per-unit cost. |
| `PAYMENT_METHOD` | Payment method from payment details. |
| `SKU_NAME` | Product/SKU name. |
| `CATEGORY` | Product category. |
| `QTY_ORDERED` | Quantity ordered. |
| `BEFORE_DISCOUNT` | Value before discount. |
| `DISCOUNT_AMOUNT` | Discount amount; nulls are converted to zero in the ETL logic. |
| `AFTER_DISCOUNT` | Value after discount. |
| `IS_GROSS` | Source gross-status flag. |
| `IS_VALID` | Source validity flag; valid records are used in customer/cohort analyses. |
| `IS_NET` | Source net-status flag. |
| `BRAND` | Derived grouping based on SKU text: Samsung, Apple, Sony, Huawei, Lenovo or Other. |

## Customer segmentation input

`Customer Segmentation Data.csv` contains one row per customer and these fields:

| Field | Meaning |
|---|---|
| `CUSTOMER_ID` | Customer key. |
| `Registered_to_Order` | Days between registration and first valid order. |
| `First_to_last_order` | Days between first and last valid order. |
| `Total_unit` | Sum of valid quantities ordered. |
| `Total_spent` | Sum of valid after-discount transaction values. |

## Source tables

The source tables are `customer_detail`, `order_detail`, `payment_detail` and `sku_detail`. Confirm exact source-field semantics against the original dataset documentation before reusing this dictionary outside the project.
