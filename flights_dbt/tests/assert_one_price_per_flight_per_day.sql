-- int_daily_prices must have exactly one price per flight per scrape day.
-- A test passes - whhen no rows.

select itinerary_id, scrape_day, count(*) as n
from {{ ref('int_daily_prices') }}
group by itinerary_id, scrape_day
having count(*) > 1
