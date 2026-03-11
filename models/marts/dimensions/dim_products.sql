-- Grain: one row per product_id
SELECT 
    product_id,
    cost,
    category,
    name,
    brand,
    retail_price,
    department,
    sku,
    distribution_center_id
FROM {{ ref('stg_products') }}