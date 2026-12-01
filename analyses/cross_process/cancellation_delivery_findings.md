# Batch 14 — Cancellation and Delivery Cross-Process Investigation

## 1. Purpose

Batch 14 investigates whether order cancellation patterns and late-delivery
patterns exhibit a measurable aggregate relationship within the Brazilian
Olist public e-commerce dataset.

The analysis seeks to determine whether these two operational outcomes
exhibit consistent geographic or temporal alignment, while respecting
their different populations and denominators.

The investigation does not seek to establish causal relationships.

### Analytical questions

1. Do geographic areas with higher cancellation rates also exhibit
   higher late-delivery rates?
2. Do monthly cancellation and late-delivery rates move together?
3. Do temporal trends affect the interpretation of the monthly
   cross-process relationship?
4. Does a relationship remain after controlling for the linear
   chronological component of monthly ranks?
5. What can management responsibly infer from the available evidence?

---

## 2. Data sources and population definitions

The investigation uses:

- `retailiq_dbt_marts.mart_order_performance`
- `retailiq_dbt_marts.mart_delivery_performance`
- `retailiq_dbt_staging.stg_olist_customers`

The datasets were joined using `order_id` for order-performance and
delivery-performance data, and `customer_id` for customer-state
information.

### Population definitions

**Cancellation population**

All orders included in `mart_order_performance`.

Cancellation rate:

Canceled orders / Total orders.

**Delivery population**

Only orders with `is_delivered = TRUE` in
`mart_delivery_performance`.

Late-delivery rate:

Confirmed late deliveries / Confirmed deliveries.

Canceled orders are not included in the confirmed-delivery population.

These two metrics therefore have different denominators and should
not be treated as interchangeable operational rates.

---

## 3. Population and join validation

The joined dataset was validated before analysis.

| Validation | Result |
|---|---:|
| Joined rows | 99,441 |
| Distinct order IDs | 99,441 |
| Canceled orders | 625 |
| Confirmed deliveries | 96,470 |
| Late deliveries | 7,826 |
| Canceled and confirmed delivered | 0 |
| Canceled and late | 0 |
| Missing delivery matches | 0 |

The join produced one row per order with no missing delivery matches.

### Order outcome classification

| Order status / outcome | Orders |
|---|---:|
| Delivered, on-time or early | 88,644 |
| Delivered, late | 7,826 |
| Shipped | 1,107 |
| Canceled | 625 |
| Unavailable | 609 |
| Invoiced | 314 |
| Processing | 301 |
| Delivered status but not confirmed delivery | 8 |
| Created | 5 |
| Approved | 2 |

Eight orders marked `delivered` in order status were not classified as
confirmed deliveries by the delivery mart and were excluded from
confirmed-delivery analysis.

Other lifecycle states were not classified as cancellations or
confirmed late deliveries.

---

## 4. State-level cross-process comparison

The analysis grouped orders by customer destination state.

For a state to be included, it had to contain at least:

- 200 total orders
- 200 confirmed deliveries

This produced 23 eligible states.

Cancellation rate and late-delivery rate were calculated separately
within each state using their respective denominators.

### State-level correlation

| Metric | Result |
|---|---:|
| Eligible states | 23 |
| Spearman rank correlation | -0.1038 |

The state-level Spearman correlation of -0.1038 indicates a weak
negative aggregate rank association.

States with relatively higher cancellation rates did not consistently
rank higher in late-delivery rates.

This result does not demonstrate that cancellation and late delivery
are independent at the order level. State-level correlations are
aggregate observations and cannot establish individual-order
relationships or causal mechanisms.

### Geographic observations

The state-level delivery rates varied substantially.

Examples:

| State | Orders | Cancellation rate | Confirmed deliveries | Late rate |
|---|---:|---:|---:|---:|
| AL | 413 | 0.24% | 397 | 23.93% |
| MA | 747 | 0.54% | 717 | 19.67% |
| PI | 495 | 0.81% | 476 | 15.97% |
| RJ | 12,852 | 0.67% | 12,350 | 13.47% |
| SP | 41,746 | 0.78% | 40,494 | 5.89% |
| MG | 11,635 | 0.55% | 11,354 | 5.61% |
| PR | 5,045 | 0.44% | 4,923 | 5.00% |
| RO | 253 | 1.19% | 243 | 2.88% |

These are descriptive geographic differences.

They do not establish that destination geography causes
cancellations or late deliveries.

State-level results also remain subject to differences in sample size,
order composition, operational characteristics and other unobserved
factors.

---

## 5. Monthly cross-process comparison

Monthly cohorts were defined using the order purchase timestamp.

Cancellation rates were calculated using all orders purchased during
the month.

Late-delivery rates were calculated using confirmed deliveries
associated with orders purchased during the same month.

### Boundary cohorts

The dataset contains 25 purchase-month cohorts.

Two boundary cohorts had fewer than 200 total orders and fewer than
200 confirmed deliveries:

| Month | Total orders | Canceled | Cancellation rate | Confirmed deliveries | Late deliveries |
|---|---:|---:|---:|---:|---:|
| Sep 2016 | 4 | 2 | 50.00% | 1 | 1 |
| Dec 2016 | 1 | 0 | 0.00% | 1 | 0 |
| Sep 2018 | 16 | 15 | 93.75% | 0 | 0 |
| Oct 2018 | 4 | 4 | 100.00% | 0 | 0 |

September and October 2018 had no confirmed deliveries.

The extreme cancellation percentages in September and October 2018
reflect very small boundary cohorts and should not be interpreted as
representative operating performance.

The September 2016 cohort is particularly unsuitable for interpreting
delivery rates because its late-delivery rate is based on one confirmed
delivery.

The primary monthly sensitivity analysis therefore required at least
200 total orders and at least 200 confirmed deliveries.

This filter produced 21 eligible months.

The threshold is a sample-size safeguard. It does not guarantee that
each cohort is complete or free from temporal censoring.

### Monthly cross-process correlations

| Analysis | Observations | Correlation |
|---|---:|---:|
| Spearman, months with confirmed deliveries | 23 | +0.1413 |
| Spearman, filtered eligible months | 21 | -0.1286 |
| Pearson, filtered eligible months | 21 | -0.2338 |

The unfiltered monthly Spearman correlation of +0.1413 is weak.

After applying the minimum cohort-size threshold, the Spearman
correlation becomes -0.1286, which is also weak.

The filtered Pearson correlation is -0.2338.

These results do not indicate a meaningful consistent alignment
between monthly cancellation and late-delivery rates.

### Pearson sensitivity to boundary cohorts

An earlier unfiltered Pearson correlation was approximately +0.9520.

This result was strongly affected by extreme small-cohort observations,
particularly unusual boundary-month cancellation rates.

It was not considered a reliable representation of the relationship
between the two operational outcomes.

The filtered Pearson result of -0.2338 is retained as a sensitivity
analysis, while the filtered rank correlation is preferred for the
primary descriptive comparison.

---

## 6. Temporal rank analysis

Temporal rank correlations were calculated using the 21 eligible
monthly cohorts.

Chronological month order was represented by an increasing month index.

The analysis measured the rank correlation between this index and
the ranks of each monthly outcome.

| Outcome | Eligible months | Temporal Spearman |
|---|---:|---:|
| Cancellation rate | 21 | -0.3935 |
| Late-delivery rate | 21 | +0.5013 |

### Cancellation rate and time

The temporal rank correlation of -0.3935 indicates a moderate negative
rank association between chronological month order and cancellation
rates.

Cancellation rates generally tended to rank lower in later eligible
months.

### Late-delivery rate and time

The temporal rank correlation of +0.5013 indicates a moderate positive
rank association between chronological month order and
late-delivery rates.

Late-delivery rates generally tended to rank higher in later eligible
months.

These are rank-based temporal associations, not evidence of a
continuous trend, causal mechanism or forecast.

The analysis does not establish that the observed temporal patterns
would continue beyond the available dataset.

---

## 7. Partial Spearman correlation controlling for time

The monthly cross-process relationship was further investigated using
partial Spearman correlation.

The analysis used the 21 eligible monthly cohorts.

### Method

1. Monthly cancellation rates were ranked.
2. Monthly late-delivery rates were ranked.
3. Each outcome's ranks were separately regressed on the chronological
   month index.
4. Residuals from both regressions were calculated.
5. Pearson correlation was calculated between the two residual series.

Average ranks were used for tied observations.

This procedure estimates the partial rank correlation after removing
the linear component associated with chronological month order.

### Result

| Metric | Result |
|---|---:|
| Eligible months | 21 |
| Partial Spearman controlling for time | +0.0864 |

The partial Spearman correlation of +0.0864 indicates a very weak
positive association between the residual monthly cancellation and
late-delivery ranks after accounting for their linear temporal
components.

The result does not indicate a meaningful remaining aggregate
relationship.

This is not proof of independence.

The analysis is limited to 21 monthly observations, and the
method does not account for all possible seasonal, operational,
structural or other confounding factors.

It also does not model autocorrelation or establish statistical
significance.

---

## 8. Statistical results summary

| Analysis | Observations | Result |
|---|---:|---:|
| State-level Spearman | 23 states | -0.1038 |
| Monthly Spearman, confirmed-delivery months | 23 months | +0.1413 |
| Monthly Spearman, filtered cohorts | 21 months | -0.1286 |
| Monthly Pearson, filtered cohorts | 21 months | -0.2338 |
| Cancellation rank vs time | 21 months | -0.3935 |
| Late-delivery rank vs time | 21 months | +0.5013 |
| Partial Spearman controlling for time | 21 months | +0.0864 |

The ordinary state and monthly Spearman calculations used PostgreSQL
`RANK()`.

The partial Spearman calculation used average ranks to account for
ties.

No inferential significance tests were conducted for these aggregate
cross-process correlations.

---

## 9. Limitations

### Aggregate observations

State-level and monthly correlations are based on aggregate groups.

They cannot establish individual-order relationships.

### Different denominators

Cancellation rates use all orders.

Late-delivery rates use confirmed deliveries only.

These metrics describe different populations.

### Cohort completeness

The minimum cohort-size threshold does not guarantee cohort
completeness.

The analysis may be affected by order lifecycle timing, incomplete
observation periods and other cohort-related limitations.

### Temporal structure

Monthly observations are chronologically ordered and may exhibit
autocorrelation, seasonality or other time-dependent characteristics.

The partial correlation only accounts for a linear component of the
rank relationship with chronological month index.

### Unobserved operational variables

The available dataset does not provide sufficient event-level
operational evidence to establish cancellation causes or delivery
causes.

### Causality

All reported findings are observational.

No causal relationship between cancellations and late deliveries
has been established.

### Generalizability

The dataset represents Brazilian e-commerce operations.

The findings cannot be treated as evidence of actual cancellation or
delivery performance in Kenya.

---

## 10. Management implications

The evidence does not support treating cancellations and late
deliveries as a single operational problem.

### Cancellation investigation

Cancellation analysis should continue to focus on cancellation-specific
evidence and operational information that can help identify the
circumstances surrounding canceled orders.

Priority missing data include:

- Cancellation reason
- Cancellation timestamp
- Cancellation initiator
- Inventory availability at order time
- Payment authorization and refund events
- Seller readiness and fulfillment events

### Delivery investigation

Delivery analysis should continue to focus on the delivery process
and its stages.

Priority missing data include:

- Carrier identifiers
- Shipment tracking events
- Delivery attempt records
- Delivery exception reasons
- Seller dispatch and handoff timestamps
- Operational information explaining delivery delays

### Combined operational monitoring

Management may monitor cancellation and late-delivery rates together
as separate performance indicators.

The current evidence does not justify assuming that improvement in
one metric will automatically improve the other.

Any future combined monitoring should retain explicit population
definitions and separate denominators.

---

## 11. Conclusion

Batch 14 investigated the aggregate relationship between order
cancellations and late deliveries across geographic and temporal
dimensions.

The state-level Spearman correlation was -0.1038.

The filtered monthly Spearman correlation was -0.1286, while the
filtered monthly Pearson correlation was -0.2338.

The temporal rank correlations differed:

- Cancellation rate vs chronological month index: -0.3935
- Late-delivery rate vs chronological month index: +0.5013

After controlling for the linear chronological component of monthly
ranks, the partial Spearman correlation was +0.0864.

The evidence does not demonstrate a meaningful consistent aggregate
relationship between cancellations and late deliveries.

The two processes should therefore be investigated separately,
using their own populations, operational evidence and appropriate
performance indicators.

Batch 14 provides a reproducible descriptive comparison. It does
not establish causal mechanisms or identify the actual operational
reasons for cancellations and late deliveries.
