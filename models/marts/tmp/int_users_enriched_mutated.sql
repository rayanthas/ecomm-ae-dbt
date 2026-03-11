-- Grain: one row per user_id
SELECT user_id,
full_name,
email,
email_domain,
age,
is_adult,
age_band,
gender_standard,
CASE WHEN MOD(user_id,1000)=0 THEN 'ZZ_TEST' ELSE state END as state,
postal_code,
country,
user_created_at,
user_geom
FROM {{ ref('dim_users_enriched') }}