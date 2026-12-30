select
    order_item_refund_id,
    order_item_id,
    order_id,
    refund_amount_usd,
    created_at as refunded_at
from {{ source('raw', 'order_item_refunds') }}
