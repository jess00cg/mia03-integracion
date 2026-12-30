-- One Big Table: una fila por orden con canal, dispositivo, producto y reembolsos.

with orders as (

    select * from {{ ref('stg_maven__orders') }}

),

sessions as (

    select * from {{ ref('stg_maven__sessions') }}

),

products as (

    select * from {{ ref('stg_maven__products') }}

),

refunds as (

    select order_id, sum(refund_amount_usd) as refund_usd
    from {{ ref('stg_maven__refunds') }}
    group by order_id

)

select
    o.order_id,
    o.created_at,
    cast(o.order_date as date)            as order_date,
    cast(o.order_month as date)           as order_month,
    o.website_session_id,
    o.user_id,
    o.primary_product_id,
    p.product_name                        as primary_product_name,
    o.items_purchased,
    o.price_usd,
    o.cogs_usd,
    o.margin_usd,
    coalesce(r.refund_usd, 0)             as refund_usd,
    r.refund_usd is not null              as has_refund,
    s.utm_source,
    s.utm_campaign,
    s.device_type,
    s.is_repeat_session,
    case
        when o.price_usd >= 100 then 'High Value'
        when o.price_usd >= 50  then 'Medium Value'
        else 'Low Value'
    end                                   as order_tier
from orders o
left join sessions s
    on s.website_session_id = o.website_session_id
left join products p
    on p.product_id = o.primary_product_id
left join refunds r
    on r.order_id = o.order_id
