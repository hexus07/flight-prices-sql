-- Every returned row is one missing day.
{{ config(severity='warn') }}

select day
from {{ ref('mart_scraper_coverage') }}
where is_gap
