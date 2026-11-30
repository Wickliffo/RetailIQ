# Order Value by Order Status

## Objective
Evaluate order counts and recorded order value across order statuses,
including financial-data completeness.

## Results

| Status | Orders | Non-null values | Null values | Total order value | Average order value |
|---|---:|---:|---:|---:|---:|
| Approved | 2 | 2 | 0 | 241.08 | 120.54 |
| Canceled | 625 | 461 | 164 | 105885.72 | 229.69 |
| Created | 5 | 0 | 5 | NULL | NULL |
| Delivered | 96478 | 96478 | 0 | 15419773.75 | 159.83 |
| Invoiced | 314 | 312 | 2 | 68988.75 | 221.12 |
| Processing | 301 | 301 | 0 | 69394.11 | 230.55 |
| Shipped | 1107 | 1106 | 1 | 177129.34 | 160.15 |
| Unavailable | 609 | 6 | 603 | 2140.49 | 356.75 |

## Findings

- Delivered orders account for the largest recorded order-value total.
- Canceled orders have 105885.72 in recorded order value across 461
  non-null records. This is cancellation exposure, not confirmed lost revenue.
- 164 canceled orders have missing order values.
- 603 unavailable orders have missing order values.
- The unavailable-status average is based on only six non-null records
  and should not be treated as representative.
- All five created orders have missing order values.
- Invoiced and shipped statuses have minor value completeness gaps.

## Data limitations

- Recorded order value is not necessarily recognized revenue or profit.
- Missing financial values limit comparisons between order statuses.
- Cancellation exposure should not be interpreted as actual financial loss.
- Status-level aggregates alone do not establish causation or business impact.

## Conclusion

Order-status analysis highlights the dominance of delivered orders in
recorded commercial value and identifies substantial financial-data
completeness limitations in unavailable, canceled and created orders.
These limitations must be considered before making financial conclusions.
