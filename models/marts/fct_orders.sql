
with orders as (
    select * from {{ ref('stg_orders') }}
),

order_items as (
    select * from {{ ref('stg_order_items') }}
),

payments as (
    select * from {{ ref('stg_payments') }}
),

-- Agregujemy pozycje zamówień, żeby dostać sumy na poziomie zamówienia
order_item_totals as (
    select
        order_id,
        sum(quantity) as total_items,
        sum(quantity * unit_price) as total_order_value
    from order_items
    group by
        1
),
final as (
    select
        orders.order_id,
        orders.customer_id,
        orders.order_date,
        orders.order_status,
        item_totals.total_items,
        item_totals.total_order_value,
        payments.amount as amount_paid,
        payments.payment_channel,
        -- Flaga sprawdzająca, czy zamówienie jest w pełni opłacone
        case
            when payments.amount >= item_totals.total_order_value then true
            else false
        end as is_paid
    from
        orders
        left join order_item_totals as item_totals on orders.order_id = item_totals.order_id
        left join payments on orders.order_id = payments.order_id
)

select * from final