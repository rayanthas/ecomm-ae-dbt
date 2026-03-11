SELECT order_id
FROM {{ ref('fct_orders') }}
WHERE items_delta!=0
    