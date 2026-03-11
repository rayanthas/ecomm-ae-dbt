-- Grain: one row per order_item_id
SELECT order_item_id,
order_id,
user_id,
product_id,
status,
order_item_created_at,
order_item_shipped_at,
order_item_delivered_at,
order_item_returned_at,
sale_price,
item_revenue
FROM {{ ref('stg_order_items') }}