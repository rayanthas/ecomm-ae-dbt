-- Grain: one row per user_id
SELECT user_id,
first_name,
last_name,
email,
age,
gender,
state,
postal_code,
country,
user_created_at,
user_geom
FROM {{ ref('stg_users') }}