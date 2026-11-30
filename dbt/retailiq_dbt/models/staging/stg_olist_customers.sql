-- RetailIQ staging model: customers
-- Purpose:
-- Standardize customer identifiers and location fields.

SELECT

    customer_id,
    customer_unique_id,

    customer_zip_code_prefix::integer
        AS customer_zip_code_prefix,

    customer_city,
    customer_state


FROM {{ source('olist', 'customers') }}
