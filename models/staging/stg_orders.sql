-- models/staging/stg_customers.sql


with source as (
    -- Korzystamy z definicji źródła z Twojego pliku sources.yml
    select * from {{ source('raw_data', 'orders') }}
),

renamed as (
    select
        zamowienie_id as order_id,
        klient_id as customer_id,
        status as order_status,
        metoda_platnosci as payment_method,
        -- Rzutowanie daty dla pewności, że DuckDB potraktuje to jako DATE
        cast(data_zamowienia as date) as order_date
    from source
)

select * from renamed