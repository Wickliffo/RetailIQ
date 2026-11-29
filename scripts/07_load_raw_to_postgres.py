"""
RetailIQ raw CSV ingestion pipeline.

Purpose:
    Load the original CSV files from data/raw into PostgreSQL.

Design:
    - Preserve source column names.
    - Create one table per source CSV.
    - Store raw fields as TEXT.
    - Use PostgreSQL COPY for efficient bulk loading.
    - Replace existing raw tables on each run.
    - Use a transaction so failed ingestion can be rolled back.

Important:
    This script does not clean or transform the source data.
"""

import csv
import os
from pathlib import Path

import psycopg
from dotenv import load_dotenv
from psycopg import sql


# ---------------------------------------------------------
# Project paths
# ---------------------------------------------------------

PROJECT_ROOT = Path(__file__).resolve().parent.parent

RAW_DATA_DIR = PROJECT_ROOT / "data" / "raw"


# ---------------------------------------------------------
# Load environment variables.
# ---------------------------------------------------------

load_dotenv(PROJECT_ROOT / ".env")


# ---------------------------------------------------------
# Database configuration.
# ---------------------------------------------------------

DB_CONFIG = {
    "host": os.getenv("DB_HOST", "localhost"),
    "port": int(os.getenv("DB_PORT", "5432")),
    "dbname": os.getenv("DB_NAME", "retailiq"),
    "user": os.getenv("DB_USER", "retailiq_user"),
    "password": os.getenv("DB_PASSWORD"),
}

DB_SCHEMA = os.getenv("DB_SCHEMA", "raw")


# ---------------------------------------------------------
# Validate configuration.
# ---------------------------------------------------------

def validate_configuration() -> None:
    """
    Validate required environment variables.

    Prevents connecting when the database password
    or configuration is missing.
    """

    required_variables = [
        "DB_HOST",
        "DB_NAME",
        "DB_USER",
        "DB_PASSWORD",
        "DB_SCHEMA",
    ]

    missing_variables = [
        variable
        for variable in required_variables
        if not os.getenv(variable)
    ]

    if missing_variables:
        raise EnvironmentError(
            "Missing environment variables: "
            + ", ".join(missing_variables)
        )


# ---------------------------------------------------------
# Convert CSV filenames to PostgreSQL table names.
# ---------------------------------------------------------

def filename_to_table_name(file_path: Path) -> str:
    """
    Convert a CSV filename into a table name.

    Example:
        olist_orders_dataset.csv
        -> olist_orders_dataset
    """

    return file_path.stem.lower()


# ---------------------------------------------------------
# Create a raw table using source CSV headers.
# ---------------------------------------------------------

def create_raw_table(
    cursor,
    table_name: str,
    columns: list[str],
) -> None:
    """
    Create a raw PostgreSQL table.

    All source columns are stored as TEXT.
    Existing tables are replaced to make ingestion repeatable.
    """

    table_identifier = sql.Identifier(DB_SCHEMA, table_name)

    column_definitions = [
        sql.SQL("{} TEXT").format(
            sql.Identifier(column_name)
        )
        for column_name in columns
    ]

    create_statement = sql.SQL(
        "CREATE TABLE {} ({})"
    ).format(
        table_identifier,
        sql.SQL(", ").join(column_definitions),
    )

    cursor.execute(
        sql.SQL("DROP TABLE IF EXISTS {}").format(
            table_identifier
        )
    )

    cursor.execute(create_statement)


# ---------------------------------------------------------
# Load a single CSV file.
# ---------------------------------------------------------

def load_csv(
    cursor,
    file_path: Path,
) -> int:
    """
    Load a CSV file into PostgreSQL.

    Returns:
        Number of data rows loaded.
    """

    table_name = filename_to_table_name(file_path)

    print(f"\nLoading: {file_path.name}")

    # Open the CSV with BOM support.
    with file_path.open(
        "r",
        encoding="utf-8-sig",
        newline="",
    ) as file:

        reader = csv.reader(file)

        # Read the source header.
        columns = next(reader, None)

        if not columns:
            raise ValueError(
                f"CSV file has no header: {file_path.name}"
            )

        # Create the raw table.
        create_raw_table(
            cursor,
            table_name,
            columns,
        )

        # Prepare the COPY statement.
        copy_statement = sql.SQL(
            "COPY {} ({}) FROM STDIN"
        ).format(
            sql.Identifier(DB_SCHEMA, table_name),
            sql.SQL(", ").join(
                sql.Identifier(column)
                for column in columns
            ),
        )

        row_count = 0

        # Bulk load the CSV records.
        with cursor.copy(copy_statement) as copy:

            for row in reader:

                copy.write_row(row)

                row_count += 1

    print(
        f"Loaded {row_count:,} rows "
        f"into {DB_SCHEMA}.{table_name}"
    )

    return row_count


# ---------------------------------------------------------
# Load all CSV files.
# ---------------------------------------------------------

def load_all_csv_files() -> dict:
    """
    Load all CSV files from data/raw.

    Returns:
        Dictionary containing table names and row counts.

    The transaction ensures that if a load fails,
    the current transaction can be rolled back.
    """

    csv_files = sorted(
        RAW_DATA_DIR.glob("*.csv")
    )

    if not csv_files:
        raise FileNotFoundError(
            f"No CSV files found in {RAW_DATA_DIR}"
        )

    results = {}

    # psycopg connection context manages the transaction.
    with psycopg.connect(**DB_CONFIG) as connection:

        with connection.cursor() as cursor:

            for file_path in csv_files:

                table_name = filename_to_table_name(
                    file_path
                )

                row_count = load_csv(
                    cursor,
                    file_path,
                )

                results[table_name] = row_count

    # Connection context commits on success.
    # It rolls back if an exception occurs.

    return results


# ---------------------------------------------------------
# Entry point.
# ---------------------------------------------------------

if __name__ == "__main__":

    validate_configuration()

    results = load_all_csv_files()

    print("\n===== INGESTION SUMMARY =====")

    total_rows = 0

    for table_name, row_count in results.items():

        print(
            f"{table_name}: "
            f"{row_count:,} rows"
        )

        total_rows += row_count

    print(
        f"\nTotal rows loaded: "
        f"{total_rows:,}"
    )

    print("Raw ingestion completed successfully.")