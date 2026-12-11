-- Every price the scraper saw. 
select
    {{ normalize_itinerary_id('itinerary_id') }} as itinerary_id,
    price_datetime,
    cast(price as float)                         as price

from {{ source('scraper', 'prices') }}
where price > 0
