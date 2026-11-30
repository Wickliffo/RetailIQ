# Customer Segmentation Synthesis

## Objective
Combine customer purchasing frequency, cumulative value and historical recency into descriptive customer segments.

## Methodology
- Population: delivered orders (`order_status = 'delivered'`).
- Customer identifier: `customer_unique_id`.
- Frequency: one-time (1 order), repeat (2-5 orders), frequent (6+ orders).
- Value bands: low (<100), medium (100 to <300), high (300+).
- Recency: recent (0-90 days), intermediate (91-365 days), long inactive period (>365 days).
- Recency reference: latest delivered purchase timestamp in the historical dataset.
- Value thresholds are analytical choices, not industry standards.

## Frequency Segment Results

| Segment | Customers | Delivered orders | Total customer value | Average customer value | Customer share | Value share |
|---|---:|---:|---:|---:|---:|---:|
| One-time | 90,557 | 90,557 | 14,555,586.29 | 160.73 | 97.00% | 94.40% |
| Repeat | 2,791 | 5,846 | 855,839.40 | 306.64 | 2.99% | 5.55% |
| Frequent | 10 | 75 | 8,348.06 | 834.81 | 0.01% | 0.05% |

## Key Observations
- The customer population is dominated by one-time purchasers.
- Repeat customers represent approximately 2.99% of the population.
- Frequent customers account for only 10 customers.
- Average cumulative customer value increases across the frequency segments.
- High-value one-time customers represent a potentially relevant group for further analysis.
- Historical recency varies substantially across customer segments.

## Business Interpretation
The results identify a large one-time customer population and a much smaller repeat-purchasing population.

Repeat and frequent customers have higher average cumulative customer value. However, this association does not establish that purchase frequency causes higher customer value.

High-value one-time customers may warrant further investigation because they have generated substantial historical value without recording another delivered purchase during the observation period.

## Limitations
- The analysis is descriptive, not predictive.
- Recency is relative to the historical dataset's latest delivered purchase, not the current date.
- Value thresholds are arbitrary analytical bands.
- The frequent segment contains only 10 customers.
- Historical customer value is not profit.
- The dataset does not establish customer dissatisfaction, churn or campaign effectiveness.
- The data is historical Brazilian e-commerce data and should not be presented as Kenyan market evidence.

## Conclusion
Customer purchasing behaviour is highly concentrated among one-time purchasers. Repeat customers contribute a larger share of value relative to their population share, while the frequent segment is too small for broad conclusions.

These findings provide a descriptive foundation for further customer analysis and potential retention-strategy investigation.
