"""
RetailIQ timestamp audit.

Purpose:
    Investigate timestamp completeness and chronology
    in the orders dataset.

Output:
    docs/reports/timestamp_audit.json
"""

import csv
import json
from datetime import datetime
from pathlib import Path


# ---------------------------------------------------------
# Project paths
# ---------------------------------------------------------

PROJECT_ROOT = Path(__file__).resolve().parent.parent

RAW_DATA_DIR = PROJECT_ROOT / "data" / "raw"

REPORTS_DIR = PROJECT_ROOT / "docs" / "reports"

OUTPUT_FILE = REPORTS_DIR / "timestamp_audit.json"


# ---------------------------------------------------------
# Timestamp columns to investigate
# ---------------------------------------------------------

TIMESTAMP_COLUMNS = [
    "order_purchase_timestamp",
    "order_approved_at",
    "order_delivered_carrier_date",
    "order_delivered_customer_date",
    "order_estimated_delivery_date",
]


# ---------------------------------------------------------
# Parse timestamp strings
# ---------------------------------------------------------

def parse_timestamp(value: str):
    """
    Parse a timestamp string into a datetime object.

    Empty or invalid values return None.
    """

    if not value:
        return None

    try:
        return datetime.fromisoformat(
            value.replace("Z", "+00:00")
        )

    except ValueError:
        return None


# ---------------------------------------------------------
# Audit timestamp columns
# ---------------------------------------------------------

def audit_timestamps() -> dict:
    """
    Calculate completeness and chronological
    consistency indicators for order timestamps.
    """

    file_path = (
        RAW_DATA_DIR
        / "olist_orders_dataset.csv"
    )

    counts = {}
    parsed_values = {}
    chronology_counts = {}

    for column in TIMESTAMP_COLUMNS:

        counts[column] = {
            "non_missing": 0,
            "missing": 0,
            "invalid": 0,
        }

        parsed_values[column] = []

    # Read the orders dataset.
    with file_path.open(
        "r",
        encoding="utf-8-sig",
        newline=""
    ) as file:

        reader = csv.DictReader(file)

        for row in reader:

            for column in TIMESTAMP_COLUMNS:

                value = row.get(column, "")

                if not value:

                    counts[column]["missing"] += 1

                    continue

                parsed = parse_timestamp(value)

                if parsed is None:

                    counts[column]["invalid"] += 1

                    continue

                counts[column]["non_missing"] += 1

                parsed_values[column].append(
                    parsed
                )

    # Min and max values.
    ranges = {}

    for column in TIMESTAMP_COLUMNS:

        values = parsed_values[column]

        if values:

            ranges[column] = {
                "minimum": min(values).isoformat(),
                "maximum": max(values).isoformat(),
            }

        else:

            ranges[column] = None

    # Chronological checks.
    chronology_pairs = [
        (
            "purchase_before_approval",
            "order_purchase_timestamp",
            "order_approved_at"
        ),

        (
            "approval_before_carrier",
            "order_approved_at",
            "order_delivered_carrier_date"
        ),

        (
            "carrier_before_delivery",
            "order_delivered_carrier_date",
            "order_delivered_customer_date"
        ),

        (
            "purchase_before_delivery",
            "order_purchase_timestamp",
            "order_delivered_customer_date"
        ),

        (
            "delivery_before_estimated_date",
            "order_delivered_customer_date",
            "order_estimated_delivery_date"
        ),
    ]

    # A second pass is necessary to compare timestamps
    # within individual records.
    with file_path.open(
        "r",
        encoding="utf-8-sig",
        newline=""
    ) as file:

        reader = csv.DictReader(file)

        for name, first, second in chronology_pairs:

            chronology_counts[name] = {
                "comparable_records": 0,
                "violations": 0,
            }

        for row in reader:

            for name, first, second in (
                chronology_pairs
            ):

                first_value = parse_timestamp(
                    row.get(first, "")
                )

                second_value = parse_timestamp(
                    row.get(second, "")
                )

                if (
                    first_value is None
                    or second_value is None
                ):
                    continue

                chronology_counts[name][
                    "comparable_records"
                ] += 1

                if first_value > second_value:

                    chronology_counts[name][
                        "violations"
                    ] += 1

    result = {
        "timestamp_columns": counts,
        "timestamp_ranges": ranges,
        "chronology_checks": chronology_counts,
    }

    REPORTS_DIR.mkdir(
        parents=True,
        exist_ok=True
    )

    with OUTPUT_FILE.open(
        "w",
        encoding="utf-8"
    ) as output:

        json.dump(
            result,
            output,
            indent=4,
            ensure_ascii=False
        )

    return result


# ---------------------------------------------------------
# Entry point
# ---------------------------------------------------------

if __name__ == "__main__":

    result = audit_timestamps()

    print("\nTimestamp audit completed.")

    print(
        f"Output: {OUTPUT_FILE}"
    )

    print("\nTimestamp completeness:")

    for column, statistics in (
        result["timestamp_columns"].items()
    ):

        print(
            f"{column}: "
            f"{statistics['missing']} missing, "
            f"{statistics['invalid']} invalid"
        )

    print("\nChronology checks:")

    for name, statistics in (
        result["chronology_checks"].items()
    ):

        print(
            f"{name}: "
            f"{statistics['violations']} violations "
            f"out of "
            f"{statistics['comparable_records']} "
            "comparable records"
        )