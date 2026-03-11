SELECT a.order_date,
a.revenue,
a.orders,
a.order_items,
a.customers,
b.year,
b.month,
b.quarter,
b.yearmonth,
SAFE_DIVIDE(a.revenue, a.orders) AS AOV,
SAFE_DIVIDE(a.revenue, a.customers) AS revenue_per_customer,
SAFE_DIVIDE(a.order_items, a.orders) AS items_per_order,
AVG(a.revenue) OVER (ORDER BY a.order_date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) AS revenue_7d_ma,
revenue - LAG(revenue, 7) OVER (ORDER BY a.order_date) AS revenue_wow
FROM {{ ref("fct_daily_revenue") }} a
LEFT JOIN {{ ref("dim_date") }} b
ON a.order_date = b.date_day