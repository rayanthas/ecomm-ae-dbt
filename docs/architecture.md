# Architecture

This project models the BigQuery public **TheLook e-commerce** dataset into a production-style analytics layer using dbt.

## High-level flow

```mermaid
flowchart LR
  SRC[(BigQuery Public Dataset<br/>thelook_ecommerce.*)] --> STG[Staging<br/>stg_orders / stg_order_items / stg_users / stg_products]

  STG --> DIM[Dimensions<br/>dim_users / dim_users_enriched / dim_products / dim_date]
  STG --> FACT[Facts<br/>fct_order_items / fct_orders]

  FACT --> DAILY[fct_daily_revenue<br/>(incremental + partitioned)]
  FACT --> DAILY_CAT[fct_daily_revenue_by_category<br/>(incremental + partitioned)]
  FACT --> COHORT[fct_cohort_retention]

  DIM --> RPT[Reporting<br/>rpt_daily_kpis / rpt_orders / rpt_executive_summary_daily / rpt_cohort_retention_heatmap]
  DAILY --> RPT
  DAILY_CAT --> RPT
  COHORT --> RPT

  DIM --> SNAP[Snapshots<br/>snap_users (SCD2)]