# Batch 15 — Operational Investigation Priorities and Recommendations

## 1. Purpose

Batch 15 translates the findings from the cancellation, delivery,
statistical and cross-process investigations into prioritized
operational investigation areas and management recommendations.

The purpose is to establish:

1. Which observed patterns deserve further investigation.
2. What management can responsibly do with current evidence.
3. What operational data is required before stronger interventions
   can be recommended.
4. Which investigations should receive priority based on observed
   evidence, scale and operational relevance.

This document does not establish operational causes.

The dataset represents Brazilian Olist e-commerce operations.
Recommendations are analytical and operational investigation
frameworks, not verified recommendations for Kenyan businesses.

---

## 2. Decision framework

Investigation priorities are evaluated using four dimensions:

| Dimension | Meaning |
|---|---|
| Evidence strength | Whether the observation is descriptive, statistically tested, or supported by a process-level analysis |
| Scale | Number of affected orders or size of the relevant population |
| Operational relevance | Whether the finding relates to a process management could investigate or improve |
| Evidence gap | Whether the available dataset is sufficient to support an operational intervention |

The priorities below are investigation priorities, not a validated
numerical ranking of interventions.

The dataset does not provide sufficient evidence to estimate the
financial return of specific operational interventions.

---

## 3. Cancellation investigation priorities

### 3.1 Voucher-only cancellation association

**Priority: High investigation priority**

#### Observed evidence

| Metric | Result |
|---|---:|
| Voucher-only orders | 1,621 |
| Voucher-only cancellations | 76 |
| Voucher-only cancellation rate | 4.69% |
| Other defined payment-group orders | 97,816 |
| Other defined payment-group cancellations | 546 |
| Other defined payment-group cancellation rate | 0.56% |
| Observed rate difference | Approximately 4.13 percentage points |
| Odds ratio | Approximately 8.76 |
| Holm-adjusted p-value, primary comparison | 4.202484e-96 |

The association remained similar when the three anomalous
`not_defined` payment records were excluded from the sensitivity
comparison.

The statistical result establishes a strong observed association
within the dataset. It does not establish that voucher payments
cause cancellations.

#### Management investigation

Management should determine whether voucher-only cancellations
represent a distinct operational process.

Questions for further investigation:

- What were the cancellation reasons for voucher-only orders?
- At what point in the order lifecycle did cancellations occur?
- Were voucher-related orders subject to different payment,
  validation or fulfillment processes?
- Were payment authorization, redemption, capture or refund events
  recorded?
- Did voucher-only orders differ in order value, product mix,
  purchase period or customer characteristics?
- Are voucher-only cancellations concentrated in specific
  operational periods?

#### Required additional data

- Payment lifecycle events.
- Voucher redemption and validation events.
- Cancellation timestamps and reasons.
- Cancellation initiator.
- Refund or reversal events.
- Order lifecycle timestamps.

#### Responsible recommendation

Investigate the voucher-only cancellation process before
recommending changes to payment policies.

The observed association justifies investigation, not the
discontinuation or restriction of vouchers.

---

### 3.2 Cancellation periods with elevated observed rates

**Priority: High investigation priority**

#### Observed evidence

| Purchase month | Orders | Cancellations | Rate |
|---|---:|---:|---:|
| February 2018 | 6,728 | 73 | 1.09% |
| August 2018 | 6,512 | 84 | 1.29% |
| July 2018 | 6,292 | 41 | 0.65% |
| March 2017 | 2,682 | 33 | 1.23% |

February and August 2018 had elevated cancellation rates
relative to several other substantial-volume periods.

The observations do not establish what changed during these months.

#### Management investigation

Investigate the order lifecycle and operational conditions
during February and August 2018.

Questions:

- Were cancellation reasons different during these months?
- Were particular sellers or product groups involved?
- Did payment events or approval processes change?
- Were inventory constraints recorded?
- Did order lifecycle timing differ?
- Were there changes to customer-facing processes or policies?

#### Required additional data

- Event-level cancellation records.
- Seller acceptance and dispatch events.
- Inventory availability records.
- Payment lifecycle records.
- Operational policy and process change records.
- Relevant historical system or process incidents.

#### Responsible recommendation

Conduct a historical operational review of February and
August 2018 using available internal records.

Do not attribute these monthly patterns to inventory,
payments, sellers or customers without supporting evidence.

---

### 3.3 Higher-value cancellation bands

**Priority: Medium investigation priority**

#### Observed evidence

| Order-value band | Orders | Cancellations | Rate |
|---|---:|---:|---:|
| Below 50 | 16,807 | 85 | 0.51% |
| 50–<100 | 30,095 | 124 | 0.41% |
| 100–<200 | 31,670 | 124 | 0.39% |
| 200–<500 | 15,861 | 87 | 0.55% |
| 500–<1,000 | 3,085 | 24 | 0.78% |
| 1,000+ | 1,148 | 17 | 1.48% |

Higher-value order bands exhibit elevated observed cancellation
rates, particularly the 1,000+ band.

The pattern is not perfectly monotonic.

The upper bands contain smaller populations and cancellation
counts.

#### Management investigation

- Examine cancellation reasons by order-value band.
- Review payment lifecycle and order approval events.
- Examine product and seller composition.
- Determine whether operational handling differs for higher-value
  orders.
- Compare cancellation timing across order-value bands.

#### Responsible recommendation

Use higher-value order cancellations as an investigation
segment.

Do not interpret recorded order value as profit loss, financial
loss or evidence of a specific cancellation mechanism.

---

### 3.4 Approval lifecycle anomalies

**Priority: Data-quality and lifecycle investigation**

#### Observed evidence

| Approval state | Orders | Canceled | Cancellation rate |
|---|---:|---:|---:|
| Approval missing | 160 | 141 | 88.13% |
| Approval recorded | 99,281 | 484 | 0.49% |

Missing approval timestamps are strongly associated with
cancellation status.

However, missing approval timestamps may indicate that the
order never reached the approval stage.

#### Management investigation

- Determine how approval timestamps are generated.
- Establish whether approval is expected for every order.
- Determine whether cancellation may precede approval.
- Investigate whether timestamp absence reflects a legitimate
  lifecycle state or a data-quality defect.
- Define the intended point at which operational monitoring
  should occur.

#### Responsible recommendation

Treat missing approval timestamps as a lifecycle diagnostic
and data-quality investigation.

Do not use approval timestamp absence as evidence of a
cancellation cause.

Do not use it as a predictive feature without establishing
feature availability at the intended prediction time.

---

### 3.5 Product-category cancellation differences

**Priority: Secondary investigation**

Selected category-level results include:

| Category | Orders | Cancellations | Rate |
|---|---:|---:|---:|
| Books general interest | 512 | 7 | 1.37% |
| Small appliances | 630 | 8 | 1.27% |
| Musical instruments | 628 | 8 | 1.27% |
| Uncategorized | 1,473 | 16 | 1.09% |
| Toys | 3,886 | 31 | 0.80% |
| Sports leisure | 7,720 | 47 | 0.61% |
| Health beauty | 8,836 | 36 | 0.41% |
| Bed bath table | 9,417 | 18 | 0.19% |

The higher rates are generally associated with relatively small
cancellation counts.

Orders may contain items from multiple categories. Category
populations overlap.

#### Management investigation

- Examine cancellation reasons within selected categories.
- Determine whether category mapping and product identification
  are reliable.
- Review inventory and seller fulfillment evidence where
  available.
- Compare category-specific patterns across substantial-volume
  cohorts.

#### Responsible recommendation

Use category-level differences to guide targeted investigation.

Avoid category-level operational changes based solely on
descriptive cancellation rates.

---

## 4. Delivery investigation priorities

### 4.1 Post-handoff delivery stage

**Priority: High investigation priority**

#### Observed evidence

The delivery stage decomposition used valid, complete and
chronologically consistent timestamps.

| Metric | Result |
|---|---:|
| Confirmed deliveries | 96,470 |
| Valid timestamp sequences | 96,281 |
| Late deliveries in valid sequences | 7,822 |
| On-time/early deliveries in valid sequences | 88,459 |

#### Overall stage-duration means

| Stage | Mean duration |
|---|---:|
| Pre-handoff | 3.23 days |
| Post-handoff | 9.33 days |
| Total delivery | 12.57 days |

Post-handoff duration represents approximately 74.2% of
the mean total delivery duration in the valid population.

#### Late versus on-time/early

| Stage | Late mean | On-time/early mean |
|---|---:|---:|
| Pre-handoff | 5.84 days | 3.00 days |
| Post-handoff | 25.68 days | 7.89 days |
| Total delivery | 31.52 days | 10.89 days |

The observed mean post-handoff duration difference between
late and on-time/early deliveries was 17.79 days.

The observed mean pre-handoff duration difference was
2.84 days.

The stage comparison indicates that post-handoff duration
accounts for a larger descriptive difference between late
and on-time/early deliveries than pre-handoff duration.

This does not identify the cause of the post-handoff delay.

#### Management investigation

Investigate the post-handoff delivery process.

Questions:

- Where were shipments delayed after carrier handoff?
- Were delivery attempts recorded?
- Were exception events recorded?
- Were shipments transferred between carriers?
- Were customer delivery failures recorded?
- Were tracking event timestamps complete and consistent?
- Were carrier identifiers available for comparison?
- Were delays associated with specific origin-destination
  combinations?

#### Required additional data

- Carrier identifiers.
- Shipment tracking events.
- Delivery attempt events.
- Exception reasons.
- Route and shipment transfer records.
- Carrier handoff and delivery timestamps.
- Customer delivery issue records.

#### Responsible recommendation

Prioritize post-handoff event-level data collection and
investigation.

The duration difference is a basis for investigation, not
evidence that carriers are responsible for late delivery.

---

### 4.2 Delivery deterioration periods

**Priority: High investigation priority**

#### Observed evidence

| Purchase month | Delivered orders | Late orders | Rate |
|---|---:|---:|---:|
| November 2017 | 7,288 | 1,043 | 14.31% |
| February 2018 | 6,555 | 1,048 | 15.99% |
| March 2018 | 7,003 | 1,496 | 21.36% |
| April 2018 | 6,798 | 361 | 5.31% |
| August 2018 | 6,351 | 660 | 10.39% |

March 2018 recorded the highest late-delivery rate among
the listed substantial-volume months.

April 2018 subsequently recorded a considerably lower rate.

These are purchase-month cohorts, and the analysis does not
establish the cause of the variation.

#### Management investigation

- Review operational conditions during November 2017 and
  February–March 2018.
- Examine shipment-level events and delivery exceptions.
- Investigate whether origin-destination combinations
  changed.
- Examine seller dispatch and carrier handoff timing.
- Determine whether delivery-estimation processes changed.
- Review operational incidents or policy changes where
  historical records exist.

#### Responsible recommendation

Conduct a historical delivery-process review of the
deterioration periods.

Avoid attributing the variation to carriers, sellers,
customer behavior or demand conditions without evidence.

---

### 4.3 Geographic delivery differences

**Priority: Targeted investigation**

#### Observed evidence

| Destination state | Confirmed deliveries | Late deliveries | Rate |
|---|---:|---:|---:|
| AL | 397 | 95 | 23.93% |
| MA | 717 | 141 | 19.67% |
| PI | 476 | 76 | 15.97% |
| CE | 1,279 | 196 | 15.32% |
| BA | 3,256 | 457 | 14.04% |
| RJ | 12,350 | 1,664 | 13.47% |
| SP | 40,494 | 2,387 | 5.89% |
| MG | 11,354 | 637 | 5.61% |
| PR | 4,923 | 246 | 5.00% |

Delivery performance varies by destination state.

RJ has a substantial late-delivery count.

Several smaller states exhibit elevated percentages, but
sample sizes differ considerably.

#### Management investigation

- Examine origin-destination combinations.
- Compare delivery duration rather than rates alone.
- Determine whether shipment and carrier records are
  available for the relevant geographic segments.
- Review delivery exceptions and attempt records.
- Establish whether regional comparisons remain meaningful
  after accounting for sample composition.

#### Responsible recommendation

Prioritize investigation of geographic segments based on
both observed rate and affected volume.

Do not treat state-level late-delivery rates as direct
measures of distance, regional infrastructure or carrier
quality.

---

### 4.4 Delivery-estimation accuracy

**Priority: Operational review**

#### Observed evidence

| Metric | Result |
|---|---:|
| Average estimation error | -11.18 days |
| Median estimation error | -11.95 days |
| 10th percentile | -21.29 days |
| 90th percentile | -1.14 days |

The observed negative estimation error indicates that
deliveries generally occurred earlier than the estimated
delivery timestamp.

#### Management investigation

- Determine how delivery estimates are generated.
- Examine estimate accuracy across geographic segments.
- Examine estimates across purchase periods.
- Determine whether conservative estimates are consistent
  across relevant groups.
- Review customer-facing promise accuracy using a clearly
  defined calendar-day or timestamp metric.

#### Responsible recommendation

Review delivery-estimation accuracy and the reliability
of customer-facing delivery promises.

Do not assume that reducing estimated delivery times
without validating operational capacity would improve
service reliability.

---

### 4.5 Extreme delivery-duration observations

**Priority: Data-quality and operational investigation**

The maximum observed delivery duration was 209.63 days.

The extreme observation warrants separate examination.

#### Management investigation

- Verify the relevant purchase, handoff and delivery
  timestamps.
- Review tracking events if available.
- Determine whether the order experienced operational
  exceptions or unusual fulfillment circumstances.
- Establish whether the duration reflects actual delivery
  or a timestamp-quality issue.

#### Responsible recommendation

Investigate extreme observations individually where
operational evidence exists.

Do not automatically remove extreme observations
or assume they represent data errors.

---

## 5. Cross-process management conclusion

Batch 14 found no meaningful consistent aggregate relationship
between cancellation rates and late-delivery rates.

Cancellation and late delivery should therefore remain
separate operational investigations.

The available evidence does not support assuming that
improving one outcome will automatically improve the other.

Management should monitor the two outcomes independently
while investigating any operational overlap using
event-level data.

---

## 6. Evidence-based recommendations

### Recommendation 1 — Investigate voucher-only cancellations

The voucher-only cancellation association is supported
by a statistical comparison.

The investigation should focus on payment lifecycle,
cancellation reasons, order characteristics and timing.

No payment-policy intervention is justified solely
by the observed association.

### Recommendation 2 — Prioritize post-handoff evidence collection

The stage decomposition identifies post-handoff duration
as a substantial component of delivery time and the
larger descriptive gap between late and on-time/early
delivery groups.

Management should prioritize shipment tracking,
exception and delivery-attempt records before
assigning operational responsibility.

### Recommendation 3 — Review cancellation deterioration periods

February and August 2018 warrant investigation using
historical lifecycle, payment, inventory and seller
records.

### Recommendation 4 — Review delivery deterioration periods

November 2017 and February–March 2018 warrant
historical delivery-process investigation using
shipment-level evidence.

### Recommendation 5 — Improve delivery-estimation review

Observed delivery estimates were generally conservative.

Management should evaluate the accuracy and consistency
of customer-facing estimates rather than shortening
estimates without operational validation.

### Recommendation 6 — Prioritize investigations by affected volume

Geographic and category segments should be prioritized
using both rate and affected-order volume.

Small samples should not dominate management decisions
solely because their percentages are high.

### Recommendation 7 — Strengthen operational data collection

The most important missing information remains
event-level operational data.

Priority data requirements include:

- Cancellation reason, initiator and timestamp.
- Payment authorization, capture, settlement and refund events.
- Inventory availability and stock history.
- Seller acceptance, readiness and dispatch events.
- Shipment tracking and carrier identifiers.
- Delivery attempts and exception reasons.

---

## 7. Management action framework

| Investigation | Evidence | Next action | Required evidence |
|---|---|---|---|
| Voucher-only cancellations | Statistically tested association | Review payment and cancellation lifecycle | Payment events, reasons, timestamps |
| Post-handoff delays | Stage-duration evidence | Investigate shipment progression and exceptions | Tracking events, carrier, attempts |
| Cancellation deterioration periods | Elevated monthly rates | Historical operational review | Lifecycle, inventory, seller, payment records |
| Delivery deterioration periods | Elevated monthly late rates | Historical delivery-process review | Tracking, exceptions, handoff records |
| Geographic delivery patterns | Descriptive state variation | Prioritize high-volume and high-rate segments | Shipment-level and route-related evidence |
| Higher-value cancellations | Elevated descriptive rates in upper bands | Review lifecycle and reasons | Cancellation and payment events |
| Delivery estimation | Conservative estimates | Review estimate accuracy | Estimate history and delivery timestamps |
| Extreme delivery duration | Extreme observed value | Validate individual event history | Original timestamp and tracking records |

This framework identifies investigation actions. It does
not estimate intervention effectiveness or financial return.

---

## 8. What management can decide now

With the existing dataset, management can responsibly:

1. Monitor cancellation and late-delivery rates separately.
2. Prioritize the voucher-only cancellation investigation.
3. Prioritize post-handoff delivery evidence collection.
4. Review historical periods with elevated cancellation
   and delivery rates.
5. Prioritize geographic segments using both rates and
   affected volumes.
6. Review delivery-estimation accuracy.
7. Improve operational data collection and reporting.
8. Request additional evidence before implementing
   process-specific interventions.

---

## 9. What management cannot conclude

The current dataset cannot establish:

- The actual reasons orders were canceled.
- That vouchers cause cancellations.
- That carriers cause late deliveries.
- That a particular seller caused a delay.
- That a destination state causes late delivery.
- That higher-value orders are inherently more likely
  to fail for a specific operational reason.
- That a recommended intervention will reduce
  cancellations or late deliveries.
- Verified profit lost or recovered.
- Actual Kenyan cancellation or delivery patterns.
- The financial return of proposed interventions.

---

## 10. Conclusion

Batch 15 translates the existing RetailIQ evidence into
a structured investigation framework.

The strongest investigation priorities are:

1. Voucher-only cancellations.
2. Post-handoff delivery performance.
3. Historical cancellation deterioration periods.
4. Historical delivery deterioration periods.
5. Delivery-estimation accuracy.
6. Geographic segments prioritized using rates and volume.

These priorities are supported by existing descriptive,
statistical and process-level evidence, but they do not
establish causal mechanisms.

The next phase should quantify business exposure and
affected order values carefully, distinguishing
observable values from financial assumptions and
verified accounting outcomes.
