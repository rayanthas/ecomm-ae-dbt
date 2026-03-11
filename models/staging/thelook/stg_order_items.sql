-- Grain: one row per order_item_id
SELECT id as order_item_id,
order_id,
user_id,
product_id,
inventory_item_id,
status,
created_at as order_item_created_at,
shipped_at as order_item_shipped_at,
delivered_at as order_item_delivered_at,
returned_at as order_item_returned_at,
sale_price,
sale_price as item_revenue
FROM {{source('thelook','order_items')}}