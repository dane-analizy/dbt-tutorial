-- models/staging/stg_customers.sql


with source as (
    -- Korzystamy z definicji źródła z Twojego pliku sources.yml
    select * from {{ source('raw_data', 'payments') }}
),

renamed as (
    select
        platnosc_id as payment_id,
        zamowienie_id as order_id,
        kwota as amount,
        -- Rzutowanie daty dla pewności, że DuckDB potraktuje to jako DATE
        cast(data_platnosci as date) as payment_date,
        kanal as payment_channel
    from source
)

select * from renamed