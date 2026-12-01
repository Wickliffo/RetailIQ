# Batch 16: Business Impact Assessment

## 1. Purpose

This assessment translates the cancellation and delivery analyses into
business-facing exposure metrics, value distributions and hypothetical
improvement scenarios.

The assessment quantifies recorded order value associated with affected
orders. It does not estimate verified financial losses, profits, recoveries
or the financial effectiveness of interventions.

## 2. Cancellation Exposure

The cancellation population contains 625 orders out of 99,441 total orders,
representing a cancellation rate of 0.63%.

Of the 625 cancelled orders, 461 have recorded order values. Their combined
recorded associated order value is 105,885.72.

| Metric | Result |
|---|---:|
| Total orders | 99,441 |
| Cancelled orders | 625 |
| Cancellation rate | 0.63% |
| Cancelled orders with recorded value | 461 |
| Cancelled orders missing value | 164 |
| Recorded associated order value | 105,885.72 |
| Mean recorded cancellation value | 229.69 |
| Median recorded cancellation value | 109.91 |

The recorded associated value is incomplete because 164 cancelled orders
have no recorded order value. This analysis does not impute the missing
values.

## 3. Confirmed Delivery Exposure

The confirmed-delivery population contains 96,470 orders, of which 7,826
were classified as late.

| Metric | Result |
|---|---:|
| Confirmed deliveries | 96,470 |
| Late deliveries | 7,826 |
| Late-delivery rate | 8.11% |
| Late orders with recorded value | 7,826 |
| Late orders missing value | 0 |
| Recorded associated order value | 1,351,624.96 |
| Mean late order value | 172.71 |
| Median late order value | 112.24 |

All late deliveries in the analyzed population have recorded order values.

The recorded associated value represents orders delivered late. It is not
a measure of financial loss caused by lateness.

## 4. Cancellation Value Concentration

| Value band | Cancelled orders | Associated value | Share of valued cancellations (%) |
|---|---:|---:|---:|
| <50 | 85 | 3,161.21 | 18.44 |
| 50-100 | 124 | 9,044.85 | 26.90 |
| 100-200 | 124 | 17,744.36 | 26.90 |
| 200-500 | 87 | 26,051.72 | 18.87 |
| 500-1000 | 24 | 16,278.66 | 5.21 |
| 1000+ | 17 | 33,604.92 | 3.69 |

The 17 cancelled orders in the 1000+ band account for 33,604.92 in
associated recorded value, approximately 31.74% of all recorded
cancellation associated value.

These orders represent a small count of the valued cancellation
population but a substantial share of its recorded associated value.

This concentration can inform further customer-impact investigation.
It does not establish that high-value orders are more likely to be
cancelled or that these amounts represent financial losses.

## 5. Late-Delivery Value Concentration

| Value band | Late orders | Associated value | Share of late orders (%) |
|---|---:|---:|---:|
| <50 | 1,162 | 43,263.28 | 14.85 |
| 50-100 | 2,316 | 171,213.40 | 29.59 |
| 100-200 | 2,607 | 372,515.48 | 33.31 |
| 200-500 | 1,355 | 399,395.37 | 17.31 |
| 500-1000 | 277 | 187,191.11 | 3.54 |
| 1000+ | 109 | 178,046.32 | 1.39 |

The 100-200 band contains the largest number of late orders, at 2,607
orders (33.31%).

The 200-500 band contributes the largest associated recorded value,
399,395.37.

Orders valued at 500 or more account for 386 late deliveries, approximately
4.93% of late deliveries, but approximately 27.03% of late-delivery
associated value.

These distributions support prioritizing customer-impact investigations
alongside operational measures. Order value alone is not a sufficient
basis for operational prioritization.

## 6. Hypothetical Improvement Scenarios

The scenarios apply assumed proportional reductions to historical
cancellation and late-delivery counts and recorded associated values.

| Assumed reduction | Cancellations avoided (expected) | Valued cancellations avoided (expected) | Cancellation associated value scenario | Late orders avoided (expected) | Late associated value scenario |
|---|---:|---:|---:|---:|---:|
| 10% | 62.50 | 46.10 | 10,588.57 | 782.60 | 135,162.50 |
| 20% | 125.00 | 92.20 | 21,177.14 | 1,565.20 | 270,324.99 |
| 30% | 187.50 | 138.30 | 31,765.72 | 2,347.80 | 405,487.49 |

Fractional order counts represent expected quantities under the mathematical
scenario, not literal observed orders.

Cancellation associated-value scenarios scale the recorded associated
cancellation value proportionally. They do not account for the missing
values of 164 cancelled orders.

The scenarios are sensitivity calculations. They do not demonstrate
that an intervention could achieve the assumed reduction or that the
associated values would translate into financial benefit.

## 7. Business Interpretation

The assessment establishes measurable historical exposure in two
operational processes:

- Cancellation: 625 cancelled orders, with incomplete recorded value.
- Delivery: 7,826 confirmed late deliveries, with complete recorded value
  within the late-delivery population.
- Cancellation value concentration: a relatively small number of recorded
  high-value cancellations contribute a substantial share of the associated
  cancellation value.
- Delivery value concentration: the 200-500 order-value band contributes
  the largest associated late-delivery value.
- Scenario sensitivity: proportional reductions provide illustrative
  benchmarks for evaluating future improvement targets.

The next operational step should be to investigate specific process
mechanisms, establish measurable intervention outcomes and evaluate
performance against a defined baseline.

## 8. Limitations

1. The dataset is observational and does not establish causal effects.
2. Recorded associated order value is not verified financial loss.
3. Cancellation order value is incomplete because 164 cancelled orders
   lack recorded values.
4. Scenario reductions are hypothetical, not intervention results.
5. Fractional scenario counts are expected quantities.
6. Order-value distributions do not establish operational root causes.
7. The dataset originates from the Brazilian Olist marketplace and does
   not establish conditions in the Kenyan retail market.
8. The assessment does not measure profit, refunds, recovery, customer
   lifetime value or intervention costs.

## 9. Conclusion

RetailIQ quantifies cancellation and late-delivery exposure, describes
associated order-value concentration and provides transparent
hypothetical improvement scenarios.

These metrics provide a foundation for operational investigation and
subsequent performance measurement. Financial claims and causal
recommendations require additional evidence.
