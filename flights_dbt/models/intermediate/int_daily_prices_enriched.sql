-- Clean daily prices (spikes removed) with the flight and airline attributes the marts need.

select
    d.itinerary_id,
    d.departure_date,
    d.scrape_day,
    d.days_left,
    {{ days_left_bucket('d.days_left') }} as days_left_bucket,
    d.price,
    f.airline_code,
    f.airline_name,
    a.carrier_type,
    f.src,
    f.dst,
    f.region_from,
    f.region_to,
    f.is_best

from {{ ref('int_daily_prices') }} as d
inner join {{ ref('int_flights') }} as f on d.itinerary_id = f.itinerary_id
left join {{ ref('airlines') }} as a on f.airline_code = a.airline_code
where not d.is_spike
