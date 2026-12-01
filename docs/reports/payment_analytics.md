# RetailIQ — Payment Analytics Report

## Executive Summary

Payment analysis of the Olist e-commerce dataset examined payment-method
distribution, payment-record complexity, installment behavior, and
order/payment-value reconciliation.

Credit card dominates the confirmed delivered order population.
Payment/order-value reconciliation identified 299 confirmed delivered
orders with differences exceeding a 0.01 tolerance, approximately
0.31% of 96,470 confirmed delivered orders.

Installment inconsistencies were identified, requiring explicit
handling in any future installment-based analytics. Payment value
generally increases across installment bands, although this is
descriptive and does not establish causality.

---

## 1. Analytical Scope

The investigation covered:

- Payment-record profiling.
- Payment-method distribution.
- Payment records per order.
- Installment distributions and inconsistencies.
- Order-value versus payment-value reconciliation.
- Reconciliation exception severity.
- Payment-method combinations among confirmed delivered orders.
- Payment-value distribution across installment bands.
- Payment-method distributions by order status.

Confirmed delivered order analyses use the order mart's
`is_delivered = TRUE` definition.

## 2. Payment Method Distribution

The payment records contain 103,886 records across 99,440 distinct
orders.

| Method | Records | Orders | Total recorded value |
|---|---:|---:|---:|
| Credit card | 76,795 | 76,505 | 12,542,084.19 |
| Boleto | 19,784 | 19,784 | 2,869,361.27 |
| Voucher | 5,775 | 3,866 | 379,436.87 |
| Debit card | 1,529 | 1,528 | 217,989.79 |
| Not defined | 3 | 3 | 0.00 |

Credit card accounts for the largest share of recorded payment activity.
Payment records are not necessarily equivalent to distinct orders,
and recorded values are not automatically confirmed collections.

## 3. Payment Combinations in Confirmed Delivered Orders

| Combination | Orders | Share |
|---|---:|---:|
| Credit card | 72,115 | 74.75% |
| Boleto | 19,191 | 19.89% |
| Credit card + voucher | 2,181 | 2.26% |
| Voucher | 1,498 | 1.55% |
| Debit card | 1,483 | 1.54% |
| Credit card + debit card | 1 | Less than 0.01% |

Credit-card-only payments dominate. The combination analysis is
mutually exclusive, unlike method-presence percentages where an order
can appear under more than one method.

## 4. Installment Behavior

Installment values varied across credit-card orders. Most orders
were represented in the lower installment categories, with a
longer sparse tail of higher installment counts.

Some orders contain inconsistent installment values across payment
records. An exploratory minimum-value aggregation was used in some
queries, but it is not an authoritative rule for inconsistent orders.

### Payment value by installment band

| Band | Orders | Average | Median | P90 |
|---|---:|---:|---:|---:|
| 1 | 24,639 | 95.92 | 68.13 | 175.28 |
| 2–3 | 22,102 | 134.06 | 110.33 | 234.46 |
| 4–6 | 15,686 | 180.41 | 127.06 | 338.00 |
| 7–10 | 11,393 | 331.34 | 205.04 | 700.89 |
| 11+ | 329 | 359.40 | 217.82 | 824.45 |

Higher installment bands generally have higher payment values.
This association should not be interpreted as evidence that
installments cause higher spending. Purchase value and installment
choice may be related.

## 5. Order and Payment Reconciliation

The confirmed delivered population comprises 96,470 orders.

| Result | Orders |
|---|---:|
| Matched within 0.01 tolerance | 96,170 |
| Payment above order value | 260 |
| Payment below order value | 39 |
| Missing payment | 1 |
| Total | 96,470 |

The 299 exception orders represent approximately 0.31% of confirmed
delivered orders.

### Exception severity

| Absolute difference | Orders | Total absolute difference |
|---|---:|---:|
| 0.01 to 1 | 53 | 5.97 |
| 1.01 to 5 | 77 | 223.31 |
| 5.01 to 20 | 127 | 1,291.56 |
| 20.01 to 50 | 34 | 991.10 |
| 50.01 to 100 | 5 | 304.65 |
| Above 100 | 3 | 413.71 |

The aggregate absolute difference across exception orders was
3,230.30.

These are reconciliation exceptions and are not established
overpayments, underpayments, accounting losses, or recoverable
financial exposure.

The comparison of payment complexity across reconciliation
categories did not indicate a strong relationship between multiple
payment types or inconsistent installment values and exceptions.

## 6. Payment Method and Order Status

Payment records were present across several order statuses,
including delivered, canceled, unavailable, processing and shipped.

The presence of payment records among canceled or unavailable orders
does not establish successful settlement, retention, refunds, or
payment failure causes.

Payment status and order status should be modeled separately if
reliable settlement or refund data becomes available.

## 7. Key Findings

- Credit card is the dominant recorded payment method among
  confirmed delivered orders.
- Mixed credit-card and voucher payments account for 2.26% of
  delivered orders.
- Payment records can exceed distinct order counts.
- Installment inconsistencies exist and should be explicitly
  handled in future analytical features.
- 299 confirmed delivered orders exceeded the reconciliation
  tolerance, approximately 0.31% of the population.
- The absolute reconciliation difference across exceptions was
  3,230.30.
- Higher installment bands generally correspond to higher
  payment values, but this is descriptive rather than causal.

## 8. Business Implications

For analytical and operational systems:

1. Maintain payment-level and order-level grains separately.
2. Reconcile aggregated payment values against order values using
   documented tolerances.
3. Track reconciliation exceptions for investigation rather than
   automatically treating them as financial losses.
4. Explicitly handle inconsistent installment records before
   constructing installment-based features.
5. Obtain settlement, refund, and chargeback data before making
   financial collection conclusions.
6. Avoid treating payment-method distributions from Olist as
   representative of Kenya.

## 9. Limitations

- The dataset does not establish settlement or successful collection
  through this analysis.
- Refunds and chargebacks were not verified.
- Differences do not establish financial loss.
- Installment inconsistencies require a documented aggregation rule.
- Higher installment categories have limited observations.
- The data represents historical Brazilian e-commerce activity.
- Descriptive associations are not causal evidence.

## 10. Reproducibility

The consolidated SQL analysis is maintained at:

`analyses/payments/01_payment_analysis.sql`

Detailed analytical findings are maintained at:

`analyses/payments/payment_findings.md`

The SQL file was executed against the RetailIQ PostgreSQL database
with `ON_ERROR_STOP=1`. Validation completed with exit code 0 and
no SQL errors.
