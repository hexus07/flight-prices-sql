-- One row per flight: itinerary + leg details.
-- After the departure time is removed from the id, a flight whose time was changed appears
-- more than once. Like build_flights() in the notebook (drop_duplicates(keep="last")),
-- keep the most recently scraped version.

with joined as (
    select
        i.itinerary_id,
        i.scrape_order,
        i.departure_date,
        i.region_from,
        i.region_to,
        i.is_best,
        l.airline_code,
        l.flight_number,
        l.airline_name,
        l.aircraft,
        l.src,
        l.dst,
        l.departure_datetime,
        l.arrival_datetime,
        l.travel_time,
        l.emissions
    from {{ ref('stg_itin') }} as i
    inner join {{ ref('stg_legs') }} as l
        on i.raw_itinerary_id = l.raw_itinerary_id
)

select * exclude (scrape_order)
from joined
qualify row_number() over (
    partition by itinerary_id, src, dst
    order by scrape_order desc
) = 1
