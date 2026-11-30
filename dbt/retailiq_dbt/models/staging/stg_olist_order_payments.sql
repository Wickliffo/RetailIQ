-- RetailIQ staging model: payments
-- Purpose:
-- Standardize payment types and numeric fields.

SELECT

    order_id,

    LOWER(TRIM(payment_type))
        AS payment_type,

    payment_installments::integer
        AS payment_installments,

    payment_value::numeric(12, 2)
        AS payment_value

FROM {{ source('olist', 'order_payments') }}
