-- How the price changes as departure gets closer.
-- Medians are computed for every region pair and carrier type AND for 'All' of them
-- (GROUPING SETS), so a dashboard never has to average medians, which would give wrong numbers.
-- Grain: days_left x region_from x region_to x carrier_type, with 'All' rows.
-- A flight has one price per day, so at a given days_left n_prices is also the number of flights.
-- The scraper visited flights at fixed distances from departure (about every 4 days); other
-- days_left values have only a few prices. is_regular_scrape_day marks the regular ones,
-- so a chart can hide the noisy points.

with grouped as (
    select
        days_left,
        coalesce(region_from, 'All')                       as region_from,
        coalesce(region_to, 'All')                         as region_to,
        coalesce(carrier_type, 'All')                      as carrier_type,
        count(*)                                           as n_prices,
        avg(price)                                         as avg_price,
        quantile_cont(price, [0.25, 0.5, 0.75])            as q      -- one pass for 3 quantiles
    from {{ ref('int_daily_prices_enriched') }}
    group by grouping sets (
        (days_left, region_from, region_to, carrier_type),
        (days_left, region_from, region_to),
        (days_left, carrier_type),
        (days_left)
    )
),

regular_days as (
    select days_left
    from grouped
    where region_from = 'All' and region_to = 'All' and carrier_type = 'All'
      and n_prices >= {{ var('min_prices_regular_day') }}
)

select
    days_left,
    {{ days_left_bucket('days_left') }}  as days_left_bucket,
    days_left in (select days_left from regular_days) as is_regular_scrape_day,
    region_from,
    region_to,
    carrier_type,
    n_prices,
    round(q[2], 2)                       as median_price,
    round(avg_price, 2)                  as avg_price,
    round(q[1], 2)                       as p25_price,
    round(q[3], 2)                       as p75_price
from grouped
