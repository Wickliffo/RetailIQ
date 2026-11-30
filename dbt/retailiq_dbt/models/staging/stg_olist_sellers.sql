-- RetailIQ staging model: sellers
-- Purpose:
-- Standardize seller identifiers and location fields.

SELECT

    seller_id,

    seller_zip_code_prefix::integer
        AS seller_zip_code_prefix,

    seller_city,
    seller_state

FROM {{ source('olist', 'sellers') }}
