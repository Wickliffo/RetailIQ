# RetailIQ
## E-commerce Cancellation & Delivery Performance Analytics

RetailIQ is an evidence-driven analytics project investigating order cancellations and delivery performance using the Brazilian E-Commerce Public Dataset by Olist.

The project combines Python, SQL, PostgreSQL, dbt, statistical investigation and Metabase to build validated analytical models and identify operational patterns that warrant management investigation.

> **Scope:** This project uses historical Brazilian e-commerce data (2016–2018). Findings are not evidence of Kenyan retail behaviour, and observational associations are not causal conclusions.

## Business Questions

- What patterns are associated with order cancellations?
- Where does delivery time accumulate across the fulfillment process?
- Which historical periods and order characteristics warrant further investigation?
- What operational evidence is missing for reliable root-cause analysis?

## Key Findings

| Indicator | Observed result |
|---|---:|
| Total orders | 99,441 |
| Canceled orders | 625 |
| Cancellation rate | 0.63% |
| Confirmed deliveries | 96,470 |
| Late deliveries | 7,826 |
| Late-delivery rate | 8.11% |
| Average delivery duration | 12.56 days |
| Average pre-handoff duration | 3.23 days |
| Average post-handoff duration | 9.33 days |

The analysis identified associations involving voucher-only cancellations, approval timestamp anomalies, delivery-stage durations and historical performance periods.

These findings guide investigation priorities; they do not establish causation or verified financial losses.

## Architecture

\`\`\`text
Olist CSV Data
     |
     v
Source / Raw Data
     |
     v
PostgreSQL
     |
     v
dbt Staging Views
     |
     v
dbt Intermediate Views
     |
     v
dbt Analytical Marts
     |
     +------ SQL Analysis
     |
     +------ Statistical Investigation
     |
     +------ Metabase Dashboards
\`\`\`

### Technology Stack

- **Python:** analysis, validation and statistical investigation
- **SQL:** analytical queries and data investigation
- **PostgreSQL:** database and analytical storage
- **dbt:** transformation, model organization and data testing
- **Metabase:** business intelligence dashboards
- **pytest:** Python testing
- **uv:** Python dependency management
- **Git:** version control

## Analytical Models

The dbt project contains:

- 9 staging models
- 5 intermediate models
- 3 analytical mart models

The marts are:

- \`mart_order_performance\`
- \`mart_delivery_performance\`
- \`mart_product_performance\`

## Dashboards

Two Metabase dashboards were developed:

1. **RetailIQ — Cancellation & Delivery Performance** — two tabs.
2. **RetailIQ — Delivery Performance** — one tab.

Exported dashboard evidence and documentation are maintained in
[`docs/dashboards/`](docs/dashboards/).

### Dashboard PDF Evidence

- [Metabase - RetailIQ — Cancellation & Delivery Performance.pdf](docs/dashboards/Metabase - RetailIQ — Cancellation & Delivery Performance.pdf)
- [Metabase - RetailIQ — Delivery Performance.pdf](docs/dashboards/Metabase - RetailIQ — Delivery Performance.pdf)

See [dashboard documentation](docs/dashboards/dashboard_documentation.md).

## Validation

The full dbt build completed successfully:

| Validation | Result |
|---|---:|
| dbt models | 17 |
| dbt tests | 48 passed |
| Python tests | 10 passed |
| dbt build errors | 0 |
| dbt build warnings | 0 |

The full dbt build recreated the model graph and executed its associated tests successfully.

Additional validation included mart grain checks, key uniqueness, population reconciliation and source-to-mart reconciliation.

## Repository Structure

\`\`\`text
RetailIQ/
├── analyses/
│   ├── cancellations/
│   ├── commercial/
│   ├── customer_analytics/
│   ├── cross_process/
│   ├── delivery/
│   ├── payments/
│   └── statistics/
├── data/
├── dbt/
│   └── retailiq_dbt/
├── docs/
│   ├── decisions/
│   └── reports/
├── scripts/
├── sql/
├── src/
├── tests/
├── README.md
├── pyproject.toml
└── uv.lock
\`\`\`

## Reproducibility

The project uses Python, PostgreSQL and dbt.

See:

- [Architecture](docs/architecture.md)
- [Database Setup](docs/database_setup.md)
- [Data Source](docs/data_source.md)
- [Project Scope](docs/project_scope.md)
- [Executive Decision Report](docs/reports/batch_20_executive_decision_report.md)

Original dataset files are excluded from Git. Data acquisition and setup instructions are documented in the repository.

## Limitations

- The dataset is historical and observational.
- Statistical associations do not establish causation.
- Recorded order values are not verified losses.
- The dataset does not contain sufficient event-level evidence to establish many operational root causes.
- The results are not Kenyan market research.

## Data Source

[Brazilian E-Commerce Public Dataset by Olist — Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

- Geography: Brazil
- Period: 2016–2018
- License: CC BY-NC-SA 4.0
- Usage: Non-commercial educational and portfolio analysis

Original data files are excluded from Git.

---

RetailIQ is a portfolio analytics project focused on analytical integrity, reproducible transformations, validation and evidence-based management investigation.
