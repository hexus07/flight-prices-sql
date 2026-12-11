-- Per route: typical price, and how much more you pay booking in the last 2 weeks
-- compared with 60-89 days before departure.
-- Grain: one row per src-dst airport pair.

with by_bucket as (
    select
        src,
        dst,
        any_value(region_from)  as region_from,
        any_value(region_to)    as region_to,
        days_left_bucket,
        median(price)           as median_price
    from {{ ref('int_daily_prices_enriched') }}
    group by src, dst, days_left_bucket
),

route_totals as (
    select
        src,
        dst,
        count(distinct itinerary_id)   as n_flights,
        count(distinct airline_code)   as n_airlines,
        round(median(price), 2)        as median_price
    from {{ ref('int_daily_prices_enriched') }}
    group by src, dst
)

select
    t.src,
    t.dst,
    any_value(b.region_from)                                           as region_from,
    any_value(b.region_to)                                             as region_to,
    t.n_flights,
    t.n_airlines,
    t.median_price,
    round(max(b.median_price) filter (where b.days_left_bucket = '60-89'), 2) as median_price_60_89,
    round(max(b.median_price) filter (where b.days_left_bucket = '0-13'), 2)  as median_price_0_13,
    round(100.0 * (max(b.median_price) filter (where b.days_left_bucket = '0-13')
                 / max(b.median_price) filter (where b.days_left_bucket = '60-89') - 1), 1)
                                                                       as late_booking_premium_pct,
    arg_min(b.days_left_bucket, b.median_price)                        as cheapest_bucket

from route_totals as t
inner join by_bucket as b using (src, dst)
group by t.src, t.dst, t.n_flights, t.n_airlines, t.median_price
