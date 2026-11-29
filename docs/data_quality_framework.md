
# RetailIQ — Data Quality Framework

## Purpose

The data-quality framework evaluates the structural integrity,
completeness, uniqueness, validity, referential integrity and
temporal consistency of the raw Olist datasets.

The framework operates against the PostgreSQL raw schema.

## Validation dimensions

- Structural integrity: required tables and columns.
- Completeness: missing or blank mandatory identifiers.
- Uniqueness: duplicate values in expected unique fields.
- Referential integrity: child records referencing missing parents.
- Validity: unexpected order-status values.
- Chronology: selected order timestamp relationships.

## Architecture

The raw schema preserves source data.

The quality framework reads raw data and produces validation
reports. It does not modify raw records.

Subsequent transformations will be implemented in staging,
intermediate and mart layers.

## Reports

- `docs/reports/raw_validation.json`
- `docs/reports/raw_validation_summary.md`

## Limitations

- Only explicitly defined rules are tested.
- Passing checks do not establish complete data correctness.
- Chronology checks exclude missing timestamp values.
- Source-data anomalies are documented and investigated
  rather than automatically corrected.
- The source dataset represents Brazilian e-commerce
  operations, not Kenyan operations.
