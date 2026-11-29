# RetailIQ — Source Data Dictionary
Generated from the raw-data audit. Descriptions require validation.
Audit generated: 2026-11-29T10:56:24.291465+00:00

## olist_customers_dataset.csv
- Records: 99441
- Columns: 5
- Exact duplicate rows: 0

| Column | Missing | Missing % | Unique | Inferred Type | Description |
|---|---:|---:|---:|---|---|
| customer_id | 0 | 0.0% | 99441 | string | Pending source interpretation |
| customer_unique_id | 0 | 0.0% | 96096 | string | Pending source interpretation |
| customer_zip_code_prefix | 0 | 0.0% | 14994 | integer | Pending source interpretation |
| customer_city | 0 | 0.0% | 4119 | string | Pending source interpretation |
| customer_state | 0 | 0.0% | 27 | string | Pending source interpretation |

## olist_geolocation_dataset.csv
- Records: 1000163
- Columns: 5
- Exact duplicate rows: 261831

| Column | Missing | Missing % | Unique | Inferred Type | Description |
|---|---:|---:|---:|---|---|
| geolocation_zip_code_prefix | 0 | 0.0% | 19015 | integer | Pending source interpretation |
| geolocation_lat | 0 | 0.0% | 717372 | numeric | Pending source interpretation |
| geolocation_lng | 0 | 0.0% | 717615 | numeric | Pending source interpretation |
| geolocation_city | 0 | 0.0% | 8011 | string | Pending source interpretation |
| geolocation_state | 0 | 0.0% | 27 | string | Pending source interpretation |

## olist_order_items_dataset.csv
- Records: 112650
- Columns: 7
- Exact duplicate rows: 0

| Column | Missing | Missing % | Unique | Inferred Type | Description |
|---|---:|---:|---:|---|---|
| order_id | 0 | 0.0% | 98666 | string | Pending source interpretation |
| order_item_id | 0 | 0.0% | 21 | integer | Pending source interpretation |
| product_id | 0 | 0.0% | 32951 | string | Pending source interpretation |
| seller_id | 0 | 0.0% | 3095 | string | Pending source interpretation |
| shipping_limit_date | 0 | 0.0% | 93318 | datetime_candidate | Pending source interpretation |
| price | 0 | 0.0% | 5968 | numeric | Pending source interpretation |
| freight_value | 0 | 0.0% | 6999 | numeric | Pending source interpretation |

## olist_order_payments_dataset.csv
- Records: 103886
- Columns: 5
- Exact duplicate rows: 0

| Column | Missing | Missing % | Unique | Inferred Type | Description |
|---|---:|---:|---:|---|---|
| order_id | 0 | 0.0% | 99440 | string | Pending source interpretation |
| payment_sequential | 0 | 0.0% | 29 | integer | Pending source interpretation |
| payment_type | 0 | 0.0% | 5 | string | Pending source interpretation |
| payment_installments | 0 | 0.0% | 24 | integer | Pending source interpretation |
| payment_value | 0 | 0.0% | 29077 | numeric | Pending source interpretation |

## olist_order_reviews_dataset.csv
- Records: 99224
- Columns: 7
- Exact duplicate rows: 0

| Column | Missing | Missing % | Unique | Inferred Type | Description |
|---|---:|---:|---:|---|---|
| review_id | 0 | 0.0% | 98410 | string | Pending source interpretation |
| order_id | 0 | 0.0% | 98673 | string | Pending source interpretation |
| review_score | 0 | 0.0% | 5 | integer | Pending source interpretation |
| review_comment_title | 87656 | 88.34% | 4527 | string, integer, numeric | Pending source interpretation |
| review_comment_message | 58247 | 58.7% | 36159 | string, integer | Pending source interpretation |
| review_creation_date | 0 | 0.0% | 636 | datetime_candidate | Pending source interpretation |
| review_answer_timestamp | 0 | 0.0% | 98248 | datetime_candidate | Pending source interpretation |

## olist_orders_dataset.csv
- Records: 99441
- Columns: 8
- Exact duplicate rows: 0

| Column | Missing | Missing % | Unique | Inferred Type | Description |
|---|---:|---:|---:|---|---|
| order_id | 0 | 0.0% | 99441 | string | Pending source interpretation |
| customer_id | 0 | 0.0% | 99441 | string | Pending source interpretation |
| order_status | 0 | 0.0% | 8 | string | Pending source interpretation |
| order_purchase_timestamp | 0 | 0.0% | 98875 | datetime_candidate | Pending source interpretation |
| order_approved_at | 160 | 0.16% | 90733 | datetime_candidate | Pending source interpretation |
| order_delivered_carrier_date | 1783 | 1.79% | 81018 | datetime_candidate | Pending source interpretation |
| order_delivered_customer_date | 2965 | 2.98% | 95664 | datetime_candidate | Pending source interpretation |
| order_estimated_delivery_date | 0 | 0.0% | 459 | datetime_candidate | Pending source interpretation |

## olist_products_dataset.csv
- Records: 32951
- Columns: 9
- Exact duplicate rows: 0

| Column | Missing | Missing % | Unique | Inferred Type | Description |
|---|---:|---:|---:|---|---|
| product_id | 0 | 0.0% | 32951 | string | Pending source interpretation |
| product_category_name | 610 | 1.85% | 73 | string | Pending source interpretation |
| product_name_lenght | 610 | 1.85% | 66 | integer | Pending source interpretation |
| product_description_lenght | 610 | 1.85% | 2960 | integer | Pending source interpretation |
| product_photos_qty | 610 | 1.85% | 19 | integer | Pending source interpretation |
| product_weight_g | 2 | 0.01% | 2204 | integer | Pending source interpretation |
| product_length_cm | 2 | 0.01% | 99 | integer | Pending source interpretation |
| product_height_cm | 2 | 0.01% | 102 | integer | Pending source interpretation |
| product_width_cm | 2 | 0.01% | 95 | integer | Pending source interpretation |

## olist_sellers_dataset.csv
- Records: 3095
- Columns: 4
- Exact duplicate rows: 0

| Column | Missing | Missing % | Unique | Inferred Type | Description |
|---|---:|---:|---:|---|---|
| seller_id | 0 | 0.0% | 3095 | string | Pending source interpretation |
| seller_zip_code_prefix | 0 | 0.0% | 2246 | integer | Pending source interpretation |
| seller_city | 0 | 0.0% | 611 | string, integer | Pending source interpretation |
| seller_state | 0 | 0.0% | 23 | string | Pending source interpretation |

## product_category_name_translation.csv
- Records: 71
- Columns: 2
- Exact duplicate rows: 0

| Column | Missing | Missing % | Unique | Inferred Type | Description |
|---|---:|---:|---:|---|---|
| product_category_name | 0 | 0.0% | 71 | string | Pending source interpretation |
| product_category_name_english | 0 | 0.0% | 71 | string | Pending source interpretation |
