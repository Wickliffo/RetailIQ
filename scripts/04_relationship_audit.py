"""
RetailIQ relationship audit.

Purpose:
    Investigate key uniqueness and basic referential
    relationships between selected source tables.

Output:
    docs/reports/relationship_audit.json

This is an exploratory relationship audit.
It does not alter source data.
"""

import csv
import json
from pathlib import Path


# ---------------------------------------------------------
# Project paths
# ---------------------------------------------------------

PROJECT_ROOT = Path(__file__).resolve().parent.parent

RAW_DATA_DIR = PROJECT_ROOT / "data" / "raw"

REPORTS_DIR = PROJECT_ROOT / "docs" / "reports"

OUTPUT_FILE = REPORTS_DIR / "relationship_audit.json"


# ---------------------------------------------------------
# Read a CSV into dictionaries
# ---------------------------------------------------------

def read_csv(file_path: Path) -> list[dict]:
    """
    Read a CSV file into a list of dictionaries.

    This approach is acceptable for the current dataset
    scale, but it uses RAM proportional to file size.
    """

    with file_path.open(
        "r",
        encoding="utf-8-sig",
        newline=""
    ) as file:

        return list(
            csv.DictReader(file)
        )


# ---------------------------------------------------------
# Calculate key statistics
# ---------------------------------------------------------

def key_statistics(
    rows: list[dict],
    key: str
) -> dict:
    """
    Calculate missing, distinct and duplicate key statistics.
    """

    values = [
        row.get(key, "")
        for row in rows
    ]

    missing = sum(
        1 for value in values if value == ""
    )

    non_missing = [
        value for value in values if value != ""
    ]

    distinct = set(non_missing)

    duplicate_count = (
        len(non_missing) - len(distinct)
    )

    return {
        "record_count": len(rows),
        "missing_key_count": missing,
        "distinct_non_missing_key_count": (
            len(distinct)
        ),
        "duplicate_key_occurrences": (
            duplicate_count
        ),
    }


# ---------------------------------------------------------
# Relationship checks
# ---------------------------------------------------------

def relationship_check(
    parent_rows: list[dict],
    child_rows: list[dict],
    parent_key: str,
    child_key: str
) -> dict:
    """
    Check whether child key values exist in the parent.

    Null child keys are excluded from the orphan calculation.
    """

    parent_values = {
        row.get(parent_key, "")
        for row in parent_rows
        if row.get(parent_key, "") != ""
    }

    child_values = [
        row.get(child_key, "")
        for row in child_rows
        if row.get(child_key, "") != ""
    ]

    orphan_values = {
        value
        for value in child_values
        if value not in parent_values
    }

    orphan_records = sum(
        1
        for value in child_values
        if value not in parent_values
    )

    return {
        "parent_key": parent_key,
        "child_key": child_key,
        "parent_distinct_keys": len(parent_values),
        "child_non_missing_records": (
            len(child_values)
        ),
        "distinct_orphan_keys": (
            len(orphan_values)
        ),
        "orphan_record_count": (
            orphan_records
        ),
    }


# ---------------------------------------------------------
# Main relationship audit
# ---------------------------------------------------------

def generate_relationship_audit() -> dict:
    """
    Load selected tables and conduct relationship checks.
    """

    orders = read_csv(
        RAW_DATA_DIR / "olist_orders_dataset.csv"
    )

    customers = read_csv(
        RAW_DATA_DIR / "olist_customers_dataset.csv"
    )

    order_items = read_csv(
        RAW_DATA_DIR / "olist_order_items_dataset.csv"
    )

    payments = read_csv(
        RAW_DATA_DIR / "olist_order_payments_dataset.csv"
    )

    reviews = read_csv(
        RAW_DATA_DIR / "olist_order_reviews_dataset.csv"
    )

    products = read_csv(
        RAW_DATA_DIR / "olist_products_dataset.csv"
    )

    sellers = read_csv(
        RAW_DATA_DIR / "olist_sellers_dataset.csv"
    )

    # Key uniqueness investigations.
    keys = {
        "orders.order_id": key_statistics(
            orders, "order_id"
        ),

        "customers.customer_id": key_statistics(
            customers, "customer_id"
        ),

        "order_items.order_id": key_statistics(
            order_items, "order_id"
        ),

        "order_items.order_item_id": key_statistics(
            order_items, "order_item_id"
        ),

        "payments.order_id": key_statistics(
            payments, "order_id"
        ),

        "reviews.order_id": key_statistics(
            reviews, "order_id"
        ),

        "products.product_id": key_statistics(
            products, "product_id"
        ),

        "sellers.seller_id": key_statistics(
            sellers, "seller_id"
        ),
    }

    # Parent-child relationship investigations.
    relationships = {

        "orders_customers": relationship_check(
            customers,
            orders,
            "customer_id",
            "customer_id"
        ),

        "orders_items": relationship_check(
            orders,
            order_items,
            "order_id",
            "order_id"
        ),

        "orders_payments": relationship_check(
            orders,
            payments,
            "order_id",
            "order_id"
        ),

        "orders_reviews": relationship_check(
            orders,
            reviews,
            "order_id",
            "order_id"
        ),

        "items_products": relationship_check(
            products,
            order_items,
            "product_id",
            "product_id"
        ),

        "items_sellers": relationship_check(
            sellers,
            order_items,
            "seller_id",
            "seller_id"
        ),
    }

    result = {
        "project": "RetailIQ",
        "keys": keys,
        "relationships": relationships,
    }

    REPORTS_DIR.mkdir(
        parents=True,
        exist_ok=True
    )

    with OUTPUT_FILE.open(
        "w",
        encoding="utf-8"
    ) as file:

        json.dump(
            result,
            file,
            indent=4,
            ensure_ascii=False
        )

    return result


# ---------------------------------------------------------
# Entry point
# ---------------------------------------------------------

if __name__ == "__main__":

    result = generate_relationship_audit()

    print("\nRelationship audit completed.")

    print(
        f"Output: {OUTPUT_FILE}"
    )

    print("\nKey statistics:")

    for name, statistics in (
        result["keys"].items()
    ):

        print(
            f"{name}: "
            f"{statistics['duplicate_key_occurrences']} "
            "duplicate occurrences"
        )

    print("\nRelationship statistics:")

    for name, statistics in (
        result["relationships"].items()
    ):

        print(
            f"{name}: "
            f"{statistics['orphan_record_count']} "
            "orphan records"
        )