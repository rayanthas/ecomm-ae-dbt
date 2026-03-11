
---

## 2) `docs/interview_walkthrough.md`

```markdown
# Interview Walkthrough (3–5 minutes)

## What this project is
This is an analytics engineering project using **dbt + BigQuery** that models TheLook e-commerce data into a clean warehouse structure: **staging → dimensions/facts → reporting**, with production-style data quality checks, incremental processing, and an SCD2 snapshot.

## The core business questions it supports
- Daily performance: revenue, orders, customers, and items (daily KPI fact + reporting view).
- Product performance: daily revenue by category with consistent rollups.
- Order analytics: order-level revenue and lifecycle flags (delivered/returned, days-to-deliver).
- Retention: cohort-based retention rates and a heatmap-ready reporting model.

## How the warehouse is structured
1) **Staging (`stg_*`)**: standardizes raw sources and adds canonical dates/keys.
2) **Dimensions (`dim_*`)**: join-ready entities (`dim_users_enriched`, `dim_products`, `dim_date`).
3) **Facts (`fct_*`)**: atomic and aggregated facts (`fct_order_items`, `fct_orders`, `fct_daily_revenue`, `fct_cohort_retention`).
4) **Reporting (`rpt_*`)**: denormalized, dashboard-friendly tables.

## Key engineering choices
- **Explicit grains** at every layer (order/day/cohort) to prevent accidental double counting.
- **Incremental + partitioned daily tables** on `order_date`, with a restatement window to handle recent changes efficiently.
- **SCD2 snapshot** (`snap_users`) to track historical versions of user attributes over time.
- **Seed-based normalization** (`gender_map`) to standardize messy categorical inputs.

## Data quality & tests (how I prevent wrong numbers)
- Primary key tests (not_null + unique) on key entities.
- Relationship tests to enforce referential integrity between facts and dimensions.
- Range/format checks (e.g., age bounds, email contains `@`).
- Cohort constraints: offsets non-negative, retention within [0,1], active customers ≤ cohort size.
- **Reconciliation test:** daily revenue must equal the sum of category revenue per day (within tolerance).

## What I’d do next in a production environment
- Split dev/prod schemas and add CI (dbt build + tests on PR).
- Add anomaly monitoring (volume and revenue spikes) and alerting.
- Improve incremental strategy with robust late-arriving handling (larger restatement window if needed).
- Add governance/ownership (exposures, SLAs) and cost controls (clustering where appropriate).