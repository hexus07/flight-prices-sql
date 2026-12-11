-- One row per calendar day between the first and the last scrape, including days the scraper
-- did not run (is_gap = true). Shows the data gaps found by hand in queries/06_scraper_gaps.sql.

with days as (
    select cast(day as date) as day
    from range(
        (select min(cast(price_datetime as date)) from {{ ref('flights_clean') }}),
        (select max(cast(price_datetime as date)) from {{ ref('flights_clean') }}) + interval 1 day,
        interval 1 day
    ) as t(day)
),

scraped as (
    select
        cast(price_datetime as date)    as day,
        count(*)                        as n_prices,
        count(distinct itinerary_id)    as n_flights
    from {{ ref('flights_clean') }}
    group by 1
)

select
    d.day,
    coalesce(s.n_prices, 0)   as n_prices,
    coalesce(s.n_flights, 0)  as n_flights,
    s.day is null             as is_gap
from days as d
left join scraped as s using (day)
