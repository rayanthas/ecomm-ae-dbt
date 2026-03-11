with date_cte AS ( 
    {{ dbt_utils.date_spine(
    datepart="day",
    start_date= "(select DATE_SUB(min(order_date), INTERVAL 30 DAY) from " ~ ref('stg_orders') ~ ")",
    end_date= "(select DATE_ADD(max(order_date),INTERVAL 30 DAY) from " ~ ref('stg_orders') ~ ")"
) }})
SELECT 
date_day,
extract(year from date_day) AS year,
extract(month from date_day) AS month,
extract(quarter from date_day) AS quarter,
format_date('%Y-%m',date_day) AS yearmonth,
extract(dayofweek from date_day) AS day_of_week,
format_date('%A',date_day) AS day_name,
CASE WHEN extract(dayofweek from date_day) IN (1,7) THEN TRUE else FALSE END AS is_weekend
FROM date_cte
