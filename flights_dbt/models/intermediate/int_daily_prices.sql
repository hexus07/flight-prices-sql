-- One price per flight per scrape day, 0-90 days before departure, for flights seen on
-- at least {{ var('min_days_per_flight') }} days (daily_prices() in the notebook).
-- is_spike marks prices more than 3x away from the rolling median of the same flight's
-- nearby days (flag_spikes()); they are kept here and filtered out in the marts.

with last_price_of_day as (
    select
        itinerary_id,
        departure_date,
        cast(price_datetime as date) as scrape_day,
        price
    from {{ ref('flights_clean') }}
    qualify row_number() over (
        partition by itinerary_id, cast(price_datetime as date)
        order by price_datetime desc
    ) = 1
),

enough_days as (
    select *
    from last_price_of_day
    qualify count(*) over (partition by itinerary_id) >= {{ var('min_days_per_flight') }}
),

in_window as (
    select
        *,
        date_diff('day', scrape_day, departure_date) as days_left
    from enough_days
    where date_diff('day', scrape_day, departure_date) between 0 and 90
),

rolling as (
    select
        *,
        median(price) over w as rolling_median,
        count(*)      over w as rolling_n
    from in_window
    window w as (
        partition by itinerary_id
        order by days_left desc
        rows between 3 preceding and 3 following
    )
)

select
    itinerary_id,
    departure_date,
    scrape_day,
    days_left,
    price,
    rolling_median,
    coalesce(
        rolling_n >= 4
        and (price > {{ var('spike_ratio') }} * rolling_median
             or price < rolling_median / {{ var('spike_ratio') }}),
        false
    ) as is_spike
from rolling
