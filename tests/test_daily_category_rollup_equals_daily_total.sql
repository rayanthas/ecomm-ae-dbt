with category_rollup AS(
    SELECT order_date,
    SUM(revenue) AS revenue
    FROM {{ ref('fct_daily_revenue_by_category') }}
    GROUP BY order_date
)
SELECT a.order_date,
a.revenue AS daily_rev,
b.revenue AS category_rev
FROM {{ ref('fct_daily_revenue') }} a
FULL OUTER JOIN category_rollup b ON a.order_date = b.order_date
WHERE ABS(COALESCE(a.revenue,0) - COALESCE(b.revenue,0)) > 0.01