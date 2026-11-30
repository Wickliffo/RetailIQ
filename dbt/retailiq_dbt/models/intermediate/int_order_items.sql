-- RetailIQ intermediate model: order items
--
-- Purpose:
-- Enrich item-level order records with product attributes
-- and translated product categories.
--
-- Grain:
-- One row per order item.
--
-- Design:
-- LEFT JOINs preserve order-item records even when
-- product metadata or category translation is missing.

WITH order_items AS (

    -- Standardized order-item records from staging.
    SELECT
        order_id,
        order_item_id,
        product_id,
        seller_id,
        shipping_limit_date,
        price,
        freight_value

    FROM {{ ref('stg_olist_order_items') }}

),

products AS (

    -- Product attributes and original category identifiers.
    SELECT
        product_id,
        product_category_name,
        product_name_length,
        product_description_length,
        product_photos_qty,
        product_weight_g,
        product_length_cm,
        product_height_cm,
        product_width_cm

    FROM {{ ref('stg_olist_products') }}

),

category_translation AS (

    -- English category names where available.
    SELECT
        product_category_name,
        product_category_name_english

    FROM {{ ref('stg_product_category_translation') }}

)

SELECT

    -- Order-item identifiers.
    oi.order_id,
    oi.order_item_id,
    oi.product_id,
    oi.seller_id,

    -- Item financial attributes.
    oi.price,
    oi.freight_value,

    -- Item shipping deadline.
    oi.shipping_limit_date,

    -- Product classification.
    p.product_category_name,
    ct.product_category_name_english,

    -- Product attributes.
    p.product_name_length,
    p.product_description_length,
    p.product_photos_qty,
    p.product_weight_g,
    p.product_length_cm,
    p.product_height_cm,
    p.product_width_cm

FROM order_items AS oi

LEFT JOIN products AS p
    ON oi.product_id = p.product_id

LEFT JOIN category_translation AS ct
    ON p.product_category_name = ct.product_category_name

