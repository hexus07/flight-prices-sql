-- One row with the headline numbers for the top of the dashboard.

with prices as (
    select * from {{ ref('int_daily_prices_enriched') }}
),

drops as (
    select carrier_type, sum(n_flights * pct_flights_dropped) / sum(n_flights) as pct_dropped
    from {{ ref('mart_airline_price_drops') }}
    group by carrier_type
)

select
    (select count(*) from {{ ref('flights_clean') }})                         as n_prices_scraped,
    count(distinct itinerary_id)                                              as n_flights_analysed,
    count(distinct airline_code)                                              as n_airlines,
    count(distinct src || '-' || dst)                                         as n_routes,
    round(median(price) filter (where days_left_bucket = '60-89'), 2)         as median_price_60_89,
    round(median(price) filter (where days_left_bucket = '0-13'), 2)          as median_price_0_13,
    round(100.0 * (median(price) filter (where days_left_bucket = '0-13')
                 / median(price) filter (where days_left_bucket = '60-89') - 1), 1)
                                                                              as late_booking_premium_pct,
    (select round(pct_dropped, 1) from drops where carrier_type = 'low_cost')     as pct_dropped_low_cost,
    (select round(pct_dropped, 1) from drops where carrier_type = 'full_service') as pct_dropped_full_service,
    (select count(*) filter (where is_gap) from {{ ref('mart_scraper_coverage') }}) as scraper_gap_days

from prices
