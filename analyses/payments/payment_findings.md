# RetailIQ — Payment & Supporting Data Findings

## 1. Scope

This investigation examines Olist payment records, payment-method usage,
installment behavior, payment/order-value reconciliation, and the distribution
of recorded payment methods across order statuses.

The analysis is descriptive. It does not establish payment authorization,
successful settlement, refunds, fraud, or causal relationships.

---

## 2. Payment Data Profile

The payment dataset contains:

- 103,886 payment records
- 99,440 distinct orders represented in payment records
- 5 payment types
- No null payment types or payment values in the staging profile

One order in the broader order population has no payment record.

Multiple payment records can represent split payments or other payment
recording patterns. Payment-record counts must not be interpreted as
independent orders.

---

## 3. Payment Method Distribution

Across all payment records:

| Payment method | Records | Orders | Average record value | Total recorded value |
|---|---:|---:|---:|---:|
| Credit card | 76,795 | 76,505 | 163.32 | 12,542,084.19 |
| Boleto | 19,784 | 19,784 | 145.03 | 2,869,361.27 |
| Voucher | 5,775 | 3,866 | 65.70 | 379,436.87 |
| Debit card | 1,529 | 1,528 | 142.57 | 217,989.79 |
| Not defined | 3 | 3 | 0.00 | 0.00 |

Credit card is the dominant payment method by record volume and recorded
payment value. Voucher payments are spread across fewer distinct orders
than records, consistent with some orders containing multiple voucher
payment records.

These are dataset-level observations, not market-wide consumer preferences.

---

## 4. Payment Record Complexity

Orders can contain multiple payment records. The distribution includes
orders with a long tail of payment-record counts.

The presence of multiple records does not necessarily imply an error.
Payment records must be aggregated appropriately before order-level
comparisons.

Voucher records are particularly notable for having more records than
distinct orders, as are some other payment combinations.

---

## 5. Installment Data Quality

Installment values were profiled by payment type and at order level.

Inconsistent installment values were found within individual orders.
Some orders contain more than one distinct installment value across
payment records.

These inconsistencies were concentrated in the lower installment
categories during the profiling. They were not sufficient to establish
fraud, corruption, or a specific payment-processing failure.

For analyses requiring a single installment value per order, a
documented aggregation rule is necessary. The minimum installment
value was used provisionally in some exploratory grouping queries.
This is not established as the authoritative installment value for
inconsistent orders.

---

## 6. Order Value vs Payment Value Reconciliation

The reconciliation was performed on confirmed delivered orders,
using the mart's `is_delivered = TRUE` flag.

| Reconciliation result | Orders |
|---|---:|
| Confirmed delivered orders | 96,470 |
| Matched within 0.01 tolerance | 96,170 |
| Payment above order value | 260 |
| Payment below order value | 39 |
| Missing payment | 1 |

The counts reconcile to the confirmed delivered population.

The 299 orders with differences exceeding the tolerance represent
approximately 0.31% of confirmed delivered orders.

### Exception severity

| Absolute difference band | Orders | Total absolute difference |
|---|---:|---:|
| 0.01 to 1 | 53 | 5.97 |
| 1.01 to 5 | 77 | 223.31 |
| 5.01 to 20 | 127 | 1,291.56 |
| 20.01 to 50 | 34 | 991.10 |
| 50.01 to 100 | 5 | 304.65 |
| Above 100 | 3 | 413.71 |

The total absolute difference across these 299 exception orders was
3,230.30.

This is a data-reconciliation measure, not an established financial
loss, overpayment, underpayment, or recoverable exposure.

The payment-complexity comparison did not indicate a strong
relationship between multiple payment methods or inconsistent
installments and reconciliation exceptions. The observed differences
in payment-record complexity were small.

---

## 7. Payment Method Combinations — Confirmed Delivered Orders

Mutually exclusive combinations were calculated so each delivered
order appears in one combination category.

| Payment combination | Orders | Percentage |
|---|---:|---:|
| Credit card | 72,115 | 74.75% |
| Boleto | 19,191 | 19.89% |
| Credit card + voucher | 2,181 | 2.26% |
| Voucher | 1,498 | 1.55% |
| Debit card | 1,483 | 1.54% |
| Credit card + debit card | 1 | Less than 0.01% |

Credit card-only orders dominate the confirmed delivered population.

Mixed credit-card and voucher payments represent 2.26% of delivered
orders. Payment-method presence percentages calculated independently
can overlap, whereas the combination distribution above is mutually
exclusive.

---

## 8. Credit Card Installment Behavior

The exploratory credit-card installment distribution included
installment counts ranging from 1 through 24, with two records
reported at zero installments.

The distribution is concentrated in lower installment counts.
Higher installment counts occur less frequently, with a sparse tail.

Some orders have inconsistent installment values across their
payment records. The provisional grouping method used the minimum
installment count; these results should therefore be interpreted
with the installment-data-quality caveat.

---

## 9. Payment Value by Installment Band

The exploratory analysis produced the following results:

| Installment band | Orders | Average payment | Median payment | P90 payment |
|---|---:|---:|---:|---:|
| 1 installment | 24,639 | 95.92 | 68.13 | 175.28 |
| 2–3 installments | 22,102 | 134.06 | 110.33 | 234.46 |
| 4–6 installments | 15,686 | 180.41 | 127.06 | 338.00 |
| 7–10 installments | 11,393 | 331.34 | 205.04 | 700.89 |
| 11+ installments | 329 | 359.40 | 217.82 | 824.45 |

Average and median payment values generally increase across installment
bands. The 11+ installment group is small.

This is a descriptive association. It does not demonstrate that
installments cause higher spending. Higher-value purchases may be
more likely to use more installments.

---

## 10. Payment Method by Order Status

Payment records were also grouped by order status.

Credit-card records dominate the delivered population. Recorded
payment values also occur among canceled and unavailable orders.

These records do not establish that payment was successfully
collected, retained, or settled. The dataset does not, through this
analysis alone, establish refund or cancellation-payment mechanisms.

Order status is not a substitute for payment settlement status.

---

## 11. Conclusions

1. Credit card is the dominant recorded payment method among
   confirmed delivered orders.
2. Payment records can be more numerous than distinct orders,
   particularly for some payment methods.
3. Installment inconsistencies exist and should be handled explicitly
   before using installment count as an analytical feature.
4. Payment/order-value reconciliation identified 299 confirmed
   delivered orders with differences beyond the 0.01 tolerance,
   approximately 0.31% of the confirmed delivered population.
5. The total absolute reconciliation difference across these
   exception orders was 3,230.30. It is not established financial
   loss.
6. Payment values generally increase across installment bands in
   this dataset, but this is an association, not a causal finding.
7. Payment records for canceled or unavailable orders cannot be
   interpreted as confirmed collections from these analyses alone.

---

## 12. Limitations

- Payment records are not equivalent to settlement records.
- Refunds, chargebacks, and successful collection are not verified.
- Payment/order-value differences do not establish financial loss.
- Inconsistent installment values require an explicit aggregation rule.
- Higher installment counts have sparse observations.
- Payment-method distributions are specific to this dataset and
  population.
- Descriptive associations do not establish causality.
- The Olist dataset is Brazilian historical e-commerce data and
  cannot directly establish Kenyan payment behavior.
