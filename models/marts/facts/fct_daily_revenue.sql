-- Grain: one row per order_date
{{ config(
    materialized='incremental',
    incremental_strategy='insert_overwrite',
    unique_key='order_date',
    partition_by={"field": "order_date", "data_type": "date", "granularity": "day"}
) }}
WITH days_orders AS (
    SELECT order_id,
    order_date
    FROM {{ ref('stg_orders') }}
    WHERE order_date IS NOT NULL
    {% if is_incremental() %}
    AND order_date > date_sub((SELECT MAX(order_date) FROM {{ this }}),interval 3 day)
    {% endif %}
)
SELECT days_orders.order_date,
SUM(e.item_revenue) as revenue,
COUNT(DISTINCT e.order_id) as orders,
COUNT(e.order_item_id) as order_items,
COUNT(DISTINCT e.user_id) as customers
FROM {{ ref('stg_order_items') }} e
JOIN days_orders ON e.order_id = days_orders.order_id
GROUP BY days_orders.order_date 