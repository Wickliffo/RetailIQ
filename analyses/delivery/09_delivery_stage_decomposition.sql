-- Batch 13: Delivery stage decomposition
--
-- Purpose:
-- Examine the time between purchase, carrier handoff and customer delivery.
-- Invalid timestamp sequences are excluded, not silently corrected.
--
-- Stage definitions:
-- Pre-handoff  = purchase to carrier handoff
-- Post-handoff = carrier handoff to customer delivery
-- Total        = purchase to customer delivery

-- 1. Validate timestamp completeness and chronological order.

SELECT
    COUNT(*) AS confirmed_deliveries,
    COUNT(*) FILTER (
        WHERE order_delivered_carrier_date IS NULL
    ) AS missing_carrier_timestamp,
    COUNT(*) FILTER (
        WHERE order_delivered_customer_date IS NULL
    ) AS missing_customer_timestamp,
    COUNT(*) FILTER (
        WHERE order_delivered_carrier_date < order_purchase_timestamp
    ) AS carrier_before_purchase,
    COUNT(*) FILTER (
        WHERE order_delivered_customer_date < order_delivered_carrier_date
    ) AS customer_before_carrier,
    COUNT(*) FILTER (
        WHERE order_purchase_timestamp IS NOT NULL
          AND order_delivered_carrier_date IS NOT NULL
          AND order_delivered_customer_date IS NOT NULL
          AND order_delivered_carrier_date >= order_purchase_timestamp
          AND order_delivered_customer_date >= order_delivered_carrier_date
    ) AS valid_complete_sequences
FROM retailiq_dbt_marts.mart_delivery_performance
WHERE is_delivered = TRUE;


-- 2. Count invalid sequences by reason and delivery outcome.

WITH invalid_deliveries AS (
    SELECT
        is_late_delivery,
        CASE
            WHEN order_delivered_carrier_date IS NULL
                THEN 'Missing carrier timestamp'
            WHEN order_delivered_carrier_date < order_purchase_timestamp
                THEN 'Carrier before purchase'
            WHEN order_delivered_customer_date IS NULL
                THEN 'Missing customer timestamp'
            WHEN order_delivered_customer_date < order_delivered_carrier_date
                THEN 'Customer before carrier'
            ELSE 'Other timestamp issue'
        END AS exclusion_reason
    FROM retailiq_dbt_marts.mart_delivery_performance
    WHERE is_delivered = TRUE
      AND (
          order_purchase_timestamp IS NULL
          OR order_delivered_carrier_date IS NULL
          OR order_delivered_customer_date IS NULL
          OR order_delivered_carrier_date < order_purchase_timestamp
          OR order_delivered_customer_date < order_delivered_carrier_date
      )
)
SELECT
    exclusion_reason,
    COUNT(*) AS excluded_orders,
    COUNT(*) FILTER (
        WHERE is_late_delivery = TRUE
    ) AS late_orders,
    COUNT(*) FILTER (
        WHERE is_late_delivery = FALSE
    ) AS on_time_or_early_orders
FROM invalid_deliveries
GROUP BY exclusion_reason
ORDER BY excluded_orders DESC;


-- 3. Overall delivery stage duration distributions.

WITH valid_deliveries AS (
    SELECT
        EXTRACT(
            EPOCH FROM (
                order_delivered_carrier_date - order_purchase_timestamp
            )
        ) / 86400.0 AS pre_handoff_days,
        EXTRACT(
            EPOCH FROM (
                order_delivered_customer_date - order_delivered_carrier_date
            )
        ) / 86400.0 AS post_handoff_days,
        EXTRACT(
            EPOCH FROM (
                order_delivered_customer_date - order_purchase_timestamp
            )
        ) / 86400.0 AS total_delivery_days
    FROM retailiq_dbt_marts.mart_delivery_performance
    WHERE is_delivered = TRUE
      AND order_purchase_timestamp IS NOT NULL
      AND order_delivered_carrier_date IS NOT NULL
      AND order_delivered_customer_date IS NOT NULL
      AND order_delivered_carrier_date >= order_purchase_timestamp
      AND order_delivered_customer_date >= order_delivered_carrier_date
),
stage_durations AS (
    SELECT
        'Pre-handoff' AS delivery_stage,
        pre_handoff_days AS duration_days
    FROM valid_deliveries

    UNION ALL

    SELECT
        'Post-handoff',
        post_handoff_days
    FROM valid_deliveries

    UNION ALL

    SELECT
        'Total delivery',
        total_delivery_days
    FROM valid_deliveries
)
SELECT
    delivery_stage,
    COUNT(*) AS orders,
    ROUND(AVG(duration_days)::numeric, 2) AS mean_days,
    ROUND(PERCENTILE_CONT(0.50) WITHIN GROUP (
        ORDER BY duration_days
    )::numeric, 2) AS median_days,
    ROUND(PERCENTILE_CONT(0.75) WITHIN GROUP (
        ORDER BY duration_days
    )::numeric, 2) AS p75_days,
    ROUND(PERCENTILE_CONT(0.90) WITHIN GROUP (
        ORDER BY duration_days
    )::numeric, 2) AS p90_days,
    ROUND(PERCENTILE_CONT(0.95) WITHIN GROUP (
        ORDER BY duration_days
    )::numeric, 2) AS p95_days,
    ROUND(MAX(duration_days)::numeric, 2) AS max_days
FROM stage_durations
GROUP BY delivery_stage
ORDER BY CASE delivery_stage
    WHEN 'Pre-handoff' THEN 1
    WHEN 'Post-handoff' THEN 2
    ELSE 3
END;


-- 4. Compare delivery stage durations by delivery outcome.

WITH valid_deliveries AS (
    SELECT
        is_late_delivery,
        EXTRACT(
            EPOCH FROM (
                order_delivered_carrier_date - order_purchase_timestamp
            )
        ) / 86400.0 AS pre_handoff_days,
        EXTRACT(
            EPOCH FROM (
                order_delivered_customer_date - order_delivered_carrier_date
            )
        ) / 86400.0 AS post_handoff_days,
        EXTRACT(
            EPOCH FROM (
                order_delivered_customer_date - order_purchase_timestamp
            )
        ) / 86400.0 AS total_delivery_days
    FROM retailiq_dbt_marts.mart_delivery_performance
    WHERE is_delivered = TRUE
      AND order_purchase_timestamp IS NOT NULL
      AND order_delivered_carrier_date IS NOT NULL
      AND order_delivered_customer_date IS NOT NULL
      AND order_delivered_carrier_date >= order_purchase_timestamp
      AND order_delivered_customer_date >= order_delivered_carrier_date
),
stage_durations AS (
    SELECT
        CASE
            WHEN is_late_delivery THEN 'Late'
            ELSE 'On-time or early'
        END AS delivery_group,
        'Pre-handoff' AS delivery_stage,
        pre_handoff_days AS duration_days
    FROM valid_deliveries

    UNION ALL

    SELECT
        CASE
            WHEN is_late_delivery THEN 'Late'
            ELSE 'On-time or early'
        END,
        'Post-handoff',
        post_handoff_days
    FROM valid_deliveries

    UNION ALL

    SELECT
        CASE
            WHEN is_late_delivery THEN 'Late'
            ELSE 'On-time or early'
        END,
        'Total delivery',
        total_delivery_days
    FROM valid_deliveries
)
SELECT
    delivery_stage,
    delivery_group,
    COUNT(*) AS orders,
    ROUND(AVG(duration_days)::numeric, 2) AS mean_days,
    ROUND(PERCENTILE_CONT(0.50) WITHIN GROUP (
        ORDER BY duration_days
    )::numeric, 2) AS median_days,
    ROUND(PERCENTILE_CONT(0.90) WITHIN GROUP (
        ORDER BY duration_days
    )::numeric, 2) AS p90_days
FROM stage_durations
GROUP BY delivery_stage, delivery_group
ORDER BY
    CASE delivery_stage
        WHEN 'Pre-handoff' THEN 1
        WHEN 'Post-handoff' THEN 2
        ELSE 3
    END,
    CASE delivery_group
        WHEN 'Late' THEN 1
        ELSE 2
    END;
