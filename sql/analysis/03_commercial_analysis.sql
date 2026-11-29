
-- =====================================================
-- RetailIQ
-- Batch 5C: Commercial Analysis
-- Purpose: Analyze payment values and payment structure.
-- =====================================================


-- 1. Total payment value across all payment records

SELECT
    SUM(payment_value::numeric) AS total_payment_value
FROM raw.olist_order_payments_dataset;


-- 2. Average payment value per payment record

SELECT
    AVG(payment_value::numeric) AS average_payment_record_value
FROM raw.olist_order_payments_dataset;


-- 3. Payment value by payment type

SELECT
    payment_type,
    COUNT(*) AS payment_records,
    SUM(payment_value::numeric) AS total_payment_value,
    AVG(payment_value::numeric) AS average_payment_value
FROM raw.olist_order_payments_dataset
GROUP BY payment_type
ORDER BY total_payment_value DESC;


-- 4. Payment installment distribution

SELECT
    payment_installments,
    COUNT(*) AS payment_records
FROM raw.olist_order_payments_dataset
GROUP BY payment_installments
ORDER BY payment_installments;


-- 5. Payments by year

SELECT
    EXTRACT(
        YEAR FROM o.order_purchase_timestamp::timestamp
    ) AS purchase_year,
    SUM(p.payment_value::numeric) AS payment_value,
    COUNT(DISTINCT o.order_id) AS orders
FROM raw.olist_orders_dataset o
JOIN raw.olist_order_payments_dataset p
    ON o.order_id = p.order_id
GROUP BY purchase_year
ORDER BY purchase_year;


-- 6. Payments by month

SELECT
    DATE_TRUNC(
        'month',
        o.order_purchase_timestamp::timestamp
    ) AS purchase_month,
    SUM(p.payment_value::numeric) AS payment_value,
    COUNT(DISTINCT o.order_id) AS orders
FROM raw.olist_orders_dataset o
JOIN raw.olist_order_payments_dataset p
    ON o.order_id = p.order_id
GROUP BY purchase_month
ORDER BY purchase_month;
