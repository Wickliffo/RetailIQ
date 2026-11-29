# RetailIQ — Raw Data Audit Report

## 1. Purpose

This report documents the initial audit of the Olist Brazilian E-Commerce Public Dataset before database design and analytical transformation.

The audit examines source structure, completeness, duplicates, keys, relationships, timestamps, status distributions and potential data-quality risks.

## 2. Source

Brazilian E-Commerce Public Dataset by Olist.

Source: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

Geography: Brazil.

Period: 2016–2018.

## 3. Audit Artifacts

- `dataset_inventory.json`
- `raw_data_audit.json`
- `relationship_audit.json`
- `timestamp_audit.json`
- `order_status_audit.json`
- `source_data_dictionary.md`

## 4. Source Table Inventory

To be completed using the actual inventory and audit results.

| Source table | Records | Columns | Grain | Key |
|---|---:|---:|---|---|
| Orders | Pending | Pending | Pending | Pending |
| Customers | Pending | Pending | Pending | Pending |
| Order items | Pending | Pending | Pending | Pending |
| Payments | Pending | Pending | Pending | Pending |
| Reviews | Pending | Pending | Pending | Pending |
| Products | Pending | Pending | Pending | Pending |
| Sellers | Pending | Pending | Pending | Pending |
| Geolocation | Pending | Pending | Pending | Pending |
| Category translation | Pending | Pending | Pending | Pending |

## 5. Data Quality

### Missing Values

Pending audit interpretation.

### Duplicate Records

Pending audit interpretation.

### Key Uniqueness

Pending audit interpretation.

### Referential Integrity

Pending audit interpretation.

### Timestamp Integrity

Pending audit interpretation.

### Order Status Distribution

Pending audit interpretation.

## 6. Relationship and Grain Risks

Potential multi-record relationships must be investigated before joins.

Examples:

- Orders to order items.
- Orders to payments.
- Orders to reviews.
- Products to order items.
- Sellers to order items.
- Customers to orders.

Join fan-out must be prevented when combining tables at different grains.

## 7. Initial Analytical Risks

- Missing timestamps may limit delivery analysis.
- Multiple order items can distort order-level metrics if joins are not controlled.
- Multiple payments can distort payment totals if joins are not controlled.
- Customer identifiers may represent distinct customer records rather than customer lifetime identity.
- Cancellation and incomplete statuses may affect analytical definitions.
- Geographic information may require careful interpretation.
- The source dataset is Brazilian and historical.

## 8. Next Steps

1. Investigate the audit findings.
2. Confirm source table grain.
3. Establish key and relationship definitions.
4. Develop the source-level data dictionary.
5. Design the PostgreSQL raw ingestion layer.
6. Establish data-quality expectations.

## 9. Limitations

The initial audit is descriptive.

It does not establish causal relationships or demonstrate that the data represents Kenyan retail operations.

Data-quality findings must be investigated before transformations or analytical conclusions.
