-- How the price changes as departure gets closer, per region pair and carrier type.
-- Grain: days_left x region_from x region_to x carrier_type.

select
    days_left,
    days_left_bucket,
    region_from,
    region_to,
    carrier_type,
    count(*)                          as n_prices,
    count(distinct itinerary_id)      as n_flights,
    round(median(price), 2)           as median_price,
    round(avg(price), 2)              as avg_price,
    round(quantile_cont(price, 0.25), 2) as p25_price,
    round(quantile_cont(price, 0.75), 2) as p75_price

from {{ ref('int_daily_prices_enriched') }}
group by all
