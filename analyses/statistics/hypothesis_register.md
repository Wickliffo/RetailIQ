# RetailIQ — Batch 12 Hypothesis Register

## Investigation design

The investigation tests associations in the historical Olist e-commerce dataset.
The unit of analysis is the order.

- Significance level: 0.05
- Tests: two-sided
- Primary hypothesis family: H1–H3
- Multiple-testing correction: Holm procedure
- H4: exploratory; excluded from the Holm family
- Bootstrap repetitions: 5,000
- Bootstrap random seed: 42

These hypotheses are observational. They do not establish causal effects.

## H1 — Freight value and delivery lateness

**Question:** Do freight-value distributions differ between late and non-late delivered orders?

- Population: 96,470 confirmed delivered orders.
- Groups: late deliveries (7,826) and non-late deliveries (88,644).
- Outcome: order-level freight value.
- Test: two-sided Mann–Whitney U.
- Effect size: Cliff's delta.
- Uncertainty: bootstrap percentile 95% CI for the median difference and asymptotic 95% CI for Cliff's delta.

The Mann–Whitney test evaluates a distributional difference; it is not a direct test of means or medians.

## H2 — Seller count and delivery lateness

**Question:** Does the observed late-delivery proportion differ between multiple-seller and single-seller orders?

- Population: 96,470 confirmed delivered orders.
- Groups: multiple-seller orders (1,275) and single-seller orders (95,195).
- Outcome: whether an order was delivered late.
- Primary test: two-proportion z-test.
- Effect sizes: risk difference and odds ratio.
- Uncertainty: 95% confidence intervals for both effect sizes.
- Robustness check: two-sided Fisher exact test.

This comparison is observational. Differences in order composition, destination, seller characteristics, or other factors may explain the association.

## H3 — Voucher-only payment and cancellation

**Question:** Does the observed cancellation proportion differ between voucher-only orders and orders using other payment methods?

- Population: 99,440 orders with payment records.
- Groups: voucher-only (1,621) and other payment methods (97,819).
- Outcome: whether an order was canceled.
- Primary test: two-proportion z-test.
- Effect sizes: risk difference and odds ratio.
- Uncertainty: 95% confidence intervals for both effect sizes.
- Sensitivity check: exclude the three orders containing the `not_defined` payment type.

The comparison does not establish that payment method causes cancellation. Payment records are not proof of payment settlement or refund.

## H4 — Order value and cancellation (exploratory)

**Question:** Do observed order-value distributions differ between canceled and non-canceled orders?

- Population: 98,666 orders with observed order values.
- Groups: canceled (461) and non-canceled (98,205).
- Outcome: order value.
- Test: two-sided Mann–Whitney U.
- Effect size: Cliff's delta.
- Uncertainty: bootstrap percentile 95% CI for the median difference and asymptotic 95% CI for Cliff's delta.
- Multiplicity: no Holm adjustment; exploratory only.

Order-value missingness differs by cancellation status. The analysis uses observed values only and does not impute missing values to zero. This selection limitation restricts interpretation.

## Assumptions and limitations

- Each row represents an order, but some customers placed multiple orders. The tests do not account for within-customer dependence or cluster standard errors by customer.
- Mann–Whitney U compares distributions. It should not be interpreted automatically as a test of median or mean differences.
- The two-proportion tests rely on sufficiently large expected cell counts; the primary H2 and H3 comparisons passed the expected-count checks.
- The Fisher exact test provides a supplementary check for H2.
- Bootstrap intervals rely on resampling the observed groups and do not correct for confounding or customer-level clustering.
- The dataset is historical and observational. Statistical significance does not demonstrate causation or business importance.
- State-level cancellation comparisons were not included in the primary hypothesis family because several state groups had sparse cancellation counts.
