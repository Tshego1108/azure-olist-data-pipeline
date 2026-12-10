# Olist E-commerce: End-to-End Azure Data Pipeline

An end-to-end data project on Microsoft Azure: raw CSV files are landed in a data lake, loaded into Azure SQL with Azure Data Factory, cleaned into a star schema with T-SQL and reported on in Power BI.

I built it to practise the topics covered by the **Microsoft Azure Data Fundamentals (DP-900)** exam on real, messy, multi-table data: relational and file-based data, Azure data services, ETL/ELT and analytics workloads.

**Tech stack:** Azure Data Lake Storage Gen2 · Azure Data Factory · Azure SQL Database · T-SQL · Power BI (DAX)

---

## The business question

Olist is a Brazilian e-commerce marketplace. Using its public order data (about 100k orders, 2016-2018), the dashboard answers:

- How are sales and order volumes trending over time?
- Which product categories drive revenue?
- How reliable is delivery, and which regions suffer the most late orders?
- How do customers pay?

## Architecture

```
Kaggle CSVs (Olist)
      |
      v
Azure Data Lake Storage Gen2        raw/olist/*.csv
      |
      v   Azure Data Factory (parameterised ForEach pipeline)
Azure SQL Database
  - staging schema   raw copies, all text columns
  - dbo schema       typed star schema with PK/FK constraints
  - reporting views  vw_monthly_sales, vw_category_performance, ...
      |
      v
Power BI Desktop (Import mode)      dashboard
```

## Repository layout

```
sql/          T-SQL scripts, run in numeric order
adf/          Data Factory pipeline and dataset definitions (JSON)
powerbi/      Power BI report (.pbix)
screenshots/  Dashboard, pipeline and Azure resource screenshots
```

## How it works

### 1. Ingest: Data Lake and Data Factory
The Olist CSV files sit in a `raw/olist` folder in an ADLS Gen2 account (hierarchical namespace enabled).

A single pipeline, `pl_load_staging_all`, loads all seven files:
- A pipeline parameter holds a list of `{file, table}` pairs.
- A **ForEach** activity runs one **Copy data** activity per pair.
- The Copy activity uses two **parameterised datasets** (`ds_csv_generic`, `ds_sql_generic`), so adding a new file means adding one line to the list instead of building a new activity.
- A **pre-copy script** truncates each staging table first, so the pipeline can be re-run without creating duplicates (idempotent).

### 2. Staging layer (`staging` schema)
Raw copies of the CSVs with every column stored as text. This means a malformed value can never fail the load, and the original data is always available for auditing.

### 3. Clean layer (`dbo` schema, star schema)
| Table | Type | Notes |
|---|---|---|
| `dim_customers` | Dimension | City and state standardised |
| `dim_products` | Dimension | Category names translated to English |
| `dim_sellers` | Dimension | City and state standardised |
| `fact_orders` | Fact | Typed timestamps, `delivery_days`, `delivered_late` |
| `fact_order_items` | Fact | Price and freight as `DECIMAL(10,2)` |
| `fact_payments` | Fact | Payment type, instalments, value |

Cleaning techniques used in `03_load_dbo.sql`:
- `NULLIF(x, '')` to convert blank strings to real `NULL`s
- `TRY_CAST` for safe type conversion (bad values become `NULL` rather than aborting the load)
- `UPPER(TRIM())` to standardise text
- `LEFT JOIN` with `COALESCE` to translate Portuguese categories to English, with a fallback value
- Derived columns for delivery time and late deliveries
- Primary and foreign keys to enforce integrity

### 4. Reporting views
Business logic lives in SQL views, so the Power BI model stays thin:

| View | Purpose |
|---|---|
| `vw_monthly_sales` | Orders, revenue, freight and average order value by month |
| `vw_category_performance` | Revenue and rank by product category (`RANK()` window function) |
| `vw_delivery_by_state` | Average delivery days and late-delivery % by customer state |
| `vw_seller_performance` | Revenue and rank by seller |
| `vw_payment_mix` | Payments, value and instalments by payment type |

### 5. Dashboard (Power BI)
The report connects to Azure SQL in **Import** mode and uses DAX measures such as `Total Revenue`, `Total Orders` and `Avg Order Value`.

![Sales overview](screenshots/dashboard-sales-overview.png)

## Data reconciliation

Row counts match between staging and the clean layer, and every foreign key passed on load.

| Table | Rows |
|---|---|
| customers / orders | 99,441 each |
| order_items | 112,650 |
| order_payments | 103,886 |
| products | 32,951 |
| sellers | 3,095 |
| category_translation | 71 |

![Row counts](screenshots/row-counts-dbo.png)

## Key findings

- **Headline numbers (delivered orders, Jan 2017 - Aug 2018):** about 13.18M BRL in revenue from roughly 96k orders, with an average order value of about 137 BRL.
- **Top categories by revenue:** health & beauty, watches & gifts, bed/bath/table, sports & leisure and computers & accessories.
- **Credit cards dominate payments:** about 74% of payments and 78% of payment value. They are also the only type paid in instalments (average of about 3.5), while boleto, voucher and debit card average 1.0.
- **Vouchers** have a much lower value per payment than credit cards, which suggests they are used as partial payments.
- **Seasonality:** monthly revenue rises sharply toward the end of 2017 (Black Friday and the holiday period).
- <!-- Add 1-2 findings from your delivery performance and seller pages: e.g. the states with the highest late-delivery rate -->

## Design decisions and data notes

- **Delivered orders only.** All sales views filter on `order_status = 'delivered'`, so cancelled and unavailable orders do not inflate revenue.
- **Date range.** Data runs from late 2016 to 2018. The first months of 2016 and the final month of 2018 are sparse and distort the trend, so the dashboard filters to January 2017 - August 2018. The category chart is built from a view with no date column, so it covers all delivered orders.
- **Payments are not orders.** `vw_payment_mix` counts payments; one order can have several.
- **Data quality.** A few payments have the type `not_defined` with zero value (3 rows). They are left in the clean layer and should be excluded from payment analysis.
- **Left out of scope:** the reviews file (free-text comments need extra CSV quoting handling in Data Factory) and the geolocation file (large, and not needed for these questions).
- **Staging as text.** Loading everything as text first, then casting, keeps the ingestion step robust and keeps cleaning logic visible and reviewable in SQL.

## Reproducing the project

1. Download the [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) from Kaggle.

## Limitations and next steps

- The dashboard uses Import mode, so it shows a snapshot. The Azure resources were removed after the project to avoid ongoing cost; the scripts above rebuild everything.
- The Data Factory pipeline is triggered manually. A schedule trigger would automate refreshes.
- Possible extensions: load the reviews file to analyse review scores against delivery time, add a date dimension, and add data-quality checks to the pipeline.

## Skills demonstrated

Azure Data Lake Storage Gen2 · Azure Data Factory (parameterised, looping pipelines) · Azure SQL Database · star-schema design · T-SQL (joins, window functions, views, `TRY_CAST`) · data cleaning and reconciliation · Power BI and DAX

## About

Built by Tshegofatso Selahle as a hands-on project for Azure Data Fundamentals (DP-900) skills.
GitHub: [Tshego1108](https://github.com/Tshego1108)
