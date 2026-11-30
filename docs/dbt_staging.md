# RetailIQ - dbt Staging Layer

## Purpose

The staging layer standardizes raw Olist e-commerce data
before downstream analytical transformations.

The raw datasets remain preserved in the raw schema.
Staging models provide consistent names, data types,
and cleaned representations of source fields.

## Technology

- dbt Core
- dbt-postgres
- PostgreSQL
- SQL
- YAML-based data tests and documentation

## Materialization

All staging models are materialized as PostgreSQL views.

Schema:
retailiq_dbt_staging

## Models

| Model | Purpose |
|---|---|
| stg_olist_orders | Standardizes order statuses and timestamps |
| stg_olist_customers | Standardizes customer identifiers and locations |
| stg_olist_order_items | Standardizes item prices, freight and timestamps |
| stg_olist_order_payments | Standardizes payment fields and numeric values |
| stg_olist_order_reviews | Standardizes reviews, scores and timestamps |
| stg_olist_products | Standardizes product attributes and dimensions |
| stg_olist_sellers | Standardizes seller identifiers and locations |
| stg_olist_geolocation | Standardizes geographic coordinates |
| stg_product_category_translation | Provides category translation fields |

## Transformation Principles

- Preserve the original raw datasets.
- Cast fields into appropriate analytical data types.
- Normalize selected textual values.
- Convert blank review comments to NULL.
- Expose corrected product attribute names in staging.
- Reference raw sources using dbt source definitions.

## Data Quality Controls

The staging layer includes tests for:

- Primary identifier uniqueness.
- Required identifier fields.
- Required timestamps.
- Accepted order statuses.
- Accepted payment types.
- Valid review score values.
- Required geographic values.
- Required product and seller identifiers.

These tests are investigative controls.
Any future failure should be investigated rather than
automatically removed or suppressed.

## Build Results

- Staging models: 9
- Data tests: 32
- Successful models and tests: 41
- Errors: 0
- Skipped: 0

The successful build was executed using dbt Core
with the PostgreSQL adapter.

## Known Source Issues

The original Olist product dataset contains spelling
errors in the raw column names:

- product_name_lenght
- product_description_lenght

The staging layer exposes these as:

- product_name_length
- product_description_length

The staging layer does not modify the raw source tables.

## Next Layer

The intermediate layer will introduce reusable business
logic, analytical grains and controlled joins across
staging models.

The next transformation phase will focus on order-level
business logic, delivery outcomes, cancellation analysis
and operational performance.
