-- Batch 16: Business Impact Assessment
-- RetailIQ
--
-- Purpose:
-- Quantify cancellation and late-delivery burden, recorded
-- associated order values, value distributions, and hypothetical
-- proportional improvement scenarios.
--
-- Financial interpretation:
-- Recorded order value is NOT verified financial loss, profit,
-- revenue recovery, or realized savings.
--
-- Scenario interpretation:
-- Reductions are hypothetical proportional assumptions.
-- Fractional order counts represent expected quantities,
-- not literal observed orders.
--
-- Cancellation population:
-- mart_order_performance, is_canceled = TRUE.
--
-- Delivery population:
-- mart_delivery_performance, is_delivered = TRUE,
-- is_late_delivery = TRUE.
--
-- Missing cancellation values are not imputed.
-- No source mart or table is modified.

-- ============================================================
-- 1. Cancellation baseline
-- ============================================================

SELECT
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (WHERE is_canceled = TRUE) AS canceled_orders,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE is_canceled = TRUE)
        / COUNT(*), 2
    ) AS cancellation_rate_pct,
    COUNT(*) FILTER (
        WHERE is_canceled = TRUE
          AND total_order_value IS NOT NULL
    ) AS canceled_orders_with_value,
    COUNT(*) FILTER (
        WHERE is_canceled = TRUE
          AND total_order_value IS NULL
    ) AS canceled_orders_missing_value,
    ROUND(
        SUM(total_order_value) FILTER (WHERE is_canceled = TRUE),
        2
    ) AS recorded_canceled_order_value,
    ROUND(
        AVG(total_order_value) FILTER (WHERE is_canceled = TRUE),
        2
    ) AS mean_canceled_order_value,
    ROUND(
        percentile_cont(0.5) WITHIN GROUP (
            ORDER BY total_order_value
        ) FILTER (WHERE is_canceled = TRUE)::numeric,
        2
    ) AS median_canceled_order_value
FROM retailiq_dbt_marts.mart_order_performance;


-- ============================================================
-- 2. Confirmed-delivery baseline
-- ============================================================

SELECT
    COUNT(*) AS confirmed_deliveries,
    COUNT(*) FILTER (
        WHERE is_late_delivery = TRUE
    ) AS late_deliveries,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE is_late_delivery = TRUE
        ) / COUNT(*), 2
    ) AS late_delivery_rate_pct,
    COUNT(*) FILTER (
        WHERE is_late_delivery = TRUE
          AND total_order_value IS NOT NULL
    ) AS late_orders_with_value,
    COUNT(*) FILTER (
        WHERE is_late_delivery = TRUE
          AND total_order_value IS NULL
    ) AS late_orders_missing_value,
    ROUND(
        SUM(total_order_value) FILTER (
            WHERE is_late_delivery = TRUE
        ), 2
    ) AS recorded_late_order_value,
    ROUND(
        AVG(total_order_value) FILTER (
            WHERE is_late_delivery = TRUE
        ), 2
    ) AS mean_late_order_value,
    ROUND(
        percentile_cont(0.5) WITHIN GROUP (
            ORDER BY total_order_value
        ) FILTER (
            WHERE is_late_delivery = TRUE
        )::numeric, 2
    ) AS median_late_order_value
FROM retailiq_dbt_marts.mart_delivery_performance
WHERE is_delivered = TRUE;


-- ============================================================
-- 3. Cancelled-order value distribution
-- ============================================================

WITH classified AS (
    SELECT
        CASE
            WHEN total_order_value < 50 THEN '<50'
            WHEN total_order_value < 100 THEN '50-100'
            WHEN total_order_value < 200 THEN '100-200'
            WHEN total_order_value < 500 THEN '200-500'
            WHEN total_order_value < 1000 THEN '500-1000'
            ELSE '1000+'
        END AS value_band,
        CASE
            WHEN total_order_value < 50 THEN 1
            WHEN total_order_value < 100 THEN 2
            WHEN total_order_value < 200 THEN 3
            WHEN total_order_value < 500 THEN 4
            WHEN total_order_value < 1000 THEN 5
            ELSE 6
        END AS band_order,
        total_order_value
    FROM retailiq_dbt_marts.mart_order_performance
    WHERE is_canceled = TRUE
      AND total_order_value IS NOT NULL
)
SELECT
    value_band,
    COUNT(*) AS canceled_orders,
    ROUND(SUM(total_order_value), 2) AS associated_value,
    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2
    ) AS share_of_valued_cancellations_pct
FROM classified
GROUP BY value_band, band_order
ORDER BY band_order;


-- ============================================================
-- 4. Late-delivered order value distribution
-- ============================================================

WITH classified AS (
    SELECT
        CASE
            WHEN total_order_value < 50 THEN '<50'
            WHEN total_order_value < 100 THEN '50-100'
            WHEN total_order_value < 200 THEN '100-200'
            WHEN total_order_value < 500 THEN '200-500'
            WHEN total_order_value < 1000 THEN '500-1000'
            ELSE '1000+'
        END AS value_band,
        CASE
            WHEN total_order_value < 50 THEN 1
            WHEN total_order_value < 100 THEN 2
            WHEN total_order_value < 200 THEN 3
            WHEN total_order_value < 500 THEN 4
            WHEN total_order_value < 1000 THEN 5
            ELSE 6
        END AS band_order,
        total_order_value
    FROM retailiq_dbt_marts.mart_delivery_performance
    WHERE is_delivered = TRUE
      AND is_late_delivery = TRUE
      AND total_order_value IS NOT NULL
)
SELECT
    value_band,
    COUNT(*) AS late_orders,
    ROUND(SUM(total_order_value), 2) AS associated_value,
    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2
    ) AS share_of_late_orders_pct
FROM classified
GROUP BY value_band, band_order
ORDER BY band_order;


-- ============================================================
-- 5. Hypothetical improvement scenarios
-- ============================================================

WITH scenarios AS (
    SELECT unnest(
        ARRAY[0.10, 0.20, 0.30]::numeric[]
    ) AS assumed_reduction
),
cancellation_baseline AS (
    SELECT
        COUNT(*) FILTER (
            WHERE is_canceled = TRUE
        ) AS canceled_orders,
        COUNT(*) FILTER (
            WHERE is_canceled = TRUE
              AND total_order_value IS NOT NULL
        ) AS valued_canceled_orders,
        SUM(total_order_value) FILTER (
            WHERE is_canceled = TRUE
        ) AS canceled_order_value
    FROM retailiq_dbt_marts.mart_order_performance
),
delivery_baseline AS (
    SELECT
        COUNT(*) FILTER (
            WHERE is_delivered = TRUE
              AND is_late_delivery = TRUE
        ) AS late_orders,
        SUM(total_order_value) FILTER (
            WHERE is_delivered = TRUE
              AND is_late_delivery = TRUE
        ) AS late_order_value
    FROM retailiq_dbt_marts.mart_delivery_performance
)
SELECT
    s.assumed_reduction * 100 AS assumed_reduction_pct,
    c.canceled_orders * s.assumed_reduction
        AS hypothetical_cancellations_avoided,
    c.valued_canceled_orders * s.assumed_reduction
        AS valued_cancellations_avoided,
    ROUND(
        c.canceled_order_value * s.assumed_reduction,
        2
    ) AS cancellation_associated_value_scenario,
    d.late_orders * s.assumed_reduction
        AS hypothetical_late_orders_avoided,
    ROUND(
        d.late_order_value * s.assumed_reduction,
        2
    ) AS late_order_associated_value_scenario
FROM scenarios s
CROSS JOIN cancellation_baseline c
CROSS JOIN delivery_baseline d
ORDER BY s.assumed_reduction;
