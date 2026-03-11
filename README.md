ecomm-ae-dbt — Analytics Engineering (dbt + BigQuery)

Last validated: 3/11/2026 — dbt build + dbt docs generate passing

This project builds a small but production-style analytics warehouse on top of the BigQuery public TheLook e-commerce dataset. It demonstrates core analytics engineering patterns: staging models, dimensional marts, incremental facts, reconciliation tests, and an SCD2 snapshot.

What this project does

Models TheLook e-commerce data into a clean staging → dims/facts → reporting structure.

Implements data quality checks (PK/FK tests, accepted values, range checks).

Builds incremental, partitioned daily facts in BigQuery (with a restatement window).

Adds reconciliation testing (daily totals vs daily-by-category rollups).

Implements an SCD2 snapshot for users using dbt snapshots.

Produces dashboard-ready reporting models: daily KPIs, order-level report, cohort retention heatmap, and an executive daily summary.

Data source

BigQuery public dataset: bigquery-public-data.thelook_ecommerce

Key models to look at
Facts

fct_orders — order-level fact (1 row per order_id), includes revenue and item consistency checks.

fct_order_items — order-item fact (1 row per order_item_id), atomic sales grain.

fct_daily_revenue — daily KPIs (1 row per order_date), incremental + partitioned.

fct_daily_revenue_by_category — daily KPIs by product category (1 row per order_date + category), incremental + partitioned.

fct_cohort_retention — cohort retention (1 row per cohort_month + month_offset).

Dimensions

dim_users — base user dimension.

dim_users_enriched — enriched user dimension (name/domain/age band + standardized gender via seed).

dim_products — product dimension (category/brand/department/pricing).

dim_date — calendar dimension (generated via dbt_utils.date_spine, includes weekday labels and month/quarter fields).

Reporting

rpt_daily_kpis — daily KPIs joined to dim_date (calendar-enriched).

rpt_orders — denormalized order report (joins fct_orders + dim_users_enriched + dim_date).

rpt_executive_summary_daily — executive daily summary (AOV, revenue/customer, items/order, 7-day moving avg, 7-day delta).

rpt_cohort_retention_heatmap — filtered/labelled cohort retention output for heatmaps (recent cohorts, early offsets).

Snapshot / Seed

snap_users — SCD2 snapshot over selected user attributes from dim_users_enriched.

gender_map (seed) — mapping table to standardize raw gender values.

### Quick start:

dbt deps

dbt seed --select gender_map

dbt build

dbt docs generate

Verification Queries (paste into README)
A) Latest daily KPI
SELECT *
FROM `ae_dev.fct_daily_revenue`
ORDER BY order_date DESC
LIMIT 10;
B) Executive summary spot-check (includes moving avg & deltas)
SELECT *
FROM `ae_dev.rpt_executive_summary_daily`
ORDER BY order_date DESC
LIMIT 10;
C) Cohort heatmap slice (latest cohort, first 6 months)
WITH max_cohort AS (
  SELECT MAX(cohort_month) AS cohort_month
  FROM `ae_dev.fct_cohort_retention`
)
SELECT
  cohort_month,
  month_offset,
  cohort_customers,
  active_customers,
  retention_rate,
  revenue
FROM `ae_dev.fct_cohort_retention`
WHERE cohort_month = (SELECT cohort_month FROM max_cohort)
  AND month_offset BETWEEN 0 AND 6
ORDER BY month_offset;
D) Top categories in the last 30 days (optional extra)
WITH max_day AS (
  SELECT MAX(order_date) AS max_date
  FROM `ae_dev.fct_daily_revenue_by_category`
)
SELECT
  category,
  SUM(revenue) AS revenue_last_30d
FROM `ae_dev.fct_daily_revenue_by_category`
WHERE order_date >= DATE_SUB((SELECT max_date FROM max_day), INTERVAL 30 DAY)
GROUP BY category
ORDER BY revenue_last_30d DESC
LIMIT 20;
