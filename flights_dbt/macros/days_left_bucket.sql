{#- Same buckets as queries/02_price_by_days_left.sql -#}
{% macro days_left_bucket(column) -%}
    case
        when {{ column }} >= 90 then '90+'
        when {{ column }} >= 60 then '60-89'
        when {{ column }} >= 30 then '30-59'
        when {{ column }} >= 14 then '14-29'
        else '0-13'
    end
{%- endmacro %}
