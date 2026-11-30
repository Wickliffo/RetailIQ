
-- RetailIQ analytical mart: product performance
--
-- Purpose:
-- Provide an item-level analytical dataset for product,
-- category and seller performance reporting.
--
-- Grain:
-- One row per order_id + order_item_id.
--
-- Sources:
-- 1. int_order_items
-- 2. int_orders_enriched
--
-- Supports:
-- - Product sales analysis
-- - Product-category analysis
-- - Seller performance analysis
-- - Freight analysis
-- - Order-date analysis
-- - Delivery context analysis
--
-- Important aggregation warning:
-- Order-level metrics such as total payment value,
-- total order value and review score are intentionally
-- not included as additive item-level measures.
--
-- Joining order-level financial values to item rows
-- can duplicate those values during aggregation.
--
-- Item-level financial definitions:
-- price is merchandise price for the item.
-- freight_value is freight for the item.
-- item_total_value is price + freight.

SELECT

    -- Item-grain identifiers.
    i.order_id,
    i.order_item_id,
    i.product_id,
    i.seller_id,

    -- Product classification.
    i.product_category_name,
    i.product_category_name_english,

    -- Product attributes.
    i.product_name_length,
    i.product_description_length,
    i.product_photos_qty,
    i.product_weight_g,
    i.product_length_cm,
    i.product_height_cm,
    i.product_width_cm,

    -- Item financial measures.
    i.price,
    i.freight_value,

    -- Merchandise value plus freight for this item.
    i.price + i.freight_value AS item_total_value,

    -- Item shipping deadline.
    i.shipping_limit_date,

    -- Order-level operational context.
    o.customer_id,
    o.order_status,
    o.order_purchase_timestamp,

    -- Reporting date dimensions.
    CAST(o.order_purchase_timestamp AS DATE)
        AS order_purchase_date,

    DATE_TRUNC(
        'month',
        o.order_purchase_timestamp
    ) AS order_purchase_month,

    EXTRACT(
        YEAR FROM o.order_purchase_timestamp
    ) AS order_purchase_year,

    -- Delivery completion indicator.
    o.is_delivered,

    -- Delivery lateness indicator.
    o.is_late_delivery,

    -- Derive delivery outcome using the fields
    -- available in int_orders_enriched.
    CASE
        WHEN o.is_late_delivery = TRUE
            THEN 'late'

        WHEN o.is_late_delivery = FALSE
            THEN 'on_time_or_early'

        ELSE 'unclassified'
    END AS delivery_outcome,

    -- Delivery duration in days.
    o.delivery_days,

    -- Difference between actual and estimated
    -- delivery time in days.
    o.delivery_delay_days

FROM {{ ref('int_order_items') }} AS i

-- Join to the unique order-level model.
-- int_orders_enriched must remain unique on order_id.
LEFT JOIN {{ ref('int_orders_enriched') }} AS o

    ON i.order_id = o.order_id

