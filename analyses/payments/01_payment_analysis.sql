-- RetailIQ: Payment & Supporting Data Analysis
-- Population and reconciliation checks, payment methods,
-- payment combinations, installments and payment/order outcomes.

-- ============================================================
-- 1. PAYMENT RECORD BASELINE
-- ============================================================

SELECT
    COUNT(*) AS payment_records,
    COUNT(DISTINCT order_id) AS unique_orders,
    COUNT(DISTINCT payment_type) AS payment_types,
    COUNT(*) FILTER (WHERE payment_type IS NULL) AS null_payment_types,
    COUNT(*) FILTER (WHERE payment_value IS NULL) AS null_payment_values
FROM retailiq_dbt_staging.stg_olist_order_payments;


-- ============================================================
-- 2. PAYMENT TYPE DISTRIBUTION
-- ============================================================

SELECT
    payment_type,
    COUNT(*) AS payment_records,
    COUNT(DISTINCT order_id) AS orders,
    ROUND(AVG(payment_value)::numeric, 2) AS avg_payment_value,
    ROUND(SUM(payment_value)::numeric, 2) AS total_payment_value
FROM retailiq_dbt_staging.stg_olist_order_payments
GROUP BY payment_type
ORDER BY payment_records DESC;


-- ============================================================
-- 3. PAYMENT RECORD COUNT PER ORDER
-- ============================================================

SELECT
    payment_record_count,
    COUNT(*) AS orders
FROM (
    SELECT
        order_id,
        COUNT(*) AS payment_record_count
    FROM retailiq_dbt_staging.stg_olist_order_payments
    GROUP BY order_id
) payment_counts
GROUP BY payment_record_count
ORDER BY payment_record_count;


-- ============================================================
-- 4. PAYMENT INSTALLMENTS BY PAYMENT METHOD
-- ============================================================

SELECT
    payment_type,
    payment_installments,
    COUNT(*) AS payment_records,
    COUNT(DISTINCT order_id) AS orders,
    ROUND(AVG(payment_value)::numeric, 2) AS avg_payment_value,
    ROUND(SUM(payment_value)::numeric, 2) AS total_payment_value
FROM retailiq_dbt_staging.stg_olist_order_payments
GROUP BY payment_type, payment_installments
ORDER BY payment_type, payment_installments;


-- ============================================================
-- 5. INSTALLMENT INCONSISTENCIES AT ORDER LEVEL
-- ============================================================

SELECT
    order_id,
    COUNT(*) AS payment_records,
    COUNT(DISTINCT payment_installments) AS distinct_installment_values,
    ARRAY_AGG(DISTINCT payment_installments ORDER BY payment_installments)
        AS installment_values,
    SUM(payment_value) AS total_payment_value
FROM retailiq_dbt_staging.stg_olist_order_payments
GROUP BY order_id
HAVING COUNT(DISTINCT payment_installments) > 1
ORDER BY distinct_installment_values DESC, payment_records DESC;


-- ============================================================
-- 6. PAYMENT VS ORDER VALUE RECONCILIATION
-- CONFIRMED DELIVERED ORDERS
-- ============================================================

WITH payment_totals AS (
    SELECT
        order_id,
        SUM(payment_value) AS total_payment_value
    FROM retailiq_dbt_staging.stg_olist_order_payments
    GROUP BY order_id
),
reconciliation AS (
    SELECT
        o.order_id,
        o.total_order_value,
        p.total_payment_value,
        p.total_payment_value - o.total_order_value AS difference
    FROM retailiq_dbt_marts.mart_order_performance o
    LEFT JOIN payment_totals p
        ON o.order_id = p.order_id
    WHERE o.is_delivered = TRUE
)
SELECT
    COUNT(*) AS confirmed_delivered_orders,
    COUNT(*) FILTER (WHERE total_payment_value IS NULL)
        AS missing_payments,
    COUNT(*) FILTER (
        WHERE total_payment_value IS NOT NULL
          AND total_order_value IS NOT NULL
          AND ABS(difference) <= 0.01
    ) AS matched,
    COUNT(*) FILTER (
        WHERE total_payment_value IS NOT NULL
          AND total_order_value IS NOT NULL
          AND difference > 0.01
    ) AS payment_above_order_value,
    COUNT(*) FILTER (
        WHERE total_payment_value IS NOT NULL
          AND total_order_value IS NOT NULL
          AND difference < -0.01
    ) AS payment_below_order_value,
    COUNT(*) FILTER (
        WHERE total_order_value IS NULL
    ) AS null_order_values
FROM reconciliation;


-- ============================================================
-- 7. RECONCILIATION EXCEPTION SEVERITY
-- ============================================================

WITH payment_totals AS (
    SELECT
        order_id,
        SUM(payment_value) AS total_payment_value
    FROM retailiq_dbt_staging.stg_olist_order_payments
    GROUP BY order_id
),
exceptions AS (
    SELECT
        o.order_id,
        p.total_payment_value - o.total_order_value AS difference
    FROM retailiq_dbt_marts.mart_order_performance o
    JOIN payment_totals p
        ON o.order_id = p.order_id
    WHERE o.is_delivered = TRUE
      AND o.total_order_value IS NOT NULL
      AND ABS(p.total_payment_value - o.total_order_value) > 0.01
)
SELECT
    CASE
        WHEN ABS(difference) <= 1 THEN '0.01 to 1'
        WHEN ABS(difference) <= 5 THEN '1.01 to 5'
        WHEN ABS(difference) <= 20 THEN '5.01 to 20'
        WHEN ABS(difference) <= 50 THEN '20.01 to 50'
        WHEN ABS(difference) <= 100 THEN '50.01 to 100'
        ELSE 'Above 100'
    END AS discrepancy_band,
    COUNT(*) AS orders,
    ROUND(AVG(ABS(difference))::numeric, 2) AS avg_abs_difference,
    ROUND(SUM(ABS(difference))::numeric, 2) AS total_abs_difference
FROM exceptions
GROUP BY
    CASE
        WHEN ABS(difference) <= 1 THEN '0.01 to 1'
        WHEN ABS(difference) <= 5 THEN '1.01 to 5'
        WHEN ABS(difference) <= 20 THEN '5.01 to 20'
        WHEN ABS(difference) <= 50 THEN '20.01 to 50'
        WHEN ABS(difference) <= 100 THEN '50.01 to 100'
        ELSE 'Above 100'
    END
ORDER BY discrepancy_band;


-- ============================================================
-- 8. PAYMENT COMPLEXITY VS RECONCILIATION STATUS
-- ============================================================

WITH payment_totals AS (
    SELECT
        order_id,
        SUM(payment_value) AS total_payment_value
    FROM retailiq_dbt_staging.stg_olist_order_payments
    GROUP BY order_id
),
payment_complexity AS (
    SELECT
        order_id,
        COUNT(*) AS payment_records,
        COUNT(DISTINCT payment_type) AS payment_types,
        COUNT(DISTINCT payment_installments)
            AS distinct_installment_values
    FROM retailiq_dbt_staging.stg_olist_order_payments
    GROUP BY order_id
),
reconciliation AS (
    SELECT
        o.order_id,
        CASE
            WHEN p.total_payment_value IS NULL THEN 'missing_payment'
            WHEN ABS(p.total_payment_value - o.total_order_value) <= 0.01
                THEN 'matched'
            WHEN p.total_payment_value - o.total_order_value > 0.01
                THEN 'payment_above'
            ELSE 'payment_below'
        END AS reconciliation_status
    FROM retailiq_dbt_marts.mart_order_performance o
    LEFT JOIN payment_totals p
        ON o.order_id = p.order_id
    WHERE o.is_delivered = TRUE
)
SELECT
    r.reconciliation_status,
    COUNT(*) AS orders,
    ROUND(AVG(c.payment_records)::numeric, 2)
        AS avg_payment_records,
    ROUND(AVG(c.payment_types)::numeric, 2)
        AS avg_payment_types,
    COUNT(*) FILTER (
        WHERE c.payment_types > 1
    ) AS multiple_payment_types,
    COUNT(*) FILTER (
        WHERE c.distinct_installment_values > 1
    ) AS inconsistent_installments
FROM reconciliation r
LEFT JOIN payment_complexity c
    ON r.order_id = c.order_id
GROUP BY r.reconciliation_status
ORDER BY r.reconciliation_status;


-- ============================================================
-- 9. PAYMENT METHOD COMBINATIONS
-- CONFIRMED DELIVERED ORDERS
-- ============================================================

WITH delivered_payments AS (
    SELECT
        p.order_id,
        p.payment_type
    FROM retailiq_dbt_staging.stg_olist_order_payments p
    JOIN retailiq_dbt_marts.mart_order_performance o
        ON p.order_id = o.order_id
    WHERE o.is_delivered = TRUE
),
order_payment_combinations AS (
    SELECT
        order_id,
        STRING_AGG(
            DISTINCT payment_type,
            ' + ' ORDER BY payment_type
        ) AS payment_combination
    FROM delivered_payments
    GROUP BY order_id
)
SELECT
    payment_combination,
    COUNT(*) AS orders,
    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage_of_delivered_orders
FROM order_payment_combinations
GROUP BY payment_combination
ORDER BY orders DESC;


-- ============================================================
-- 10. CREDIT CARD INSTALLMENT DISTRIBUTION
-- ============================================================

WITH credit_card_orders AS (
    SELECT
        p.order_id,
        COUNT(*) AS credit_card_records,
        COUNT(DISTINCT p.payment_installments)
            AS distinct_installment_values,
        MIN(p.payment_installments) AS installment_count,
        SUM(p.payment_value) AS credit_card_payment_value
    FROM retailiq_dbt_staging.stg_olist_order_payments p
    JOIN retailiq_dbt_marts.mart_order_performance o
        ON p.order_id = o.order_id
    WHERE o.is_delivered = TRUE
      AND p.payment_type = 'credit_card'
    GROUP BY p.order_id
)
SELECT
    installment_count,
    COUNT(*) AS orders,
    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage_of_credit_card_orders,
    ROUND(AVG(credit_card_payment_value)::numeric, 2)
        AS avg_card_payment_value,
    COUNT(*) FILTER (
        WHERE distinct_installment_values > 1
    ) AS inconsistent_installment_orders
FROM credit_card_orders
GROUP BY installment_count
ORDER BY installment_count;


-- ============================================================
-- 11. PAYMENT VALUE BY INSTALLMENT BAND
-- ============================================================

WITH credit_card_orders AS (
    SELECT
        p.order_id,
        MIN(p.payment_installments) AS installment_count,
        SUM(p.payment_value) AS order_payment_value
    FROM retailiq_dbt_staging.stg_olist_order_payments p
    JOIN retailiq_dbt_marts.mart_order_performance o
        ON p.order_id = o.order_id
    WHERE o.is_delivered = TRUE
      AND p.payment_type = 'credit_card'
    GROUP BY p.order_id
),
banded_orders AS (
    SELECT
        order_id,
        order_payment_value,
        CASE
            WHEN installment_count = 1 THEN '1 installment'
            WHEN installment_count BETWEEN 2 AND 3
                THEN '2-3 installments'
            WHEN installment_count BETWEEN 4 AND 6
                THEN '4-6 installments'
            WHEN installment_count BETWEEN 7 AND 10
                THEN '7-10 installments'
            ELSE '11+ installments'
        END AS installment_band
    FROM credit_card_orders
)
SELECT
    installment_band,
    COUNT(*) AS orders,
    ROUND(AVG(order_payment_value)::numeric, 2)
        AS average_order_payment,
    ROUND(
        PERCENTILE_CONT(0.5) WITHIN GROUP (
            ORDER BY order_payment_value
        )::numeric,
        2
    ) AS median_order_payment,
    ROUND(
        PERCENTILE_CONT(0.9) WITHIN GROUP (
            ORDER BY order_payment_value
        )::numeric,
        2
    ) AS p90_order_payment
FROM banded_orders
GROUP BY installment_band
ORDER BY
    CASE installment_band
        WHEN '1 installment' THEN 1
        WHEN '2-3 installments' THEN 2
        WHEN '4-6 installments' THEN 3
        WHEN '7-10 installments' THEN 4
        ELSE 5
    END;


-- ============================================================
-- 12. PAYMENT METHOD BY ORDER STATUS
-- ============================================================

SELECT
    o.order_status,
    p.payment_type,
    COUNT(*) AS payment_records,
    COUNT(DISTINCT p.order_id) AS orders,
    ROUND(AVG(p.payment_value)::numeric, 2)
        AS avg_payment_record_value,
    ROUND(SUM(p.payment_value)::numeric, 2)
        AS total_payment_value
FROM retailiq_dbt_staging.stg_olist_order_payments p
JOIN retailiq_dbt_marts.mart_order_performance o
    ON p.order_id = o.order_id
GROUP BY
    o.order_status,
    p.payment_type
ORDER BY
    o.order_status,
    orders DESC;
