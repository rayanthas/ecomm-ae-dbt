-- Grain: one row per order_id
WITH order_revenue AS (
    SELECT order_id,
    SUM(item_revenue) AS revenue,
    COUNT(order_item_id) AS num_of_items
    FROM {{ ref('stg_order_items') }}
    GROUP BY order_id
)
SELECT a.order_id,  
a.user_id,
a.status,
a.returned_at,
a.shipped_at,
a.delivered_at,
a.num_of_item,
a.order_date,
COALESCE(b.revenue,0) AS revenue,
COALESCE(b.num_of_items,0) AS num_of_items,
COALESCE(num_of_item,0) - COALESCE(num_of_items,0) AS items_delta
FROM {{ ref('stg_orders') }} a
LEFT JOIN order_revenue b ON a.order_id = b.order_id