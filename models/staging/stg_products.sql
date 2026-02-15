-- models/staging/stg_customers.sql


with source as (
    -- Korzystamy z definicji źródła z Twojego pliku sources.yml
    select * from {{ source('raw_data', 'products') }}
),

renamed as (
    select
        produkt_id as product_id,
        nazwa as product_name,
        kategoria as category,
        cena as price,
        aktywny as is_active
    from source
)

select * from renamed