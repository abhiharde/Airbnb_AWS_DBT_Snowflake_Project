{{config(materialized = 'incremental', key = 'listing_id')}}

SELECT
    listing_id,
    HOST_ID,
    property_type,
    room_type,
    city,
    country,
    accommodates,
    bathrooms,
    bedrooms,
    PRICE_PER_NIGHT,
    {{tag('cast(PRICE_PER_NIGHT as INT)')}} AS PRICE_PER_NIGHT_TAG,
    CREATED_AT
FROM {{ ref('bronze_listings') }}

{% if is_incremental() %}
    WHERE CREATED_AT > (SELECT COALESCE(MAX(CREATED_AT), '1900-01-01') FROM {{ this }})
{% endif %}