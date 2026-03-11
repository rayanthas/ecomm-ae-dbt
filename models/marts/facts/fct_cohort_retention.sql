WITH user_first_order AS(
    SELECT user_id,
    DATE_TRUNC(MIN(order_date),MONTH) AS cohort_month
    FROM {{ ref('fct_orders') }}
    GROUP BY user_id
),
customers_per_cohort AS (
    SELECT cohort_month,
    COUNT(DISTINCT user_id) AS cohort_customers
    FROM user_first_order
    GROUP BY cohort_month
),
user_activity_by_month AS (
    SELECT user_id,
    DATE_TRUNC(order_date,MONTH) AS order_month,
    COUNT(DISTINCT order_id) AS orders,
    SUM(revenue) AS revenue
    FROM {{ ref('fct_orders') }}
    GROUP BY user_id, DATE_TRUNC(order_date,MONTH)
),
offset AS (
    SELECT a.user_id,
    a.order_month,
    a.orders,
    a.revenue,
    b.cohort_month,
    DATE_DIFF(order_month, cohort_month, MONTH) AS month_offset
    FROM user_activity_by_month a 
    LEFT JOIN user_first_order b ON a.user_id=b.user_id
    WHERE DATE_DIFF(order_month, cohort_month, MONTH)>=0
)
SELECT 
a.cohort_month,
a.month_offset,
b.cohort_customers,
COUNT (DISTINCT a.user_id) AS active_customers,
SUM(a.orders) AS orders,
SUM(a.revenue) AS revenue,
SAFE_DIVIDE(COUNT(DISTINCT a.user_id), b.cohort_customers) AS retention_rate
FROM offset a 
LEFT JOIN customers_per_cohort b ON a.cohort_month = b.cohort_month
GROUP BY cohort_month, month_offset,cohort_customers

