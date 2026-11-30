-- RetailIQ staging model: geolocation
-- Purpose:
-- Convert geographic coordinates and standardize location data.

SELECT

    geolocation_zip_code_prefix::integer
        AS geolocation_zip_code_prefix,

    geolocation_lat::numeric
        AS geolocation_lat,

    geolocation_lng::numeric
        AS geolocation_lng,

    geolocation_city,
    geolocation_state

FROM {{ source('olist', 'geolocation') }}
