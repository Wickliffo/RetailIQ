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

```text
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
