# RetailIQ — Batch 13 Evidence-Gap Review

## 1. Purpose

This review consolidates the evidence produced in Batches 0–12
and the delivery-stage decomposition completed during Batch 13.

RetailIQ focuses on two business problems:

1. Why are orders being cancelled?
2. Why are orders delivered late?

The purpose of this review is to distinguish established findings
from unanswered operational questions and identify the additional
data required to investigate those questions.

The source dataset is the historical Brazilian Olist e-commerce
dataset. Its findings must not be presented as evidence of current
Kenyan e-commerce or logistics performance.

## 2. Cancellation evidence inventory

The cancellation investigation covers 99,441 orders, including
625 canceled orders (approximately 0.63%).

Existing analyses have examined:

- Overall order-status distribution.
- Monthly cancellation patterns.
- Customer destination-state differences.
- Order value and order-value bands.
- Payment-method combinations.
- Purchase-hour and weekday patterns.
- Approval timestamp presence and approval timing.
- Order size and product categories.
- Statistical comparisons of selected cancellation associations.

### Established findings

- February and August 2018 had elevated cancellation rates among
  months with meaningful order volumes.
- São Paulo had the largest absolute cancellation count, reflecting
  its substantially larger order population.
- Higher order-value bands showed elevated observed cancellation
  rates, although the pattern was not perfectly monotonic.
- Voucher-only orders had a 4.69% cancellation rate, compared with
  0.56% among other payment-method orders.
- The voucher-only association remained materially unchanged when
  three `not_defined` payment records were excluded.
- Missing approval timestamps were strongly associated with final
  cancellation status.
- Several category-level differences were observed, but some were
  based on relatively small cancellation counts.

The voucher-only comparison was statistically significant after
the primary H1–H3 Holm correction. This is an observational
association, not evidence that voucher payments cause cancellation.

The approval timestamp finding is a lifecycle diagnostic. An order
may be canceled before approval, so timestamp absence cannot be
interpreted as an approval failure or a valid early-warning feature
without defining the prediction point.

### Cancellation questions not answerable from current data

The raw orders table contains these eight fields:

- order_id
- customer_id
- order_status
- order_purchase_timestamp
- order_approved_at
- order_delivered_carrier_date
- order_delivered_customer_date
- order_estimated_delivery_date

Neither the raw orders table nor `mart_order_performance` contains
a cancellation-specific timestamp, cancellation reason or
cancellation initiator.

Consequently, the available data cannot establish:

- The exact time at which an order was canceled.
- Whether the customer, seller or platform initiated cancellation.
- Whether stock unavailability caused a cancellation.
- Whether payment authorization was rejected.
- Whether a seller failed to accept or fulfil an order.
- The operational event that triggered an individual cancellation.

Payment records describe payment methods, values and installments.
They do not establish authorization, rejection, settlement,
refund or chargeback outcomes.

The available data also lacks verified inventory history and
seller operational event histories.

## 3. Delivery evidence inventory

The delivery baseline contains 96,470 confirmed deliveries,
of which 7,826 were classified as late.

The overall late-delivery rate is 8.11%.

Existing analyses have examined:

- Overall delivery performance and duration distributions.
- Estimated versus actual delivery timing.
- Monthly delivery performance.
- Customer destination geography.
- Freight value and delivery outcomes.
- Seller count and delivery outcomes.
- Seller-origin geography.
- Statistical comparisons of freight and seller-count groups.
- Delivery-stage duration decomposition.

### Established stage-decomposition findings

Of 96,470 confirmed deliveries, 96,281 had complete and
chronologically valid purchase, carrier-handoff and customer-
delivery timestamps.

The remaining 189 records were excluded from stage-duration
calculations because of timestamp inconsistencies or a missing
carrier timestamp.

Among the 96,281 valid sequences:

| Stage | Mean days | Median days | P90 days |
|---|---:|---:|---:|
| Pre-handoff | 3.23 | 2.20 | 6.40 |
| Post-handoff | 9.33 | 7.10 | 18.91 |
| Total delivery | 12.57 | 10.23 | 23.11 |

The post-handoff stage represents approximately 74.2% of mean
total delivery duration in this population.

The mean post-handoff duration difference between late and
on-time/early deliveries is 17.79 days. The corresponding
pre-handoff difference is 2.84 days.

These are descriptive comparisons. Stage durations and late
classification are derived from related delivery timestamps.
They do not independently establish the cause of late delivery.

### Delivery questions not answerable from current data

The available order timestamps do not identify:

- Which carrier handled a shipment.
- Where a shipment was delayed during transit.
- Whether delivery attempts failed.
- Why a delivery attempt failed.
- Whether sorting, routing, capacity or last-mile processes
  contributed to delay.
- Which seller, carrier or logistics participant was responsible.

Freight value is not a direct measure of distance or logistics
service quality. Seller-origin groups can overlap for orders
involving multiple sellers.

Shipment-level tracking events and carrier identifiers are
required before attributing delays to a particular participant
or operational process.

## 4. Cross-process evidence limitations

Cancellation and delivery analyses use different outcome
populations.

Cancelled orders are not completed deliveries. Delivery-duration
statistics must therefore use confirmed deliveries, while
cancellation rates must use the appropriate order population.

Any comparison between cancellation and delivery characteristics
must define its population and denominator explicitly.

The available final order statuses and timestamps do not provide
a complete event history of how an order moved through processing,
payment, fulfilment, cancellation or delivery.

This limits the ability to establish whether an operational
condition observed in one process preceded and contributed to
an outcome in another process.

## 5. Priority additional data requirements

| Priority | Data required | Questions it could help investigate |
|---|---|---|
| 1 | Order lifecycle events, cancellation timestamp, reason and initiator | When, why and by whom orders are canceled |
| 2 | Payment authorization, rejection, capture, settlement and refund events | Whether payment events are associated with cancellations |
| 3 | Inventory availability and stock history | Whether stock constraints are associated with cancellation |
| 4 | Seller acceptance, fulfilment readiness and dispatch events | Whether seller-side processing delays or failures are associated with outcomes |
| 5 | Shipment tracking events and carrier identifiers | Where delivery delays occur and which logistics processes warrant investigation |
| 6 | Delivery attempts and exception reasons | Whether failed attempts or last-mile exceptions are associated with late delivery |

These requirements describe useful operational evidence. They
are not assumptions that such data exists in the Olist dataset.

## 6. What RetailIQ can responsibly deliver with current data

Using the existing Olist data, RetailIQ can:

1. Describe cancellation and late-delivery rates.
2. Identify time periods and groups with elevated observed rates.
3. Quantify differences in order and delivery characteristics.
4. Test selected statistical associations and report effect sizes.
5. Decompose delivery duration using valid timestamps.
6. Identify data-quality exceptions and limitations.
7. Prioritize operational questions for further investigation.
8. Quantify affected order counts and associated recorded order
   values where values are available and assumptions are explicit.

RetailIQ cannot establish individual cancellation reasons,
prove causal drivers, assign carrier responsibility, calculate
verified profit lost or recovered, or claim that the historical
Brazilian findings represent Kenyan market conditions.

## 7. Scope control

All future RetailIQ work must support at least one of these
questions:

1. Does it help explain order cancellations?
2. Does it help explain late deliveries?
3. Does it help management decide what to investigate or improve?

Analyses that do not support one of these questions are outside
the revised project scope.

The existing Batches 0–12 remain valid. This review does not
invalidate completed analyses or authorize a return to unrelated
customer analytics, generalized machine learning, demand
forecasting or inventory optimization.

## 8. Conclusion

RetailIQ has established a descriptive and statistically tested
baseline for cancellation and delivery performance.

The existing evidence identifies meaningful associations and
operational patterns, including the voucher-only cancellation
association and the larger post-handoff component of delivery
duration.

However, the available data does not contain the event-level
operational information needed to establish underlying
cancellation reasons or assign responsibility for delivery delays.

The next analytical work should use the existing evidence to
investigate relationships between cancellation and delivery
outcomes carefully, with clearly defined populations and
limitations. Operational recommendations must distinguish
observed evidence from hypotheses that require additional data.
