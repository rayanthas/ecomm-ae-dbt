-- Grain: one row per order_date
SELECT a.order_date,
a.revenue,
a.orders,
a.order_items,
a.customers,
b.year,
b.month,
b.quarter,
b.yearmonth,
b.day_of_week,
b.day_name,
b.is_weekend
FROM {{ ref('fct_daily_revenue') }} a
LEFT JOIN {{ ref('dim_date') }} b 
ON a.order_date = b.date_day