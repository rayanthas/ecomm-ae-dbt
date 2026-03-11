-- Grain: one row per cohort_month + offset
SELECT *,
FORMAT_DATE('%Y-%m', cohort_month) AS cohort_yearmonth,
ROUND(retention_rate,4) AS rounded_retention_rate
FROM {{ ref('fct_cohort_retention') }}
WHERE cohort_month>=DATE_SUB( (SELECT MAX(cohort_month) FROM {{ ref('fct_cohort_retention') }} ),INTERVAL 11 MONTH)
AND month_offset between 0 and 6