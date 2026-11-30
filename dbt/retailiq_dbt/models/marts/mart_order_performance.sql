
-- RetailIQ analytical mart: order performance
--
-- Purpose:
-- Provide a reporting-ready order-level dataset
-- for business intelligence and analytical queries.
--
-- Grain:
-- One row per order_id.
--
-- Source:
-- int_orders_enriched
--
-- This mart supports:
-- - Revenue and order-value analysis
-- - Order status reporting
-- - Delivery performance analysis
-- - Customer feedback analysis
-- - Payment analysis
--
-- Financial definitions:
-- total_item_price is merchandise value excluding freight.
-- total_freight_value is freight only.
-- total_order_value is item price plus freight.
-- total_payment_value is recorded payment value.
--
-- These financial measures remain separate.

SELECT

    -- Order identifiers.
    order_id,
    customer_id,

    -- Order lifecycle information.
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date,

    -- Reporting date dimensions.
    CAST(order_purchase_timestamp AS DATE)
        AS order_purchase_date,

    DATE_TRUNC(
        'month',
        order_purchase_timestamp
    ) AS order_purchase_month,

    EXTRACT(
        YEAR FROM order_purchase_timestamp
    ) AS order_purchase_year,

    EXTRACT(
        MONTH FROM order_purchase_timestamp
    ) AS order_purchase_month_number,

    -- Operational indicators.
    is_delivered,
    is_late_delivery,

    CASE
        WHEN is_late_delivery = TRUE
            THEN 'late'

        WHEN is_late_delivery = FALSE
            THEN 'on_time_or_early'

        ELSE 'unclassified'
    END AS delivery_outcome,

    delivery_days,
    delivery_delay_days,

    -- Order-item metrics.
    total_items,
    total_products,
    total_sellers,
    distinct_categories,

    -- Financial measures.
    total_item_price,
    total_freight_value,
    total_order_value,
    total_payment_value,

    -- Payment behavior.
    payment_records,
    distinct_payment_types,
    max_payment_installments,
    avg_payment_installments,

    -- Customer feedback.
    review_count,
    avg_review_score,
    min_review_score,
    max_review_score,
    negative_review_count,
    neutral_review_count,
    positive_review_count,

    -- Reporting indicator for cancellation status.
    CASE
        WHEN order_status = 'canceled'
            THEN TRUE
        ELSE FALSE
    END AS is_canceled

FROM {{ ref('int_orders_enriched') }}

