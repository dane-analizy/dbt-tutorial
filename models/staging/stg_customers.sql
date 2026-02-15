-- models/staging/stg_customers.sql


with source as (
    -- Korzystamy z definicji źródła z Twojego pliku sources.yml
    select * from {{ source('raw_data', 'customers') }}
),

renamed as (
    select
        klient_id as customer_id,
        imie as first_name,
        nazwisko as last_name,
        email,
        miasto as city,
        -- Rzutowanie daty dla pewności, że DuckDB potraktuje to jako DATE
        cast(data_rejestracji as date) as registration_date,
        segment
    from source
)

select * from renamed