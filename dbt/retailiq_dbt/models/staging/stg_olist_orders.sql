-- RetailIQ staging model: orders
-- Purpose:
-- Standardize order status and timestamp fields.

SELECT

    order_id,
    customer_id,

    LOWER(TRIM(order_status)) AS order_status,

    order_purchase_timestamp::timestamp
        AS order_purchase_timestamp,

    NULLIF(
        TRIM(order_approved_at),
        ''
    )::timestamp AS order_approved_at,

    NULLIF(
        TRIM(order_delivered_carrier_date),
        ''
    )::timestamp AS order_delivered_carrier_date,

    NULLIF(
        TRIM(order_delivered_customer_date),
        ''
    )::timestamp AS order_delivered_customer_date,

    order_estimated_delivery_date::timestamp
        AS order_estimated_delivery_date

FROM {{ source('olist', 'orders') }}
