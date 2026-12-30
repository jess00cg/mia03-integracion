-- Grano: un día. Sesiones, órdenes, conversión, revenue y margen.

with sessions as (

    select * from {{ ref('stg_maven__sessions') }}

),

orders as (

    select * from {{ ref('stg_maven__orders') }}

)

select
    cast(s.session_date as date)                              as date,
    count(distinct s.website_session_id)                      as sessions,
    count(distinct o.order_id)                                as orders,
    round(100.0 * count(distinct o.order_id)
          / nullif(count(distinct s.website_session_id), 0), 2) as conversion_rate,
    coalesce(sum(o.price_usd), 0)                             as revenue,
    coalesce(sum(o.margin_usd), 0)                            as margin
from sessions s
left join orders o
    on o.website_session_id = s.website_session_id
group by 1
