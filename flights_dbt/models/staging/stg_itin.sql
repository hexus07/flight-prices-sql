-- One row per scraped itinerary, id without the departure time.

select
    {{ normalize_itinerary_id('itinerary_id') }} as itinerary_id,
    itinerary_id                                 as raw_itinerary_id,
    rowid                                        as scrape_order,  -- pandas keep="last" = highest rowid
    cast(departure_date as date)                 as departure_date,
    region_from,
    region_to,
    is_best = 1                                  as is_best

from {{ source('scraper', 'itin') }}
