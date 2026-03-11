{%
  snapshot snap_users %}

{{
  config(
    target_schema='ae_dev',
    unique_key='user_id',
    strategy='check',
    check_cols=['state', 'postal_code', 'country', 'email_domain', 'gender_standard', 'age_band'],
  )
}}

SELECT * FROM {{ ref('dim_users_enriched') }}

{% endsnapshot %}