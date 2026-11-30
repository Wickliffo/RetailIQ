
-- RetailIQ intermediate model: enriched orders
--
-- Purpose:
-- Combine order-level business summaries with
-- standardized order lifecycle information.
--
-- Grain:
-- One row per order_id from stg_olist_orders.
--
-- Inputs:
-- 1. stg_olist_orders
-- 2. int_order_item_summary
-- 3. int_order_payments_summary
-- 4. int_order_reviews_summary
--
-- Design:
-- All joined summary models are already aggregated
-- to order-level grain.
--
-- LEFT JOINs preserve the order population.
--
-- Delivery classification:
-- A delivered order is classified as late when the
-- actual customer-delivery timestamp is later than
-- the estimated delivery timestamp.
--
-- Undelivered orders are not classified as late
-- deliveries in this model.

SELECT

    -- Order identity and status.
    o.order_id,
    o.customer_id,
    o.order_status,

    -- Order lifecycle timestamps.
    o.order_purchase_timestamp,
    o.order_approved_at,
    o.order_delivered_carrier_date,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,

    -- Delivery completion indicator.
    CASE
        WHEN o.order_status = 'delivered'
            AND o.order_delivered_customer_date IS NOT NULL
        THEN TRUE
        ELSE FALSE
    END AS is_delivered,

    -- Late-delivery indicator.
    CASE
        WHEN o.order_status = 'delivered'
            AND o.order_delivered_customer_date IS NOT NULL
            AND o.order_estimated_delivery_date IS NOT NULL
            AND o.order_delivered_customer_date
                > o.order_estimated_delivery_date
        THEN TRUE

        WHEN o.order_status = 'delivered'
            AND o.order_delivered_customer_date IS NOT NULL
            AND o.order_estimated_delivery_date IS NOT NULL
        THEN FALSE

        ELSE NULL
    END AS is_late_delivery,

    -- Delivery time in days for completed orders.
    CASE
        WHEN o.order_delivered_customer_date IS NOT NULL
            AND o.order_purchase_timestamp IS NOT NULL
        THEN EXTRACT(
            EPOCH FROM (
                o.order_delivered_customer_date
                - o.order_purchase_timestamp
            )
        ) / 86400.0

        ELSE NULL
    END AS delivery_days,

    -- Difference between actual and estimated delivery
    -- in days. Positive means delivered later.
    CASE
        WHEN o.order_delivered_customer_date IS NOT NULL
            AND o.order_estimated_delivery_date IS NOT NULL
        THEN EXTRACT(
            EPOCH FROM (
                o.order_delivered_customer_date
                - o.order_estimated_delivery_date
            )
        ) / 86400.0

        ELSE NULL
    END AS delivery_delay_days,

    -- Item and basket information.
    i.total_items,
    i.total_products,
    i.total_sellers,
    i.total_item_price,
    i.total_freight_value,
    i.total_order_value,
    i.distinct_categories,

    -- Payment information.
    p.payment_records,
    p.total_payment_value,
    p.distinct_payment_types,
    p.max_payment_installments,
    p.avg_payment_installments,

    -- Review information.
    r.review_count,
    r.avg_review_score,
    r.min_review_score,
    r.max_review_score,
    r.negative_review_count,
    r.neutral_review_count,
    r.positive_review_count

FROM {{ ref('stg_olist_orders') }} AS o

-- Order-level item summary.
LEFT JOIN {{ ref('int_order_item_summary') }} AS i
    ON o.order_id = i.order_id

-- Order-level payment summary.
LEFT JOIN {{ ref('int_order_payments_summary') }} AS p
    ON o.order_id = p.order_id

-- Order-level review summary.
LEFT JOIN {{ ref('int_order_reviews_summary') }} AS r
    ON o.order_id = r.order_id

