-- Grain: one row per product_id
SELECT 
    id as product_id,
    cost,
    category,
    name,
    brand,
    retail_price,
    department,
    sku,
    distribution_center_id
FROM {{source('thelook','products')}}