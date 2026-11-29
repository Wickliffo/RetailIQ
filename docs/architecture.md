# RetailIQ — Architecture

## Planned Architecture

### Data Source
Original Olist CSV files.

### Ingestion
Python-based ingestion into PostgreSQL.

### Database
PostgreSQL with raw, staging and analytical layers.

### Transformation
dbt for SQL-based transformations, testing, documentation and lineage.

### Analytics
SQL, pandas, NumPy, Matplotlib and statistical tools as required.

### Machine Learning
Scikit-learn for predictive modelling and evaluation.

### BI
Metabase for interactive dashboards.

### Testing
pytest for Python code and dbt tests for data and model validation.

### Version Control
Git.

### Environment
Ubuntu Linux, Python and uv.

## Architecture Principles

1. Preserve original source data.
2. Never mix raw data with transformed models.
3. Define table grain before joining tables.
4. Avoid join fan-out.
5. Document analytical metrics.
6. Prevent ML leakage.
7. Test transformations.
8. Prefer simple, maintainable solutions.
9. Add technologies only when justified.
10. Reproduce analytical results where practical.

## Conditional Technologies

### MongoDB
Added only if a meaningful document-oriented data workflow is justified.

### Snowflake
Optional controlled cloud-warehouse extension if practical and affordable.
