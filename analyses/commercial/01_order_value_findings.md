# Analysis 01 — Order Value Distribution

## Observed results

| Metric | Result |
|---|---:|
| Orders analysed | 98,666 |
| Mean order value | 160.58 |
| Median order value | 105.29 |
| Minimum order value | 9.59 |
| Maximum order value | 13,664.08 |
| 90th percentile | 307.69 |

## Observations

- The mean is approximately 52.5% higher than the median.
- This difference suggests a right-skewed order-value distribution.
- 90% of analysed orders had values at or below 307.69.
- The maximum value is substantially above the median and warrants further investigation.
- The mean may not adequately represent the typical order on its own.

## Limitations

- High-value orders have not been investigated individually.
- The distribution shape has not yet been formally visualized.
- The order-value measure is a project-defined commercial metric
  and should not be treated automatically as recognized accounting revenue.

## Preliminary analytical implication

Commercial reporting should consider median and percentile metrics
alongside mean order value to avoid relying exclusively on averages.
