
-- RetailIQ analytical mart: delivery performance
--
-- Purpose:
-- Provide a delivery-focused reporting dataset
-- for logistics and operational analysis.
--
-- Grain:
-- One row per order_id.
--
-- Source:
-- mart_order_performance
--
-- Supports:
-- - Late-delivery analysis
-- - Delivery-duration analysis
-- - Actual vs estimated delivery analysis
-- - Monthly logistics reporting
-- - Delivery outcome analysis
--
-- Definitions:
-- delivery_delay_days > 0 means delivered late.
-- delivery_delay_days <= 0 means delivered on time
-- or earlier than the estimated delivery date.
--
-- Undelivered orders are not treated as completed
-- delivery observations.

SELECT

    -- Order identification.
    order_id,
    customer_id,

    -- Order status.
    order_status,

    -- Order lifecycle timestamps.
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date,

    -- Reporting date dimensions.
    order_purchase_date,
    order_purchase_month,
    order_purchase_year,
    order_purchase_month_number,

    -- Delivery classification.
    is_delivered,
    is_late_delivery,
    delivery_outcome,

    -- Actual delivery duration.
    delivery_days,

    -- Difference between actual and estimated delivery.
    delivery_delay_days,

    -- Delivery completion status.
    CASE

        WHEN is_delivered = TRUE
            AND delivery_delay_days > 0
        THEN 'late'

        WHEN is_delivered = TRUE
            AND delivery_delay_days <= 0
        THEN 'on_time_or_early'

        WHEN order_status = 'canceled'
        THEN 'canceled'

        ELSE 'not_delivered'

    END AS delivery_status_category,

    -- Order value context for delivery analysis.
    total_items,
    total_sellers,
    total_item_price,
    total_freight_value,
    total_order_value,

    -- Customer feedback context.
    avg_review_score,
    review_count

FROM {{ ref('mart_order_performance') }}

