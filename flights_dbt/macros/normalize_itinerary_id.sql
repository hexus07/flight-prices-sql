{#- Remove the departure time from an itinerary id, like _norm_id() in the notebook:
    'FR8257-2025-05-03T09:20:00-RIX-PRG' -> 'FR8257-2025-05-03-RIX-PRG'.
    The scraper gives a flight a new id when its time changes, so this merges those. -#}
{% macro normalize_itinerary_id(column) -%}
    regexp_replace({{ column }}, 'T\d{2}:\d{2}:\d{2}', '')
{%- endmacro %}
