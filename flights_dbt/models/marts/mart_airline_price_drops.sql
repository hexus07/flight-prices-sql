-- Per airline: how often a flight later became at least 3% cheaper than when first seen,
-- and by how much. (Notebook finding: low-cost carriers drop prices much more often.)
-- Grain: one row per airline.

with per_flight as (
    select
        itinerary_id,
        airline_code,
        any_value(airline_name)                 as airline_name,
        any_value(carrier_type)                 as carrier_type,
        arg_max(price, days_left)               as first_price,   -- earliest scrape = most days left
        min(price)                              as min_price,
        median(price)                           as median_price
    from {{ ref('int_daily_prices_enriched') }}
    group by itinerary_id, airline_code
)

select
    airline_code,
    any_value(airline_name)                                            as airline_name,
    any_value(carrier_type)                                            as carrier_type,
    count(*)                                                           as n_flights,
    round(median(median_price), 2)                                     as median_price,
    round(100.0 * avg((min_price <= 0.97 * first_price)::int), 1)      as pct_flights_dropped,
    round(100.0 * avg((first_price - min_price) / first_price)
          filter (where min_price <= 0.97 * first_price), 1)           as avg_drop_pct_when_dropped

from per_flight
group by airline_code
having count(*) >= 50
