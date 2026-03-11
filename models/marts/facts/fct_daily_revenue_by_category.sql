-- Grain: one row per order_date + category
{{ config(
    materialized='incremental',
    incremental_strategy='insert_overwrite',
    unique_key= ["order_date","category"],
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
SUM(a.item_revenue) AS revenue, 
COUNT(distinct a.order_id) AS orders, 
COUNT(distinct a.user_id) AS customers, 
COUNT(a.order_item_id) AS order_items, 
COALESCE(c.category,'Unknown') AS category
FROM {{ ref('stg_order_items') }} a
LEFT JOIN {{ ref('dim_products') }} c
ON a.product_id = c.product_id
LEFT JOIN days_orders
ON a.order_id = days_orders.order_id
WHERE days_orders.order_date IS NOT NULL
GROUP BY days_orders.order_date,category