"""
RetailIQ raw-data audit.

Purpose:
    Profile the original CSV files without modifying them.

The audit records:
    - Row and column counts
    - Column names
    - Inferred data types
    - Missing values
    - Missing-value percentages
    - Unique-value counts
    - Duplicate full rows
    - Sample values

Output:
    docs/reports/raw_data_audit.json

This script is an exploratory audit tool, not a cleaning tool.
"""

import csv
import json
from collections import Counter
from datetime import datetime, timezone
from pathlib import Path


# ---------------------------------------------------------
# Project paths
# ---------------------------------------------------------

PROJECT_ROOT = Path(__file__).resolve().parent.parent

RAW_DATA_DIR = PROJECT_ROOT / "data" / "raw"

REPORTS_DIR = PROJECT_ROOT / "docs" / "reports"

OUTPUT_FILE = REPORTS_DIR / "raw_data_audit.json"


# ---------------------------------------------------------
# Simple type inference
# ---------------------------------------------------------

def infer_type(value: str) -> str:
    """
    Infer a rough data type from a string value.

    This is deliberately conservative.
    It does not replace proper schema definitions.
    """

    if value == "":
        return "missing"

    # Integer-like values
    try:
        int(value)
        return "integer"
    except ValueError:
        pass

    # Float-like values
    try:
        float(value)
        return "numeric"
    except ValueError:
        pass

    # Date/time-like values
    if "T" in value or "-" in value:
        try:
            datetime.fromisoformat(
                value.replace("Z", "+00:00")
            )
            return "datetime_candidate"
        except ValueError:
            pass

    return "string"


# ---------------------------------------------------------
# Profile an individual CSV column
# ---------------------------------------------------------

def profile_column(values: list[str]) -> dict:
    """
    Profile a column's values.

    Returns:
        Missing count, uniqueness, inferred types,
        and example values.
    """

    missing_count = sum(
        1 for value in values if value == ""
    )

    non_missing = [
        value for value in values if value != ""
    ]

    unique_count = len(set(non_missing))

    type_counts = Counter(
        infer_type(value)
        for value in non_missing
    )

    return {
        "missing_count": missing_count,
        "missing_percentage": (
            round(
                missing_count / len(values) * 100,
                2
            )
            if values
            else 0.0
        ),
        "non_missing_count": len(non_missing),
        "unique_non_missing_count": unique_count,
        "inferred_types": dict(type_counts),
        "sample_values": non_missing[:5],
    }


# ---------------------------------------------------------
# Profile a CSV file
# ---------------------------------------------------------

def profile_csv(file_path: Path) -> dict:
    """
    Profile a CSV file using the standard CSV reader.

    Each column is collected for profiling.
    This is suitable for the current dataset scale,
    but may require a streaming approach for much larger data.
    """

    print(f"Auditing: {file_path.name}")

    columns = {}
    row_count = 0
    duplicate_rows = 0

    # Store row signatures to detect exact duplicate rows.
    # This is appropriate for this dataset's approximate scale,
    # but memory usage grows with the number of records.
    seen_rows = set()

    with file_path.open(
        "r",
        encoding="utf-8-sig",
        newline=""
    ) as file:

        reader = csv.DictReader(file)

        headers = reader.fieldnames

        if headers is None:
            raise ValueError(
                f"No header found in {file_path.name}"
            )

        column_values = {
            header: []
            for header in headers
        }

        for row in reader:

            row_count += 1

            # Preserve column values for profiling.
            for header in headers:

                value = row.get(header)

                if value is None:
                    value = ""

                column_values[header].append(value)

            # Detect exact duplicate records.
            row_signature = tuple(
                row.get(header, "")
                for header in headers
            )

            if row_signature in seen_rows:
                duplicate_rows += 1
            else:
                seen_rows.add(row_signature)

    for header in headers:

        columns[header] = profile_column(
            column_values[header]
        )

    return {
        "filename": file_path.name,
        "row_count": row_count,
        "column_count": len(headers),
        "columns": columns,
        "exact_duplicate_rows": duplicate_rows,
    }


# ---------------------------------------------------------
# Audit all CSV files
# ---------------------------------------------------------

def generate_audit() -> dict:
    """
    Generate a raw-data audit for every CSV file.
    """

    REPORTS_DIR.mkdir(
        parents=True,
        exist_ok=True
    )

    csv_files = sorted(
        RAW_DATA_DIR.glob("*.csv")
    )

    if not csv_files:
        raise FileNotFoundError(
            f"No CSV files found in {RAW_DATA_DIR}"
        )

    audit = {
        "project": "RetailIQ",
        "audit_generated_at_utc": (
            datetime.now(timezone.utc).isoformat()
        ),
        "source_directory": "data/raw",
        "file_count": len(csv_files),
        "files": {},
    }

    for file_path in csv_files:

        audit["files"][file_path.name] = profile_csv(
            file_path
        )

    with OUTPUT_FILE.open(
        "w",
        encoding="utf-8"
    ) as file:

        json.dump(
            audit,
            file,
            indent=4,
            ensure_ascii=False
        )

    return audit


# ---------------------------------------------------------
# Entry point
# ---------------------------------------------------------

if __name__ == "__main__":

    audit = generate_audit()

    print("\nRaw-data audit completed.")

    print(
        f"Files audited: "
        f"{audit['file_count']}"
    )

    print(f"Output: {OUTPUT_FILE}")