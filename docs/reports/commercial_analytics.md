# RetailIQ — Project Progress Handover

**Date:** 30 November 2026  
**Project:** RetailIQ  
**Repository:** `~/projects/RetailIQ`  
**Current stage:** Batch 9 — Commercial Analytics

---

## 1. Project objective

RetailIQ is an end-to-end analytics engineering and business intelligence project using the Brazilian Olist e-commerce dataset.

**Business problem:**

How can an e-commerce retailer reduce late deliveries and cancellations while protecting customer experience?

The project demonstrates practical skills in:

- Python and data quality
- PostgreSQL and analytical SQL
- dbt transformations and data modelling
- Commercial and operational analytics
- Predictive analytics and machine learning
- Business intelligence and reporting
- Documentation, testing and Git-based version control

The dataset is Brazilian. Any Kenyan business applications are presented as potential adaptations, not as findings from Kenyan data.

## 2. Development environment

- Operating system: Ubuntu 24.04.4 LTS
- Hardware: Dell Latitude 7400
- Main Python environment: `.venv`
- dbt environment: `.venv-dbt`
- dbt Python version: 3.12.13
- dbt Core: 1.12.7
- PostgreSQL: version 19, port 5432
- Database: `retailiq`
- Database role: `retailiq_user`
- Raw schema: `raw`

Connect to PostgreSQL:

```bash
psql -h localhost -p 5432 -U retailiq_user -d retailiq -W
```

Start PostgreSQL:

```bash
sudo systemctl start postgresql
```

Stop PostgreSQL:

```bash
sudo systemctl stop postgresql
```

The dbt environment is not required for ordinary SQL analysis.

## 3. Completed project batches

| Batch | Work | Status |
|---|---|---|
| 0 | Project foundation | Completed |
| 1 | Dataset acquisition and documentation | Completed |
| 2 | Raw dataset audit and profiling | Completed |
| 3 | PostgreSQL raw data ingestion | Completed |
| 4 | Data-quality framework | Completed |
| 5 | SQL analytical fundamentals | Completed |
| 6 | dbt staging layer | Completed |
| 7 | dbt intermediate layer | Completed |
| 8 | dbt analytical marts | Completed |
| 9 | Commercial analytics | In progress |

### Git milestones confirmed

| Milestone | Commit |
|---|---|
| Project foundation | `6fdf445` |
| Dataset acquisition | `0ba9ce7` |
| Python configuration | `c0d0cbd` |
| Raw dataset audit | `48aa8af` |
| SQL analytical fundamentals | `eb361dd` |
| dbt staging models | `895a293` |
| dbt project scaffold | `17a746b` |
| dbt intermediate layer | `8a30d36` |

**Note:** Batch 8 analytical marts were completed, but their Git commit confirmation was not available in the handover. Verify before proceeding with another commit.

## 4. Data audit findings

Key dataset figures:

- Total orders: 99,441
- Delivered orders in the original audit: 96,478
- Missing carrier delivery timestamps: 1,783
- Missing customer delivery timestamps: 2,965
- Missing approval timestamps: 160
- Delivery-before-estimated anomalies: 7,827

The data-quality work included relationship checks, missing-value analysis, chronology checks and raw data profiling.

## 5. dbt implementation

The dbt project contains 17 models across three layers.

### Staging — 9 models

- `stg_olist_orders`
- `stg_olist_customers`
- `stg_olist_order_items`
- `stg_olist_order_payments`
- `stg_olist_order_reviews`
- `stg_olist_products`
- `stg_olist_sellers`
- `stg_olist_geolocation`
- `stg_product_category_translation`

### Intermediate — 5 models

- `int_order_items`
- `int_order_item_summary`
- `int_order_payments_summary`
- `int_order_reviews_summary`
- `int_orders_enriched`

### Marts — 3 models

- `mart_order_performance`
- `mart_delivery_performance`
- `mart_product_performance`

The mart grains are deliberately different:

- Order performance: one row per order.
- Delivery performance: one row per order.
- Product performance: one row per order item.

This distinction prevents accidental duplication of order-level measures when analysing product-level records.

### dbt validation

- Staging build: PASS 41, WARN 0, ERROR 0.
- Intermediate build: PASS 15, WARN 0, ERROR 0, SKIP 0.
- Product mart validation: 112,650 rows; order-item grain and not-null checks passed.
- Latest reported full build: PASS 48, WARN 0, ERROR 0, SKIP 0.

The core dbt modelling work is complete. Do not rebuild the models unnecessarily.

## 6. Batch 9 — Commercial analytics

Working directory:

```text
analyses/commercial/
```

Planned analyses:

1. Order value distribution
2. Monthly commercial performance
3. Category commercial performance
4. Seller commercial performance
5. Order value by status and cancellation exposure

### 9.1 — Order value distribution

SQL file:

```text
01_order_value_distribution.sql
```

Verified results:

| Metric | Value |
|---|---:|
| Total orders | 98,666 |
| Average order value | 160.58 |
| Median order value | 105.29 |
| Minimum order value | 9.59 |
| Maximum order value | 13,664.08 |
| 90th percentile | 307.69 |

Interpretation:

- The mean is substantially higher than the median, suggesting a right-skewed distribution.
- 90% of orders have a value at or below 307.69.
- The maximum is substantially higher than the median and warrants investigation.
- Mean and median should both be used when describing order value.

The project-defined order value should not automatically be treated as accounting revenue or profit.

Findings file:

```text
01_order_value_findings.md
```

### 9.2 / 9.3 — Monthly commercial performance

SQL file:

```text
02_monthly_commercial_performance.sql
```

Verified summary:

| Metric | Result |
|---|---:|
| Months | 25 |
| First month | September 2016 |
| Last month | October 2018 |
| Total orders | 99,441 |
| Delivered orders in mart summary | 96,470 |
| Canceled orders | 625 |
| Total order value | 15,843,553.24 |

The supplied monthly output showed:

- Order volume generally increased during 2017.
- November 2017 had 7,544 orders, the highest monthly count in the supplied results.
- September 2018 had 16 orders.
- October 2018 had 4 orders.
- Early and final periods are sparse and should not be interpreted as representative demand months.

The user confirmed the monthly results. Do not repeat the verification unnecessarily.

### 9.4 — Category commercial performance

This analysis was part of the Batch 9 sequence. Do not repeat it if already completed and verified in the working conversation.

Expected SQL file:

```text
03_category_commercial_performance.sql
```

### 9.5 — Order value by status and cancellation exposure

This is the point at which the conversation should resume.

Expected SQL file:

```text
05_order_value_by_status.sql
```

Run inside `psql`:

```sql
\i analyses/commercial/05_order_value_by_status.sql
```

Review the output and document the findings.

Important analytical limitation: order value associated with canceled orders is an exposure measure, not confirmed lost revenue or profit.

## 7. Important analytical principles

- Preserve the grain of each model.
- Avoid double-counting order-level values when joining to item-level data.
- Distinguish payment value, item price, freight value and total order value.
- Do not equate canceled order value with confirmed financial loss.
- Do not treat incomplete months as representative.
- Investigate anomalies instead of automatically removing them.
- Record actual SQL outputs and validation results.
- Keep business recommendations proportional to the evidence.

## 8. Git and repository discipline

After completing the Batch 9 analyses:

1. Confirm all SQL files exist.
2. Confirm findings documents exist.
3. Review the Git diff.
4. Stage only the intended commercial analysis files.
5. Commit the completed Batch 9 work.
6. Verify the commit and repository status.

Do not accidentally stage unrelated files, including the previously observed untracked `t_orders_dataset` file, without inspecting it first.

## 9. Next action

Resume at **Batch 9.5 — Order value by status and cancellation exposure**.

Run:

```sql
\i analyses/commercial/05_order_value_by_status.sql
```

Interpret the output, save the findings, and finish the Batch 9 Git milestone.

**Do not restart completed batches or rebuild completed dbt models without a specific reason.**

---

**Handover status:** RetailIQ has completed its foundational engineering, ingestion, data-quality, dbt transformation and analytical mart stages. The active work is commercial SQL analysis in Batch 9.