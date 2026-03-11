-- Grain: one row per order id
SELECT order_id,  
user_id,
status,
gender,
returned_at,
shipped_at,
delivered_at,
num_of_item,
created_at AS order_created_at,
date(created_at) AS order_date
FROM {{source('thelook','orders')}}