-- RetailIQ staging model: products
-- Purpose:
-- Standardize product attributes and dimensions.
-- Correct the original Olist spelling errors in the raw column names.

SELECT

    product_id,

    product_category_name,

    -- Olist spells "length" as "lenght" in the raw dataset.
    -- We expose correctly spelled names in the staging layer.
    product_name_lenght::integer
        AS product_name_length,

    product_description_lenght::integer
        AS product_description_length,

    product_photos_qty::integer
        AS product_photos_qty,

    product_weight_g::numeric
        AS product_weight_g,

    product_length_cm::numeric
        AS product_length_cm,

    product_height_cm::numeric
        AS product_height_cm,

    product_width_cm::numeric
        AS product_width_cm

FROM {{ source('olist', 'products') }}
