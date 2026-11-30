# Batch 9.4 — Category Commercial Performance Findings

## Objective

Evaluate product category contributions to commercial activity using item
volume, order coverage, product diversity, item value, freight value
and average item price.

## Dataset

- Model: `retailiq_dbt_marts.mart_product_performance`
- Grain: Order-item
- Categories returned: 72

## Leading categories by item value

| Category | Total item value |
|---|---:|
| Health & beauty | 1,441,248.07 |
| Watches & gifts | 1,305,541.61 |
| Bed & bath table | 1,241,681.72 |
| Sports & leisure | 1,156,656.48 |
| Computers & accessories | 1,059,272.40 |

## Observations

1. Health & beauty leads the categories in total item value.
2. Watches & gifts generates substantial item value despite having
   fewer items sold than several other high-volume categories.
3. Bed & bath table leads item volume with 11,115 items sold.
4. Bed & bath table also records the highest freight value among
   the leading five categories, at 204,693.04.
5. Volume alone is insufficient to rank category performance.
   Average item price and total item value provide additional context.

## Data-quality observations

- Unknown category accounts for 1,627 items.
- Computers records 203 items with an average item price of 1,098.34.
  This unusual average warrants further investigation.
- Small-volume categories may have unstable averages and should not
  be interpreted in the same way as high-volume categories.

## Limitations

- Item value is a project-defined measure and is not necessarily
  accounting revenue or profit.
- Freight value does not directly measure logistics inefficiency.
- Category-level distinct orders overlap across categories.
- Category averages can be affected by product mix and outliers.
- The dataset is Brazilian e-commerce data. Kenyan commercial
  implications are hypotheses requiring local validation.

## Preliminary commercial implications

- Prioritize high-contribution categories for deeper analysis.
- Investigate category-specific delivery performance and cancellations.
- Investigate the unknown category records.
- Examine price distribution and concentration within computers.
- Consider category-level freight ratios in further analysis,
  rather than relying on total freight value alone.

## Status

Category commercial performance analysis completed.
