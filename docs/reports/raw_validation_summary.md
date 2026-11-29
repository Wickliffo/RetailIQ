# RetailIQ Raw Data Quality Report

## Summary

- Total checks: 60
- Passed: 56
- Failed: 4

## Raw Table Row Counts

| Table | Rows |
|---|---:|
| olist_orders_dataset | 99,441 |
| olist_customers_dataset | 99,441 |
| olist_order_items_dataset | 112,650 |
| olist_order_payments_dataset | 103,886 |
| olist_order_reviews_dataset | 99,224 |
| olist_products_dataset | 32,951 |
| olist_sellers_dataset | 3,095 |

## Validation Results

| Check | Category | Result | Observed | Expected | Severity |
|---|---|---|---|---|---|
| table_exists_olist_orders_dataset | structure | PASS | True | True | CRITICAL |
| column_exists_olist_orders_dataset_order_id | structure | PASS | True | True | CRITICAL |
| column_exists_olist_orders_dataset_customer_id | structure | PASS | True | True | CRITICAL |
| column_exists_olist_orders_dataset_order_status | structure | PASS | True | True | CRITICAL |
| column_exists_olist_orders_dataset_order_purchase_timestamp | structure | PASS | True | True | CRITICAL |
| column_exists_olist_orders_dataset_order_approved_at | structure | PASS | True | True | CRITICAL |
| column_exists_olist_orders_dataset_order_delivered_carrier_date | structure | PASS | True | True | CRITICAL |
| column_exists_olist_orders_dataset_order_delivered_customer_date | structure | PASS | True | True | CRITICAL |
| column_exists_olist_orders_dataset_order_estimated_delivery_date | structure | PASS | True | True | CRITICAL |
| table_exists_olist_customers_dataset | structure | PASS | True | True | CRITICAL |
| column_exists_olist_customers_dataset_customer_id | structure | PASS | True | True | CRITICAL |
| column_exists_olist_customers_dataset_customer_unique_id | structure | PASS | True | True | CRITICAL |
| table_exists_olist_order_items_dataset | structure | PASS | True | True | CRITICAL |
| column_exists_olist_order_items_dataset_order_id | structure | PASS | True | True | CRITICAL |
| column_exists_olist_order_items_dataset_order_item_id | structure | PASS | True | True | CRITICAL |
| column_exists_olist_order_items_dataset_product_id | structure | PASS | True | True | CRITICAL |
| column_exists_olist_order_items_dataset_seller_id | structure | PASS | True | True | CRITICAL |
| table_exists_olist_order_payments_dataset | structure | PASS | True | True | CRITICAL |
| column_exists_olist_order_payments_dataset_order_id | structure | PASS | True | True | CRITICAL |
| column_exists_olist_order_payments_dataset_payment_type | structure | PASS | True | True | CRITICAL |
| column_exists_olist_order_payments_dataset_payment_value | structure | PASS | True | True | CRITICAL |
| table_exists_olist_order_reviews_dataset | structure | PASS | True | True | CRITICAL |
| column_exists_olist_order_reviews_dataset_review_id | structure | PASS | True | True | CRITICAL |
| column_exists_olist_order_reviews_dataset_order_id | structure | PASS | True | True | CRITICAL |
| table_exists_olist_products_dataset | structure | PASS | True | True | CRITICAL |
| column_exists_olist_products_dataset_product_id | structure | PASS | True | True | CRITICAL |
| table_exists_olist_sellers_dataset | structure | PASS | True | True | CRITICAL |
| column_exists_olist_sellers_dataset_seller_id | structure | PASS | True | True | CRITICAL |
| missing_olist_orders_dataset_order_id | completeness | PASS | 0 | 0 | HIGH |
| missing_olist_orders_dataset_customer_id | completeness | PASS | 0 | 0 | HIGH |
| missing_olist_orders_dataset_order_purchase_timestamp | completeness | PASS | 0 | 0 | HIGH |
| missing_olist_orders_dataset_order_status | completeness | PASS | 0 | 0 | HIGH |
| missing_olist_customers_dataset_customer_id | completeness | PASS | 0 | 0 | HIGH |
| missing_olist_order_items_dataset_order_id | completeness | PASS | 0 | 0 | HIGH |
| missing_olist_order_items_dataset_product_id | completeness | PASS | 0 | 0 | HIGH |
| missing_olist_order_items_dataset_seller_id | completeness | PASS | 0 | 0 | HIGH |
| missing_olist_order_items_dataset_order_item_id | completeness | PASS | 0 | 0 | HIGH |
| missing_olist_order_payments_dataset_order_id | completeness | PASS | 0 | 0 | HIGH |
| missing_olist_order_payments_dataset_payment_type | completeness | PASS | 0 | 0 | HIGH |
| missing_olist_order_reviews_dataset_review_id | completeness | PASS | 0 | 0 | HIGH |
| missing_olist_order_reviews_dataset_order_id | completeness | PASS | 0 | 0 | HIGH |
| missing_olist_products_dataset_product_id | completeness | PASS | 0 | 0 | HIGH |
| missing_olist_sellers_dataset_seller_id | completeness | PASS | 0 | 0 | HIGH |
| duplicates_olist_orders_dataset_order_id | uniqueness | PASS | 0 | 0 | HIGH |
| duplicates_olist_customers_dataset_customer_id | uniqueness | PASS | 0 | 0 | HIGH |
| duplicates_olist_products_dataset_product_id | uniqueness | PASS | 0 | 0 | HIGH |
| duplicates_olist_sellers_dataset_seller_id | uniqueness | PASS | 0 | 0 | HIGH |
| duplicates_olist_order_reviews_dataset_review_id | uniqueness | FAIL | 814 | 0 | HIGH |
| orphan_olist_orders_dataset_customer_id_to_olist_customers_dataset_customer_id | referential_integrity | PASS | 0 | 0 | HIGH |
| orphan_olist_order_items_dataset_order_id_to_olist_orders_dataset_order_id | referential_integrity | PASS | 0 | 0 | HIGH |
| orphan_olist_order_payments_dataset_order_id_to_olist_orders_dataset_order_id | referential_integrity | PASS | 0 | 0 | HIGH |
| orphan_olist_order_reviews_dataset_order_id_to_olist_orders_dataset_order_id | referential_integrity | PASS | 0 | 0 | HIGH |
| orphan_olist_order_items_dataset_product_id_to_olist_products_dataset_product_id | referential_integrity | PASS | 0 | 0 | HIGH |
| orphan_olist_order_items_dataset_seller_id_to_olist_sellers_dataset_seller_id | referential_integrity | PASS | 0 | 0 | HIGH |
| valid_order_statuses | validity | PASS | 0 | ['delivered', 'invoiced', 'shipped', 'processing', 'unavailable', 'canceled', 'created', 'approved'] | HIGH |
| chronology_purchase_before_approval | chronology | PASS | 0 | 0 | MEDIUM |
| chronology_approval_before_carrier | chronology | FAIL | 1359 | 0 | MEDIUM |
| chronology_carrier_before_delivery | chronology | FAIL | 23 | 0 | MEDIUM |
| chronology_purchase_before_delivery | chronology | PASS | 0 | 0 | MEDIUM |
| chronology_delivery_before_estimated | chronology | FAIL | 7827 | 0 | MEDIUM |

## Failed Checks

- **duplicates_olist_order_reviews_dataset_review_id**: Duplicate occurrences in a field expected to be unique. Observed: 814. Expected: 0.
- **chronology_approval_before_carrier**: Records violate the tested timestamp ordering. Observed: 1359. Expected: 0.
- **chronology_carrier_before_delivery**: Records violate the tested timestamp ordering. Observed: 23. Expected: 0.
- **chronology_delivery_before_estimated**: Records violate the tested timestamp ordering. Observed: 7827. Expected: 0.

## Interpretation

Passing checks do not establish that the dataset is free from all quality problems. This framework tests only the documented rules.

Failed checks must be investigated before the affected data is used in analytical models.
