-- Flight details per itinerary (airline, airports, times, emissions).

select
    itinerary_id                                          as raw_itinerary_id,
    {{ normalize_itinerary_id('itinerary_id') }}          as itinerary_id,
    airline_code,
    airline_code || trim(cast(flight_number as varchar))  as flight_number,  -- FR + 8257 -> FR8257
    airline_name,
    aircraft,
    src,
    dst,
    departure_datetime,
    arrival_datetime,
    travel_time,
    emissions

from {{ source('scraper', 'legs') }}
