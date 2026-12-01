# RetailIQ — CEO Brief

## E-commerce Cancellation & Delivery Performance

### Executive Overview

RetailIQ investigated order cancellations and delivery performance using 99,441 orders from the Brazilian E-Commerce Public Dataset by Olist (2016–2018).

The analysis identified cancellation patterns, delivery bottlenecks, lifecycle anomalies and operational areas requiring further investigation. The evidence supports targeted investigation and process measurement, rather than causal claims or unverified savings estimates.

### Performance Snapshot

| Metric | Result |
|---|---:|
| Total orders | 99,441 |
| Canceled orders | 625 |
| Cancellation rate | 0.63% |
| Confirmed deliveries | 96,470 |
| Late deliveries | 7,826 |
| Late-delivery rate | 8.11% |
| Average delivery duration | 12.56 days |
| Average pre-handoff duration | 3.23 days |
| Average post-handoff duration | 9.33 days |

### Key Findings

**1. Delivery performance**

Delivery time is distributed across pre-handoff and post-handoff stages. The recorded average pre-handoff duration was 3.23 days, while the post-handoff stage averaged 9.33 days.

The post-handoff stage warrants further investigation into transportation, tracking, delivery execution and exception handling.

**2. Cancellation patterns**

Voucher-only orders exhibited a higher observed cancellation rate than other payment-grouped orders. This association warrants investigation into order lifecycle, payment behaviour and operational processes.

It does not establish that vouchers cause cancellations.

**3. Lifecycle data anomaly**

Orders missing approval timestamps exhibited substantially higher cancellation proportions than orders with recorded approval timestamps.

This is a data-quality and operational investigation priority. Missing timestamps alone do not establish the underlying cause.

**4. Multiple-seller orders**

Multiple-seller orders exhibited a lower observed late-delivery rate in this dataset than single-seller orders. This finding should be interpreted cautiously and investigated before making operational decisions.

### Recommended Management Priorities

1. Investigate missing approval timestamps and reconstruct the affected order lifecycle.
2. Investigate post-handoff delays using tracking events, carrier records and delivery exceptions.
3. Investigate voucher-related cancellation patterns using cancellation reasons, payment events and order lifecycle evidence.
4. Establish operational performance baselines and track improvements against consistent definitions.
5. Prioritize interventions supported by operational evidence, then measure outcomes.

### Evidence Required

- Timestamped order lifecycle events.
- Cancellation reasons and cancellation initiators.
- Payment authorization and payment status events.
- Inventory availability and fulfillment records.
- Seller dispatch timestamps.
- Carrier tracking and delivery exception events.
- Comparable intervention and outcome measurements.

### Management Interpretation

The analysis identifies where operational investigation should be prioritized. It does not establish causal mechanisms, verified financial losses or guaranteed improvements.

The recorded value associated with orders is not equivalent to realized financial loss.

### Project Validation

- 17 dbt models rebuilt successfully.
- 48 dbt tests passed.
- 10 Python tests passed.
- Source-to-mart population reconciliations completed.
- Zero dbt build errors or warnings in the validated build.

### Scope

This investigation uses historical Brazilian e-commerce data from 2016–2018. It is not Kenyan market research.

---

RetailIQ | Evidence-based operational analytics
