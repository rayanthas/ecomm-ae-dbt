{% macro full_name(first_name, last_name) %}
    TRIM(CONCAT(COALESCE(first_name,''), ' ', COALESCE(last_name,'')))
{% endmacro %}

{% macro email_domain(email) %}
    SPLIT(LOWER(email), '@')[SAFE_OFFSET(1)]
{% endmacro %}