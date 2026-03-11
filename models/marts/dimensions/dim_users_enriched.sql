-- Grain: one row per user_id
SELECT user_id,
{{ full_name(first_name, last_name) }} AS full_name,
email,
{{ email_domain(email) }} AS email_domain,
age,
CASE WHEN age>=18 THEN 'Adult' ELSE 'Child' END AS is_adult,
CASE
    WHEN age>45 THEN "45+"
    WHEN age>=35 THEN "35-44"
    WHEN age>=25 THEN "25-34"
    WHEN age>=18 THEN "18-24"
    ELSE "Under 18"
END AS age_band,
gender AS gender_raw,
COALESCE(gender_map.gender_standard,'Unknown') AS gender_standard,
state,
postal_code,
country,
user_created_at,
user_geom
FROM {{ ref('dim_users') }}
LEFT JOIN {{ ref('gender_map') }}
ON dim_users.gender = gender_map.gender_raw