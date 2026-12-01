# RetailIQ — Cancellation Analysis Findings

## 1. Scope and methodology

This investigation examines order cancellations in the Brazilian Olist e-commerce dataset.

- Primary analytical table: `retailiq_dbt_marts.mart_order_performance`
- Primary grain: one row per order
- Cancellation outcome: `order_status = 'canceled'`
- Supporting tables:
  - `retailiq_dbt_staging.stg_olist_customers`
  - `retailiq_dbt_staging.stg_olist_order_payments`
  - `retailiq_dbt_intermediate.int_order_items`

The analysis is descriptive. It identifies patterns and associations, not causal effects.

## 2. Overall order-status baseline

The mart contains 99,441 orders.

| Order status | Orders | Percentage |
|---|---:|---:|
| Delivered | 96,478 | 97.02% |
| Shipped | 1,107 | 1.11% |
| Canceled | 625 | 0.63% |
| Unavailable | 609 | 0.61% |
| Invoiced | 314 | 0.32% |
| Processing | 301 | 0.30% |
| Created | 5 | 0.01% |
| Approved | 2 | 0.00% |

The cancellation population is 625 orders, approximately 0.63% of all orders.

## 3. Monthly cancellation patterns

Notable months with meaningful order volumes:

| Purchase month | Orders | Canceled | Rate |
|---|---:|---:|---:|
| March 2017 | 2,682 | 33 | 1.23% |
| February 2018 | 6,728 | 73 | 1.09% |
| August 2018 | 6,512 | 84 | 1.29% |
| July 2018 | 6,292 | 41 | 0.65% |

February and August 2018 warrant further operational investigation because of their elevated rates and substantial order volumes.

September 2018 (16 orders, 15 cancellations) and October 2018 (4 orders, 4 cancellations) are incomplete edge periods and should not be interpreted as representative monthly performance. September 2016 also has only four orders.

## 4. Customer geography

The state analysis included states with at least 200 orders.

| State | Orders | Canceled | Rate |
|---|---:|---:|---:|
| RO | 253 | 3 | 1.19% |
| PI | 495 | 4 | 0.81% |
| SP | 41,746 | 327 | 0.78% |
| RJ | 12,852 | 86 | 0.67% |
| GO | 2,020 | 13 | 0.64% |
| MG | 11,635 | 64 | 0.55% |

São Paulo has the largest absolute cancellation count (327), while Rondônia has the highest rate among states meeting the volume threshold, based on only three cancellations.

Geographic differences may reflect customer, product, seller, or operational composition. They do not establish regional causes.

## 5. Order characteristics

| Characteristic | Canceled orders | Non-canceled orders |
|---|---:|---:|
| Orders | 625 | 98,816 |
| Average items | 1.18 | 1.14 |
| Average sellers | 1.00 | 1.01 |
| Average item price | 206.58 | 137.43 |
| Average freight value | 23.10 | 22.82 |
| Average order value | 229.69 | 160.25 |
| Average payment records | 1.06 | 1.04 |

Canceled orders have higher average item price and order value in this comparison. Freight value, seller count, and payment-record count are relatively similar.

The non-canceled group includes all other statuses, not only successfully delivered orders. This is a broad descriptive comparison, not a matched comparison of canceled and fulfilled orders.

### Order-value bands

| Order value | Orders | Canceled | Rate |
|---|---:|---:|---:|
| Below 50 | 16,807 | 85 | 0.51% |
| 50–<100 | 30,095 | 124 | 0.41% |
| 100–<200 | 31,670 | 124 | 0.39% |
| 200–<500 | 15,861 | 87 | 0.55% |
| 500–<1,000 | 3,085 | 24 | 0.78% |
| 1,000+ | 1,148 | 17 | 1.48% |

Higher-value bands show elevated cancellation rates, particularly the 1,000+ band. The pattern is not perfectly monotonic, and the upper bands contain fewer orders.

## 6. Payment-method combinations

| Payment combination | Orders | Canceled | Rate |
|---|---:|---:|---:|
| Voucher only | 1,621 | 76 | 4.69% |
| Credit card + voucher | 2,245 | 18 | 0.80% |
| Credit card only | 74,259 | 426 | 0.57% |
| Boleto only | 19,784 | 95 | 0.48% |
| Debit card only | 1,527 | 7 | 0.46% |
| Not defined | 3 | 3 | 100.00% |
| No payment record | 1 | 0 | 0.00% |
| Credit card + debit card | 1 | 0 | 0.00% |

Voucher-only orders have a notably higher cancellation rate (4.69%). This is a follow-up investigation candidate, not evidence that voucher payments cause cancellations.

The `not_defined` and very small combinations have insufficient volume for meaningful comparison.

Payment records do not establish whether funds were authorized, captured, settled, refunded, or lost.

## 7. Purchase-time patterns

### Purchase hour

The cancellation rates are broadly stable across the high-volume hours. The highest observed hourly rate is 1.39% at 06:00, based on only seven cancellations among 502 orders.

There is no convincing broad hourly pattern.

### Day of week

| Day | Orders | Canceled | Rate |
|---|---:|---:|---:|
| Monday | 16,196 | 115 | 0.71% |
| Tuesday | 15,963 | 112 | 0.70% |
| Wednesday | 15,552 | 96 | 0.62% |
| Thursday | 14,761 | 100 | 0.68% |
| Friday | 14,122 | 72 | 0.51% |
| Saturday | 10,887 | 62 | 0.57% |
| Sunday | 11,960 | 68 | 0.57% |

Monday and Tuesday have slightly higher rates, while Friday has the lowest rate. The difference is modest and does not establish a weekday-specific operational cause.

## 8. Approval lifecycle

### Approval timing

| Order group | Orders | With approval timestamp | Missing timestamp | Average hours | Median hours |
|---|---:|---:|---:|---:|---:|
| Canceled | 625 | 484 | 141 | 14.67 | 0.33 |
| Non-canceled | 98,816 | 98,797 | 19 | 10.40 | 0.34 |

The mean approval time is higher among canceled orders, while the medians are almost identical. The difference between mean and median indicates skew in the approval-time distribution.

### Approval timestamp presence

| Approval state | Orders | Canceled | Cancellation rate |
|---|---:|---:|---:|
| Approval missing | 160 | 141 | 88.13% |
| Approval recorded | 99,281 | 484 | 0.49% |

Missing approval timestamps are strongly associated with cancellation status in this dataset.

This is a lifecycle diagnostic, not evidence that missing approval causes cancellation. An order may be canceled before it reaches approval. Approval information must be evaluated against the intended prediction timestamp before being used in a predictive model, to avoid target leakage.

## 9. Order size

| Order size | Orders | Canceled | Rate |
|---|---:|---:|---:|
| 1 item | 88,863 | 420 | 0.47% |
| 2 items | 7,516 | 26 | 0.35% |
| 3–5 items | 2,031 | 12 | 0.59% |
| 6–10 items | 239 | 3 | 1.26% |
| 11+ items | 17 | 0 | 0.00% |

The 6–10 item group has a higher observed rate, but only three cancellations. The results do not demonstrate a consistent relationship between order size and cancellation.

## 10. Product categories

Category rates are calculated using distinct order-category combinations. An order can appear in more than one category if it contains products from multiple categories.

Selected categories with at least 500 orders:

| Category | Orders | Canceled | Rate |
|---|---:|---:|---:|
| Books general interest | 512 | 7 | 1.37% |
| Small appliances | 630 | 8 | 1.27% |
| Musical instruments | 628 | 8 | 1.27% |
| Uncategorized | 1,473 | 16 | 1.09% |
| Toys | 3,886 | 31 | 0.80% |
| Sports leisure | 7,720 | 47 | 0.61% |
| Health beauty | 8,836 | 36 | 0.41% |
| Bed bath table | 9,417 | 18 | 0.19% |

The highest rates are based on relatively small cancellation counts. They should be treated as investigation candidates rather than definitive category rankings.

### Category coverage

| Metric | Result |
|---|---:|
| Total order items | 112,650 |
| Distinct orders | 98,666 |
| Categorized items | 111,023 |
| Uncategorized items | 1,627 |
| Orders containing uncategorized items | 1,473 |

Approximately 1.44% of order items lack a usable English category. The uncategorized group should remain visible in reporting rather than being silently excluded.

Category totals overlap and must not be summed to estimate unique orders.

## 11. Overall interpretation

The investigation identifies several patterns worth further examination:

1. Elevated cancellation rates in February and August 2018.
2. A high absolute cancellation count in São Paulo, reflecting its large order volume.
3. Higher observed cancellation rates in the upper order-value bands.
4. A substantially elevated cancellation rate among voucher-only orders.
5. A strong relationship between missing approval timestamps and cancellation status.
6. Category-level differences, with small sample sizes among several high-rate categories.
7. Modest weekday variation and no convincing broad hourly pattern.

These findings are exploratory. No statistical significance tests, multivariable adjustment, or causal identification have been performed here.

## 12. Limitations

- The analysis uses historical Brazilian Olist data, not Kenyan e-commerce data.
- Order status is used as the cancellation outcome; it does not explain the underlying cancellation reason.
- Non-canceled orders include several lifecycle statuses.
- Category-level order populations overlap.
- Some high rates are based on small cancellation counts.
- Incomplete dataset-edge months are not suitable for ordinary monthly comparisons.
- Approval timestamps may reflect events occurring after an order's cancellation decision.
- Payment records do not establish settlement or refund outcomes.
- No causal conclusions or validated predictive performance claims are made.

## 13. Recommended follow-up

- Investigate the February and August 2018 cancellation periods.
- Examine voucher-only cancellations by order value, timing, and approval lifecycle.
- Determine why some orders lack approval timestamps.
- Review uncategorized products and improve category mapping.
- If pursuing predictive modeling, define a precise prediction point and exclude features unavailable at that point.
- Validate any proposed operational patterns against suitable Kenyan business data before applying them locally.
