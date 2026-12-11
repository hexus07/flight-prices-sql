-- mart_overview must be exactly one row.
select count(*) as n from {{ ref('mart_overview') }} having count(*) != 1
