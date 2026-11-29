"""
RetailIQ dataset inventory utility.

Purpose:
    Record the properties of the downloaded source CSV files
    without modifying the original dataset.

Records:
    - Filename
    - File size
    - SHA-256 checksum
    - CSV row count
    - CSV column names
    - Inventory generation timestamp

Output:
    docs/reports/dataset_inventory.json
"""

import csv
import hashlib
import json
from datetime import datetime, timezone
from pathlib import Path


# ---------------------------------------------------------
# Project paths
# ---------------------------------------------------------

PROJECT_ROOT = Path(__file__).resolve().parent.parent

RAW_DATA_DIR = PROJECT_ROOT / "data" / "raw"

REPORTS_DIR = PROJECT_ROOT / "docs" / "reports"

OUTPUT_FILE = REPORTS_DIR / "dataset_inventory.json"


# ---------------------------------------------------------
# Calculate the SHA-256 checksum of a file.
# ---------------------------------------------------------

def calculate_sha256(file_path: Path) -> str:
    """
    Calculate the SHA-256 checksum of a file.

    Reading the file in chunks prevents loading large files
    entirely into memory.
    """

    sha256 = hashlib.sha256()

    with file_path.open("rb") as file:

        # Read 1 MB chunks until the file is exhausted.
        for chunk in iter(lambda: file.read(1024 * 1024), b""):
            sha256.update(chunk)

    return sha256.hexdigest()


# ---------------------------------------------------------
# Inspect a CSV file.
# ---------------------------------------------------------

def inspect_csv(file_path: Path) -> dict:
    """
    Inspect a CSV file without modifying it.

    Returns:
        A dictionary containing the filename, size,
        checksum, number of records and column names.
    """

    row_count = 0

    # UTF-8 with BOM support.
    # The BOM is handled if it exists in the file.
    with file_path.open(
        "r",
        encoding="utf-8-sig",
        newline=""
    ) as file:

        reader = csv.reader(file)

        # Read the header separately.
        headers = next(reader, None)

        if headers is None:
            raise ValueError(
                f"CSV file has no header: {file_path.name}"
            )

        # Count actual CSV records, not physical lines.
        # This is important because some CSV fields
        # may contain embedded newline characters.
        for _ in reader:
            row_count += 1

    return {
        "filename": file_path.name,
        "file_size_bytes": file_path.stat().st_size,
        "sha256": calculate_sha256(file_path),
        "data_records": row_count,
        "columns": headers,
    }


# ---------------------------------------------------------
# Generate the inventory for all source CSV files.
# ---------------------------------------------------------

def generate_inventory() -> dict:
    """
    Generate an inventory for every CSV file
    directly inside the raw data directory.
    """

    REPORTS_DIR.mkdir(parents=True, exist_ok=True)

    csv_files = sorted(
        RAW_DATA_DIR.glob("*.csv")
    )

    if not csv_files:
        raise FileNotFoundError(
            f"No CSV files found in {RAW_DATA_DIR}"
        )

    inventory = {
        "project": "RetailIQ",
        "inventory_generated_at_utc": (
            datetime.now(timezone.utc).isoformat()
        ),
        "source_directory": "data/raw",
        "csv_file_count": len(csv_files),
        "files": [],
    }

    for file_path in csv_files:

        print(f"Inspecting: {file_path.name}")

        file_info = inspect_csv(file_path)

        inventory["files"].append(file_info)

    # Write the inventory as readable JSON.
    with OUTPUT_FILE.open(
        "w",
        encoding="utf-8"
    ) as file:

        json.dump(
            inventory,
            file,
            indent=4,
            ensure_ascii=False
        )

    return inventory


# ---------------------------------------------------------
# Entry point.
# ---------------------------------------------------------

if __name__ == "__main__":

    inventory = generate_inventory()

    print("\nInventory completed.")

    print(
        f"CSV files inspected: "
        f"{inventory['csv_file_count']}"
    )

    print(f"Output: {OUTPUT_FILE}")