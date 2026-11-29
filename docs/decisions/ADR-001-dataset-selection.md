# ADR-001: Selection of the Olist Brazilian E-Commerce Dataset

## Status

Accepted — subject to source acquisition and verification.

## Decision

RetailIQ will use the Brazilian E-Commerce Public Dataset by Olist as its primary analytical dataset.

## Reasons

- Multiple relational data domains.
- Approximately 100,000 orders.
- Suitable for SQL, data modelling and transformation practice.
- Rich order-level and item-level data.
- Customer and seller information.
- Delivery timestamps.
- Payment data.
- Review data.
- Suitable for exploratory and statistical analysis.
- Provides a potential dataset for predictive delivery-risk investigation.

## Limitations

- Brazilian geography.
- Historical data from 2016–2018.
- Dataset does not represent Kenyan retail.
- Licensing restricts commercial use.
- Actual schema and data quality remain subject to independent verification.

## Alternatives

Smaller retail datasets were considered less suitable for the intended end-to-end relational analytics workflow.

## Consequences

The project will require source attribution, data-quality auditing, careful join design, documentation of limitations and compliance with the dataset license.

The project will not make claims about Kenyan retail performance based on this dataset alone.
