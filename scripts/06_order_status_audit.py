"""
RetailIQ order-status audit.

Purpose:
    Count order statuses and investigate the distribution
    of statuses in the source orders dataset.

Output:
    docs/reports/order_status_audit.json
"""

import csv
import json
from collections import Counter
from pathlib import Path


# ---------------------------------------------------------
# Project paths
# ---------------------------------------------------------

PROJECT_ROOT = Path(__file__).resolve().parent.parent

RAW_DATA_DIR = PROJECT_ROOT / "data" / "raw"

REPORTS_DIR = PROJECT_ROOT / "docs" / "reports"

OUTPUT_FILE = REPORTS_DIR / "order_status_audit.json"


# ---------------------------------------------------------
# Audit order statuses
# ---------------------------------------------------------

def generate_status_audit() -> dict:
    """
    Count orders by status and report missing statuses.
    """

    file_path = (
        RAW_DATA_DIR
        / "olist_orders_dataset.csv"
    )

    status_counts = Counter()

    total_records = 0

    with file_path.open(
        "r",
        encoding="utf-8-sig",
        newline=""
    ) as file:

        reader = csv.DictReader(file)

        for row in reader:

            total_records += 1

            status = row.get(
                "order_status",
                ""
            )

            status_counts[status] += 1

    result = {
        "total_records": total_records,
        "status_counts": dict(status_counts),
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

    result = generate_status_audit()

    print("\nOrder-status audit completed.")

    print(
        f"Total records: "
        f"{result['total_records']}"
    )

    for status, count in (
        result["status_counts"].items()
    ):

        print(
            f"{status}: {count}"
        )