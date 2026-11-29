
-- =====================================================
-- RetailIQ
-- Batch 5H: Window Functions
-- Purpose: Ranking, cumulative calculations and comparisons.
-- =====================================================


-- 1. Rank sellers by merchandise value

WITH seller_metrics AS (

    SELECT

        seller_id,
        SUM(price::numeric) AS merchandise_value

    FROM raw.olist_order_items_dataset

    GROUP BY seller_id

)

SELECT

    seller_id,
    merchandise_value,

    RANK() OVER (
        ORDER BY merchandise_value DESC
    ) AS seller_rank,

    DENSE_RANK() OVER (
        ORDER BY merchandise_value DESC
    ) AS seller_dense_rank,

    ROW_NUMBER() OVER (
        ORDER BY merchandise_value DESC
    ) AS seller_row_number

FROM seller_metrics

ORDER BY seller_rank;


-- 2. Monthly order volume and cumulative volume

WITH monthly_orders AS (

    SELECT

        DATE_TRUNC(
            'month',
            order_purchase_timestamp::timestamp
        ) AS purchase_month,

        COUNT(*) AS orders

    FROM raw.olist_orders_dataset

    GROUP BY purchase_month

)

SELECT

    purchase_month,
    orders,

    SUM(orders) OVER (
        ORDER BY purchase_month
    ) AS cumulative_orders

FROM monthly_orders

ORDER BY purchase_month;


-- 3. Monthly order volume and month-over-month change

WITH monthly_orders AS (

    SELECT

        DATE_TRUNC(
            'month',
            order_purchase_timestamp::timestamp
        ) AS purchase_month,

        COUNT(*) AS orders

    FROM raw.olist_orders_dataset

    GROUP BY purchase_month

)

SELECT

    purchase_month,
    orders,

    LAG(orders) OVER (
        ORDER BY purchase_month
    ) AS previous_month_orders,

    orders - LAG(orders) OVER (
        ORDER BY purchase_month
    ) AS absolute_change

FROM monthly_orders

ORDER BY purchase_month;


-- 4. Monthly order volume and percentage change

WITH monthly_orders AS (

    SELECT

        DATE_TRUNC(
            'month',
            order_purchase_timestamp::timestamp
        ) AS purchase_month,

        COUNT(*) AS orders

    FROM raw.olist_orders_dataset

    GROUP BY purchase_month

),

comparison AS (

    SELECT

        purchase_month,
        orders,

        LAG(orders) OVER (
            ORDER BY purchase_month
        ) AS previous_month_orders

    FROM monthly_orders

)

SELECT

    purchase_month,
    orders,
    previous_month_orders,

    ROUND(
        (
            orders - previous_month_orders
        ) * 100.0
        / NULLIF(previous_month_orders, 0),
        2
    ) AS percentage_change

FROM comparison

ORDER BY purchase_month;
