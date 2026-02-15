with source as (
    -- Korzystamy z definicji źródła z Twojego pliku sources.yml
    select * from {{ source('raw_data', 'order_items') }}
),

renamed as (
    select
        zamowienie_id as order_id,
        pozycja_id as order_item_id,
        produkt_id as product_id,
        ilosc as quantity,
        cena_jednostkowa as unit_price
    from source
)

select * from renamed