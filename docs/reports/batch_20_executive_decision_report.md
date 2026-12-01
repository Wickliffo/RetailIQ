# RetailIQ — Batch 20 Executive Decision Report

**Order Cancellation and Delivery Performance**

**Reporting period:** 2016–2018
**Data source:** Olist Brazilian E-commerce Public Dataset
**Purpose:** Management decision support

---

## 1. Executive Summary

RetailIQ examined two operational issues: order cancellations and late deliveries.

The analysis establishes measurable historical performance patterns and identifies where management should direct further investigation.

### Headline findings

| Indicator | Observed result |
|---|---:|
| Total orders | 99,441 |
| Canceled orders | 625 |
| Cancellation rate | 0.63% |
| Confirmed deliveries | 96,470 |
| Late deliveries | 7,826 |
| Late-delivery rate | 8.11% |
| Average delivery time | 12.56 days |
| Average pre-handoff duration | 3.23 days |
| Average post-handoff duration | 9.33 days |

The two operational issues require separate management responses.

**Cancellation management priority:** Investigate voucher-only cancellations, elevated cancellation periods and approval-lifecycle anomalies.

**Delivery management priority:** Investigate the post-handoff stage, historical deterioration periods and shipment-level delivery exceptions.

The available data describes observed outcomes and associations. It does not establish operational root causes, individual responsibility or verified financial losses.

## 2. Management Decisions Required

Management should consider approving the following investigation priorities.

| Priority | Decision | Expected management output |
|---|---|---|
| 1 | Investigate voucher-only cancellations | Payment and cancellation lifecycle findings |
| 2 | Investigate post-handoff delivery performance | Shipment-stage and exception findings |
| 3 | Review historical deterioration periods | Documented operational explanations, where evidence exists |
| 4 | Investigate approval timestamp anomalies | Clarified order lifecycle and data-quality rules |
| 5 | Improve event-level operational data collection | More complete cancellation and delivery records |
| 6 | Establish separate performance monitoring | Consistent cancellation and delivery reporting |

These are investigation and monitoring decisions. They are not claims that a particular intervention will produce a specified improvement.

## 3. Cancellation Performance

### 3.1 Current exposure

The dataset contains 625 canceled orders among 99,441 total orders, representing a cancellation rate of 0.63%.

Of the canceled orders:
- 461 have recorded order values.
- 164 have missing recorded order values.
- Recorded associated order value totals 105,885.72 units.
- Mean recorded value is 229.69 units.
- Median recorded value is 109.91 units.

The recorded associated value is incomplete and must not be described as verified financial loss.

### 3.2 Voucher-only cancellation association

The statistical investigation found:

| Payment group | Orders | Cancellations | Cancellation rate |
|---|---:|---:|---:|
| Voucher-only | 1,621 | 76 | 4.69% |
| Other defined payment groups | 97,816 | 546 | 0.56% |

The observed difference is approximately 4.13 percentage points. The estimated odds ratio is approximately 8.76, with a statistically significant Holm-adjusted result.

The association remained similar in the sensitivity comparison excluding three anomalous `not_defined` payment records.

**Management decision:** Investigate whether voucher-only orders follow a different payment, validation or fulfillment lifecycle.

The evidence does not establish that vouchers cause cancellations. Management should not discontinue or restrict voucher payments based solely on this association.

### 3.3 Approval lifecycle anomaly

| Approval timestamp status | Orders | Cancellations | Cancellation rate |
|---|---:|---:|---:|
| Missing | 160 | 141 | 88.13% |
| Present | 99,281 | 484 | 0.49% |

This is a substantial observed difference.

However, missing approval timestamps may indicate that an order never reached the approval stage. The result therefore requires lifecycle interpretation.

**Management decision:** Establish when approval timestamps should exist, how cancellations can occur relative to approval, and whether missing timestamps represent legitimate lifecycle states or data-quality defects.

Do not interpret timestamp absence as proof of a cancellation cause.

### 3.4 Historical cancellation periods

Two substantial-volume purchase-month cohorts warrant further review:

| Purchase month | Orders | Cancellations | Rate |
|---|---:|---:|---:|
| February 2018 | 6,728 | 73 | 1.09% |
| August 2018 | 6,512 | 84 | 1.29% |

These observations justify historical investigation, not attribution to a particular seller, payment process, inventory condition or customer behavior.

**Management decision:** Review available payment, inventory, seller and cancellation lifecycle records for these periods.

## 4. Delivery Performance

### 4.1 Current exposure

The confirmed-delivery population contains 96,470 orders, of which 7,826 were late.

| Indicator | Result |
|---|---:|
| Confirmed deliveries | 96,470 |
| Late deliveries | 7,826 |
| Late-delivery rate | 8.11% |
| Recorded associated value of late orders | 1,351,624.96 units |
| Mean late-order value | 172.71 units |
| Median late-order value | 112.24 units |

All late orders in the analyzed population have recorded order values.

These values describe orders delivered late. They do not quantify financial loss caused by delivery delays.

### 4.2 Delivery-stage investigation

The stage decomposition used 96,281 valid, complete and chronologically consistent delivery sequences.

| Stage | Average duration |
|---|---:|
| Pre-handoff | 3.23 days |
| Post-handoff | 9.33 days |
| Total within valid stage population | 12.57 days |

The overall delivery-time KPI of 12.56 days uses the broader confirmed-delivery population. The 12.57-day stage total uses the smaller valid-sequence population. These figures have different denominators.

Within the valid-sequence population, the observed mean post-handoff duration was 25.68 days for late deliveries and 7.89 days for on-time or early deliveries.

The corresponding pre-handoff means were 5.84 and 3.00 days.

**Management decision:** Prioritize post-handoff shipment evidence collection and investigation.

Required evidence includes carrier identifiers, tracking events, delivery attempts, exception reasons, shipment transfers and handoff timestamps.

The stage difference does not prove that carriers are responsible for late deliveries.

### 4.3 Seller-structure comparison

| Seller structure | Confirmed deliveries | Late deliveries | Late-delivery rate |
|---|---:|---:|---:|
| Multiple sellers | 1,275 | 18 | 1.41% |
| Single seller | 95,195 | 7,808 | 8.20% |

The observed difference is substantial, but it does not establish why the groups differ.

**Management decision:** Investigate order composition, seller readiness, dispatch timing and shipment handling before drawing operational conclusions.

### 4.4 Historical delivery deterioration

| Purchase month | Delivered orders | Late deliveries | Rate |
|---|---:|---:|---:|
| November 2017 | 7,288 | 1,043 | 14.31% |
| February 2018 | 6,555 | 1,048 | 15.99% |
| March 2018 | 7,003 | 1,496 | 21.36% |
| April 2018 | 6,798 | 361 | 5.31% |
| August 2018 | 6,351 | 660 | 10.39% |

March 2018 had the highest late-delivery rate among these listed substantial-volume months.

**Management decision:** Review shipment-level records, handoff timing, delivery exceptions, destination patterns and historical operational incidents for November 2017 and February–March 2018.

These purchase-month comparisons do not identify the cause of the observed deterioration.

## 5. Cross-Process Interpretation

The cancellation and delivery analyses do not provide strong evidence that the two processes move together at the state or monthly population level.

The partial Spearman correlation controlling for time was approximately +0.0864 across 21 eligible months.

This is a weak association. It does not support treating cancellation and late delivery as one combined operational failure.

**Management decision:** Maintain separate cancellation and delivery performance indicators, investigation processes and operational evidence requirements.

Combined reporting may be useful for executive oversight, but the underlying populations and denominators must remain distinct.

## 6. Business Exposure and Financial Interpretation

The analysis quantified recorded order value associated with canceled and late orders.

It did not establish:
- Actual revenue lost.
- Profit lost.
- Refund amounts or recovered payments.
- Customer compensation costs.
- Financial benefits from reducing cancellations or late deliveries.
- Intervention costs or return on investment.

The previously calculated 10%, 20% and 30% reduction scenarios are hypothetical sensitivity calculations. They are not forecasts, achieved improvements or guaranteed financial benefits.

Management should not use associated order value as a substitute for verified financial impact.

## 7. Recommended Management Action Plan

| Action | Required work | Evidence needed |
|---|---|---|
| Voucher-only cancellation review | Examine the order and payment lifecycle | Voucher events, payment events, cancellation reasons |
| Approval lifecycle review | Clarify timestamp rules and lifecycle states | Approval events, cancellation timestamps, process definitions |
| Historical cancellation review | Investigate February and August 2018 | Seller, payment, inventory and cancellation records |
| Post-handoff delivery review | Examine shipment progression and exceptions | Tracking events, carrier IDs, delivery attempts |
| Historical delivery review | Investigate November 2017 and February–March 2018 | Handoff events, shipment records, exception history |
| Seller-structure review | Understand differences between order groups | Seller readiness, dispatch and shipment records |
| Operational data improvement | Establish consistent event capture | Lifecycle timestamps, identifiers and reason codes |
| Performance monitoring | Maintain separate cancellation and delivery measures | Consistent definitions and reporting periods |

### Suggested monitoring indicators

**Cancellation monitoring**
- Total orders and canceled orders.
- Cancellation rate.
- Cancellation reason distribution, once captured.
- Cancellation rate by payment group.
- Missing approval timestamp count and rate.
- Cancellation rates by purchase period.

**Delivery monitoring**
- Confirmed deliveries and late deliveries.
- Late-delivery rate.
- Average delivery duration.
- Pre-handoff and post-handoff durations.
- Delivery exception and failed-attempt rates, once captured.
- Late-delivery rates by seller structure and purchase period.

All indicators should retain explicit population definitions, date boundaries and denominators.

## 8. Additional Data Required

The following information would materially improve operational diagnosis.

### Cancellation data
- Cancellation reason.
- Cancellation initiator.
- Cancellation timestamp.
- Order lifecycle events.
- Payment authorization, capture, settlement and refund events.
- Voucher redemption and validation events.
- Inventory availability history.
- Seller acceptance and readiness events.

### Delivery data
- Carrier identifiers.
- Shipment tracking events.
- Seller dispatch and carrier handoff timestamps.
- Delivery attempts.
- Delivery exception reasons.
- Shipment transfers and route information.
- Customer delivery issue records.
- Delivery estimate history.

These records would allow management to investigate operational mechanisms rather than infer causes from final order outcomes.

## 9. Evidence Limitations and Responsible Use

The analysis is based on an observational Brazilian e-commerce dataset.

It does not establish:
- Why individual orders were canceled.
- That voucher payments cause cancellations.
- That carriers or sellers caused late deliveries.
- That geographic differences are caused by location.
- That high-value orders fail for a particular operational reason.
- That proposed interventions will achieve specific reductions.
- Actual Kenyan retail performance or market conditions.

The findings should be used to prioritize investigation and establish monitoring baselines.

They should not be presented as causal conclusions or verified financial outcomes.

## 10. Executive Conclusion

RetailIQ identifies two measurable operational concerns:

1. **Order cancellations:** 625 cancellations, representing 0.63% of all orders. Voucher-only cancellation rates and approval timestamp anomalies warrant further investigation.
2. **Late deliveries:** 7,826 late deliveries, representing 8.11% of confirmed deliveries. Post-handoff duration and historical deterioration periods warrant further investigation.

Management can act now by approving targeted investigations, improving operational event capture and monitoring cancellation and delivery performance separately.

The next stage should establish root causes using event-level operational evidence, implement appropriately supported process changes, and measure subsequent performance against the historical baselines.

**Final management position:** Use the current evidence to decide where to investigate. Require additional operational evidence before deciding why failures occurred, assigning responsibility or claiming financial benefits.
