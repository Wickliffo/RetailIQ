
-- RetailIQ intermediate model: payment summary
--
-- Purpose:
-- Aggregate payment records into one record per order.
--
-- Grain:
-- One row per order_id.
--
-- This model supports:
-- - Payment-value analysis
-- - Payment-method analysis
-- - Installment analysis
-- - Order-level financial reconciliation
--
-- Note:
-- Payment values are not assumed to equal merchandise
-- values because payment records and order-item records
-- represent different business processes.

SELECT

    -- Order identifier used for aggregation.
    order_id,

    -- Number of payment records attached to an order.
    COUNT(*) AS payment_records,

    -- Total recorded payment value per order.
    SUM(payment_value) AS total_payment_value,

    -- Number of different payment methods used.
    COUNT(DISTINCT payment_type)
        AS distinct_payment_types,

    -- Maximum installment count recorded for the order.
    MAX(payment_installments)
        AS max_payment_installments,

    -- Average installment count across payment records.
    AVG(payment_installments)
        AS avg_payment_installments

FROM {{ ref('stg_olist_order_payments') }}

-- Produces one row per order.
GROUP BY order_id

