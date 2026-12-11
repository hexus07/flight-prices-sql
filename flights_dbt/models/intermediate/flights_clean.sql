-- Every valid price with its flight details: the same table as flights_clean.parquet
-- (prepare() + add_features() in the notebook). Prices without a known flight are dropped.

select
    p.itinerary_id,
    p.price_datetime,
    p.price,
    date_diff('day', cast(p.price_datetime as date), cast(f.departure_datetime as date)) as days_to_departure,
    f.* exclude (itinerary_id)

from {{ ref('stg_prices') }} as p
inner join {{ ref('int_flights') }} as f
    on p.itinerary_id = f.itinerary_id
