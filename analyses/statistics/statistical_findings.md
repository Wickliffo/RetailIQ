# RetailIQ — Batch 12 Statistical Investigation

## Methodology

- Two-sided tests with alpha = 0.05.
- Mann–Whitney U for distribution comparisons.
- Two-proportion z-tests for binary outcomes.
- Risk-difference and odds-ratio 95% confidence intervals.
- Bootstrap percentile 95% CIs for median differences.
- DeLong-style asymptotic 95% CIs for Cliff's delta.
- Bootstrap repetitions: 5000.
- Random seed: 42.
- Holm correction applied to primary hypotheses H1–H3.
- H4 is exploratory and is not included in the Holm family.

## Results

### H1: Freight value: late vs non-late deliveries

- Test: Mann-Whitney U
- Statistic: 3.79036e+08
- Raw p-value: 2.91346e-42
- Holm-adjusted p-value: 5.82692e-42

- Group A: n=7826, median=18.0550, mean=24.6236
- Group B: n=88644, median=17.0700, mean=22.6235
- Median difference (A - B): 0.9850
- Median difference 95% CI: [0.8300, 1.1700]
- Cliff's delta: 0.092750
- Cliff's delta 95% CI: [0.079767, 0.105732]

### H2: Late delivery: multiple-seller vs single-seller orders

- Test: Two-proportion z-test
- Statistic: -8.82177
- Raw p-value: 1.12666e-18
- Holm-adjusted p-value: 1.12666e-18

- Group A: multiple_sellers, 18.0/1275 (1.4118%)
- Group B: single_seller, 7808.0/95195 (8.2021%)
- Risk difference (A - B): -6.7903%
- Risk difference 95% CI: [-7.3364%, -5.9633%]
- Odds ratio (A vs B): 0.1603
- Odds ratio 95% CI: [0.1006, 0.2554]
- Minimum expected cell count: 103.43

### H3: Cancellation: voucher-only vs other payment methods

- Test: Two-proportion z-test
- Statistic: 20.854
- Raw p-value: 1.40083e-96
- Holm-adjusted p-value: 4.20248e-96

- Group A: voucher_only, 76.0/1621 (4.6885%)
- Group B: other_payment_methods, 549.0/97819 (0.5612%)
- Risk difference (A - B): 4.1272%
- Risk difference 95% CI: [3.1996%, 5.2687%]
- Odds ratio (A vs B): 8.7155
- Odds ratio 95% CI: [6.8210, 11.1361]
- Minimum expected cell count: 10.19

### H4: Order value: canceled vs non-canceled orders (exploratory)

- Test: Mann-Whitney U
- Statistic: 2.39361e+07
- Raw p-value: 0.0331326
- Holm-adjusted p-value: not applicable (exploratory)

- Group A: n=461, median=109.9100, mean=229.6870
- Group B: n=98205, median=105.2800, mean=160.2532
- Median difference (A - B): 4.6300
- Median difference 95% CI: [-4.5820, 21.3100]
- Cliff's delta: 0.057423
- Cliff's delta 95% CI: [0.000128, 0.114718]

## H2 Fisher exact sensitivity check

A two-sided Fisher exact test was applied to the H2
seller-count contingency table as a supplementary
robustness check.

- Fisher exact odds ratio: 0.160267.
- Fisher exact two-sided p-value: 2.76589e-26.
- Minimum expected cell count: 103.43.

The exact test supports the same conclusion as the
primary two-proportion z-test. It is not an additional
hypothesis and is not included in the Holm correction.
This remains an observational association, not a causal effect.

## H3 sensitivity analysis

The primary H3 comparison includes three orders whose payment
records contain the not_defined payment type. A sensitivity
comparison excludes those three orders to check whether they
materially affect the result.

- Excluded not_defined orders: 3.
- Voucher-only: 76/1621 (4.6885%).
- Other defined methods: 546/97816 (0.5582%).
- Risk difference: 4.1303%.
- Risk-difference 95% CI: [3.2027%, 5.2717%].
- Odds ratio: 8.7634.
- Odds-ratio 95% CI: [6.8580, 11.1981].
- Two-sided p-value: 3.58967e-97.

This is a robustness check of H3, not an additional primary
hypothesis. It is not included in the H1-H3 Holm correction.
The comparison remains observational and does not establish
that payment method causes cancellation.

## Interpretation limitations

- These are observational associations, not causal effects.
- The Mann–Whitney test compares distributions, not means.
- Cliff's delta ranges from -1 to +1; zero indicates no
  distributional dominance. Positive values favour Group A.
- Cliff's delta confidence intervals use a DeLong-style
  asymptotic variance estimate with half credit for ties.
- H4 uses only orders with observed order values; missingness is
  disproportionately concentrated among canceled orders.
- The bootstrap intervals are percentile intervals and depend
  on the observed sample and resampling assumptions.
- Statistical significance does not establish business importance.
- The tests do not adjust for confounding variables.
- Some customers placed multiple orders. Within-customer
  dependence is not modeled or cluster-adjusted.
- Expected cell counts are checked automatically for the
  binary comparisons; each must be at least five.
