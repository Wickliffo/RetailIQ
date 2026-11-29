# RetailIQ — Project Scope

## Project

RetailIQ: An End-to-End Retail Analytics, Delivery Reliability, Customer Intelligence and Predictive Decision-Support Framework.

## Primary Business Problem

How can an e-commerce retailer reduce late deliveries and cancellations while protecting customer experience and operational capacity?

## Stakeholder

Operations Manager at a hypothetical mid-sized e-commerce or retail business.

## Primary Objectives

1. Analyze commercial performance.
2. Investigate order fulfilment and delivery reliability.
3. Identify patterns associated with cancellations and late deliveries.
4. Analyze customer purchasing behavior and customer value.
5. Investigate customer satisfaction and review patterns.
6. Develop and evaluate a predictive model for delivery risk, subject to data availability and leakage prevention.
7. Translate analytical findings into practical operational recommendations.
8. Develop a Kenyan adaptation strategy with explicit data requirements and limitations.

## Dataset

Brazilian E-Commerce Public Dataset by Olist.

Source: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

Dataset geography: Brazil.

Dataset period: 2016–2018.

License: CC BY-NC-SA 4.0, subject to verification and compliance.

## Scope Boundaries

- The original dataset is not Kenyan.
- We will not present Brazilian findings as Kenyan findings.
- We will not fabricate inventory, profit, costs, service capacity or other unavailable data.
- Predictive models will be evaluated against appropriate baselines.
- Predictive features must be available at the intended prediction time.
- Correlation will not automatically be interpreted as causation.
- Business recommendations must be supported by evidence.
- Commercial use of the dataset is excluded due to its NonCommercial licensing condition.

## Deliverables

- Reproducible data ingestion pipeline.
- PostgreSQL database.
- dbt transformation framework.
- SQL analytical queries.
- Tested Python analytical code.
- Statistical investigation.
- Predictive modelling and evaluation.
- Metabase dashboards.
- Data quality documentation.
- Architecture decisions.
- Kenyan adaptation strategy.
- Final business report.
- Interview-ready project explanation.

## Project Standards

- Version control through Git.
- Python environment management through uv.
- Documented data provenance.
- Testing with pytest and dbt tests.
- Reproducible analytical results.
- Clear separation between raw data and transformed data.
- Documented assumptions and limitations.
- Evidence-driven conclusions.