
"""
RetailIQ Raw Data Quality Validation Runner.

Purpose:
    Execute structured quality checks against PostgreSQL raw tables.

Checks:
    - Table and column structure
    - Missing values in critical fields
    - Duplicate primary/business keys
    - Referential integrity
    - Valid order statuses
    - Timestamp chronology

Outputs:
    docs/reports/raw_validation.json
    docs/reports/raw_validation_summary.md

The raw data is read-only during validation.
"""

import json
import os
from pathlib import Path

import psycopg
from psycopg import sql
from dotenv import load_dotenv

from retailiq.quality import (
    evaluate_duplicate_count,
    evaluate_orphan_count,
    evaluate_missing_count,
    evaluate_allowed_values,
    evaluate_timestamp_violations,
    make_check,
)


# ---------------------------------------------------------
# 1. PROJECT PATHS AND ENVIRONMENT
# ---------------------------------------------------------

PROJECT_ROOT = Path(__file__).resolve().parents[1]

load_dotenv(PROJECT_ROOT / ".env")

DB_CONFIG = {
    "host": os.getenv("DB_HOST"),
    "port": os.getenv("DB_PORT", "5432"),
    "dbname": os.getenv("DB_NAME"),
    "user": os.getenv("DB_USER"),
    "password": os.getenv("DB_PASSWORD"),
}

SCHEMA = os.getenv("DB_SCHEMA", "raw")

REPORT_DIR = PROJECT_ROOT / "docs" / "reports"

JSON_REPORT = REPORT_DIR / "raw_validation.json"
MARKDOWN_REPORT = REPORT_DIR / "raw_validation_summary.md"


# ---------------------------------------------------------
# 2. REQUIRED TABLES AND COLUMNS
# ---------------------------------------------------------

REQUIRED_COLUMNS = {
    "olist_orders_dataset": [
        "order_id",
        "customer_id",
        "order_status",
        "order_purchase_timestamp",
        "order_approved_at",
        "order_delivered_carrier_date",
        "order_delivered_customer_date",
        "order_estimated_delivery_date",
    ],
    "olist_customers_dataset": [
        "customer_id",
        "customer_unique_id",
    ],
    "olist_order_items_dataset": [
        "order_id",
        "order_item_id",
        "product_id",
        "seller_id",
    ],
    "olist_order_payments_dataset": [
        "order_id",
        "payment_type",
        "payment_value",
    ],
    "olist_order_reviews_dataset": [
        "review_id",
        "order_id",
    ],
    "olist_products_dataset": [
        "product_id",
    ],
    "olist_sellers_dataset": [
        "seller_id",
    ],
}

EXPECTED_STATUSES = [
    "delivered",
    "invoiced",
    "shipped",
    "processing",
    "unavailable",
    "canceled",
    "created",
    "approved",
]


# ---------------------------------------------------------
# 3. CONNECTION
# ---------------------------------------------------------

def get_connection():
    """
    Establish a connection to PostgreSQL.

    Raise an error if required credentials are unavailable.
    """

    required = ["host", "dbname", "user", "password"]

    missing = [
        key for key in required
        if not DB_CONFIG[key]
    ]

    if missing:
        raise ValueError(
            f"Missing database configuration: {missing}"
        )

    return psycopg.connect(**DB_CONFIG)


# ---------------------------------------------------------
# 4. QUERY HELPERS
# ---------------------------------------------------------

def execute_count_query(connection, query, params=None):
    """
    Execute a query that returns one numeric count.

    This helper reduces repeated cursor logic.
    """

    with connection.cursor() as cursor:
        cursor.execute(query, params)
        result = cursor.fetchone()

    return int(result[0])


def table_exists(connection, table_name):
    """
    Check whether a table exists in the configured schema.
    """

    query = """
        SELECT EXISTS (
            SELECT 1
            FROM information_schema.tables
            WHERE table_schema = %s
              AND table_name = %s
        )
    """

    with connection.cursor() as cursor:
        cursor.execute(query, (SCHEMA, table_name))
        return cursor.fetchone()[0]


def column_exists(connection, table_name, column_name):
    """
    Check whether a required column exists in a table.
    """

    query = """
        SELECT EXISTS (
            SELECT 1
            FROM information_schema.columns
            WHERE table_schema = %s
              AND table_name = %s
              AND column_name = %s
        )
    """

    with connection.cursor() as cursor:
        cursor.execute(
            query,
            (SCHEMA, table_name, column_name),
        )

        return cursor.fetchone()[0]


def get_table_count(connection, table_name):
    """
    Count records in a table.

    SQL identifiers are safely composed using psycopg.sql.
    """

    query = sql.SQL("SELECT COUNT(*) FROM {}.{}").format(
        sql.Identifier(SCHEMA),
        sql.Identifier(table_name),
    )

    with connection.cursor() as cursor:
        cursor.execute(query)
        return int(cursor.fetchone()[0])


def get_missing_count(connection, table_name, column_name):
    """
    Count NULL and blank-string values in a text field.

    Raw ingestion stores CSV fields as TEXT, so blank strings
    are checked alongside SQL NULL values.
    """

    query = sql.SQL("""
        SELECT COUNT(*)
        FROM {}.{}
        WHERE {} IS NULL
           OR TRIM({}) = ''
    """).format(
        sql.Identifier(SCHEMA),
        sql.Identifier(table_name),
        sql.Identifier(column_name),
        sql.Identifier(column_name),
    )

    with connection.cursor() as cursor:
        cursor.execute(query)
        return int(cursor.fetchone()[0])


def get_duplicate_count(connection, table_name, column_name):
    """
    Count duplicate occurrences for an expected unique field.

    The definition used here is:
        Total records minus number of distinct non-null values.

    This is a duplicate-occurrence count, not the number of
    duplicated groups.
    """

    query = sql.SQL("""
        SELECT
            COUNT(*) - COUNT(DISTINCT {})
        FROM {}.{}
        WHERE {} IS NOT NULL
          AND TRIM({}) <> ''
    """).format(
        sql.Identifier(column_name),
        sql.Identifier(SCHEMA),
        sql.Identifier(table_name),
        sql.Identifier(column_name),
        sql.Identifier(column_name),
    )

    with connection.cursor() as cursor:
        cursor.execute(query)
        return int(cursor.fetchone()[0])


def get_orphan_count(
    connection,
    child_table,
    child_column,
    parent_table,
    parent_column,
):
    """
    Count child records without a matching parent record.

    Blank and NULL child keys are excluded from this test.
    Completeness checks handle missing keys separately.
    """

    query = sql.SQL("""
        SELECT COUNT(*)
        FROM {}.{} child
        LEFT JOIN {}.{} parent
            ON child.{} = parent.{}
        WHERE child.{} IS NOT NULL
          AND TRIM(child.{}) <> ''
          AND parent.{} IS NULL
    """).format(
        sql.Identifier(SCHEMA),
        sql.Identifier(child_table),
        sql.Identifier(SCHEMA),
        sql.Identifier(parent_table),
        sql.Identifier(child_column),
        sql.Identifier(parent_column),
        sql.Identifier(child_column),
        sql.Identifier(child_column),
        sql.Identifier(parent_column),
    )

    with connection.cursor() as cursor:
        cursor.execute(query)
        return int(cursor.fetchone()[0])


# ---------------------------------------------------------
# 5. STRUCTURAL CHECKS
# ---------------------------------------------------------

def validate_structure(connection, results):
    """
    Validate required tables and columns.

    This is a structural integrity check.
    """

    for table_name, required_columns in REQUIRED_COLUMNS.items():

        exists = table_exists(connection, table_name)

        results.append(
            make_check(
                name=f"table_exists_{table_name}",
                category="structure",
                passed=exists,
                observed=exists,
                expected=True,
                severity="CRITICAL",
                details=f"Required table: {table_name}",
            )
        )

        if not exists:
            continue

        for column_name in required_columns:

            exists_column = column_exists(
                connection,
                table_name,
                column_name,
            )

            results.append(
                make_check(
                    name=f"column_exists_{table_name}_{column_name}",
                    category="structure",
                    passed=exists_column,
                    observed=exists_column,
                    expected=True,
                    severity="CRITICAL",
                    details=(
                        f"Required column {column_name} "
                        f"in table {table_name}"
                    ),
                )
            )


# ---------------------------------------------------------
# 6. TABLE COMPLETENESS CHECKS
# ---------------------------------------------------------

def validate_completeness(connection, results):
    """
    Validate missing values in important identifiers.

    Not every source field is mandatory. This batch only
    targets core business identifiers.
    """

    fields = {
        "olist_orders_dataset": [
            "order_id",
            "customer_id",
            "order_purchase_timestamp",
            "order_status",
        ],
        "olist_customers_dataset": [
            "customer_id",
        ],
        "olist_order_items_dataset": [
            "order_id",
            "product_id",
            "seller_id",
            "order_item_id",
        ],
        "olist_order_payments_dataset": [
            "order_id",
            "payment_type",
        ],
        "olist_order_reviews_dataset": [
            "review_id",
            "order_id",
        ],
        "olist_products_dataset": [
            "product_id",
        ],
        "olist_sellers_dataset": [
            "seller_id",
        ],
    }

    for table_name, columns in fields.items():

        if not table_exists(connection, table_name):
            continue

        for column_name in columns:

            if not column_exists(
                connection,
                table_name,
                column_name,
            ):
                continue

            missing = get_missing_count(
                connection,
                table_name,
                column_name,
            )

            results.append(
                evaluate_missing_count(
                    count=missing,
                    check_name=(
                        f"missing_{table_name}_{column_name}"
                    ),
                    severity="HIGH",
                )
            )


# ---------------------------------------------------------
# 7. UNIQUENESS CHECKS
# ---------------------------------------------------------

def validate_uniqueness(connection, results):
    """
    Validate fields expected to uniquely identify records.

    These checks are intentionally limited to fields with
    clear uniqueness expectations.
    """

    unique_fields = {
        "olist_orders_dataset": ["order_id"],
        "olist_customers_dataset": ["customer_id"],
        "olist_products_dataset": ["product_id"],
        "olist_sellers_dataset": ["seller_id"],
        "olist_order_reviews_dataset": ["review_id"],
    }

    for table_name, columns in unique_fields.items():

        if not table_exists(connection, table_name):
            continue

        for column_name in columns:

            duplicates = get_duplicate_count(
                connection,
                table_name,
                column_name,
            )

            results.append(
                evaluate_duplicate_count(
                    count=duplicates,
                    check_name=(
                        f"duplicates_{table_name}_{column_name}"
                    ),
                )
            )


# ---------------------------------------------------------
# 8. RELATIONSHIP CHECKS
# ---------------------------------------------------------

def validate_relationships(connection, results):
    """
    Validate key relationships between source tables.

    Multiplicity is expected in some relationships:
        Orders -> order items: one-to-many
        Orders -> payments: one-to-many

    We only test whether the child key references
    a valid parent key.
    """

    relationships = [
        (
            "olist_orders_dataset",
            "customer_id",
            "olist_customers_dataset",
            "customer_id",
        ),
        (
            "olist_order_items_dataset",
            "order_id",
            "olist_orders_dataset",
            "order_id",
        ),
        (
            "olist_order_payments_dataset",
            "order_id",
            "olist_orders_dataset",
            "order_id",
        ),
        (
            "olist_order_reviews_dataset",
            "order_id",
            "olist_orders_dataset",
            "order_id",
        ),
        (
            "olist_order_items_dataset",
            "product_id",
            "olist_products_dataset",
            "product_id",
        ),
        (
            "olist_order_items_dataset",
            "seller_id",
            "olist_sellers_dataset",
            "seller_id",
        ),
    ]

    for (
        child_table,
        child_column,
        parent_table,
        parent_column,
    ) in relationships:

        if not (
            table_exists(connection, child_table)
            and table_exists(connection, parent_table)
        ):
            continue

        orphan_count = get_orphan_count(
            connection,
            child_table,
            child_column,
            parent_table,
            parent_column,
        )

        results.append(
            evaluate_orphan_count(
                count=orphan_count,
                check_name=(
                    f"orphan_{child_table}_{child_column}"
                    f"_to_{parent_table}_{parent_column}"
                ),
            )
        )


# ---------------------------------------------------------
# 9. STATUS VALIDATION
# ---------------------------------------------------------

def validate_order_status(connection, results):
    """
    Check whether order_status values are within
    the expected Olist status vocabulary.
    """

    table_name = "olist_orders_dataset"
    column_name = "order_status"

    if not table_exists(connection, table_name):
        return

    if not column_exists(
        connection,
        table_name,
        column_name,
    ):
        return

    query = sql.SQL("""
        SELECT COUNT(*)
        FROM {}.{}
        WHERE LOWER(TRIM({})) NOT IN ({})
          AND {} IS NOT NULL
          AND TRIM({}) <> ''
    """).format(
        sql.Identifier(SCHEMA),
        sql.Identifier(table_name),
        sql.Identifier(column_name),
        sql.SQL(", ").join(
            sql.Placeholder() for _ in EXPECTED_STATUSES
        ),
        sql.Identifier(column_name),
        sql.Identifier(column_name),
    )

    with connection.cursor() as cursor:
        cursor.execute(query, EXPECTED_STATUSES)
        invalid_count = int(cursor.fetchone()[0])

    results.append(
        evaluate_allowed_values(
            invalid_count=invalid_count,
            check_name="valid_order_statuses",
            allowed_values=EXPECTED_STATUSES,
        )
    )


# ---------------------------------------------------------
# 10. TIMESTAMP CHRONOLOGY
# ---------------------------------------------------------

def validate_timestamp_chronology(connection, results):
    """
    Validate selected order timestamp relationships.

    Missing timestamps are excluded from chronology checks.
    Missingness is evaluated separately.

    This avoids treating missing dates as chronology failures.
    """

    table_name = "olist_orders_dataset"

    if not table_exists(connection, table_name):
        return

    chronology_rules = [
        (
            "purchase_before_approval",
            "order_purchase_timestamp",
            "order_approved_at",
        ),
        (
            "approval_before_carrier",
            "order_approved_at",
            "order_delivered_carrier_date",
        ),
        (
            "carrier_before_delivery",
            "order_delivered_carrier_date",
            "order_delivered_customer_date",
        ),
        (
            "purchase_before_delivery",
            "order_purchase_timestamp",
            "order_delivered_customer_date",
        ),
        (
            "delivery_before_estimated",
            "order_delivered_customer_date",
            "order_estimated_delivery_date",
        ),
    ]

    for rule_name, first_column, second_column in chronology_rules:

        if not (
            column_exists(connection, table_name, first_column)
            and column_exists(connection, table_name, second_column)
        ):
            continue

        query = sql.SQL("""
            SELECT COUNT(*)
            FROM {}.{}
            WHERE {} IS NOT NULL
              AND TRIM({}) <> ''
              AND {} IS NOT NULL
              AND TRIM({}) <> ''
              AND {}::timestamp > {}::timestamp
        """).format(
            sql.Identifier(SCHEMA),
            sql.Identifier(table_name),
            sql.Identifier(first_column),
            sql.Identifier(first_column),
            sql.Identifier(second_column),
            sql.Identifier(second_column),
            sql.Identifier(first_column),
            sql.Identifier(second_column),
        )

        with connection.cursor() as cursor:
            cursor.execute(query)
            violations = int(cursor.fetchone()[0])

        results.append(
            evaluate_timestamp_violations(
                violation_count=violations,
                check_name=f"chronology_{rule_name}",
                severity="MEDIUM",
            )
        )


# ---------------------------------------------------------
# 11. TABLE VOLUME CHECKS
# ---------------------------------------------------------

def collect_table_counts(connection):
    """
    Collect row counts from the loaded raw tables.

    These counts will be included in the report.
    """

    counts = {}

    for table_name in REQUIRED_COLUMNS:

        if not table_exists(connection, table_name):
            counts[table_name] = None
            continue

        counts[table_name] = get_table_count(
            connection,
            table_name,
        )

    return counts


# ---------------------------------------------------------
# 12. REPORT GENERATION
# ---------------------------------------------------------

def generate_markdown_report(report):
    """
    Convert the validation report to human-readable Markdown.
    """

    total_checks = len(report["checks"])

    passed = sum(
        1 for check in report["checks"]
        if check["passed"]
    )

    failed = total_checks - passed

    lines = [
        "# RetailIQ Raw Data Quality Report",
        "",
        "## Summary",
        "",
        f"- Total checks: {total_checks}",
        f"- Passed: {passed}",
        f"- Failed: {failed}",
        "",
        "## Raw Table Row Counts",
        "",
        "| Table | Rows |",
        "|---|---:|",
    ]

    for table_name, count in report["table_counts"].items():

        display_count = (
            "Missing table"
            if count is None
            else f"{count:,}"
        )

        lines.append(
            f"| {table_name} | {display_count} |"
        )

    lines.extend([
        "",
        "## Validation Results",
        "",
        "| Check | Category | Result | Observed | Expected | Severity |",
        "|---|---|---|---|---|---|",
    ])

    for check in report["checks"]:

        status = "PASS" if check["passed"] else "FAIL"

        lines.append(
            f"| {check['name']} "
            f"| {check['category']} "
            f"| {status} "
            f"| {check['observed']} "
            f"| {check['expected']} "
            f"| {check['severity']} |"
        )

    lines.extend([
        "",
        "## Failed Checks",
        "",
    ])

    failed_checks = [
        check for check in report["checks"]
        if not check["passed"]
    ]

    if not failed_checks:
        lines.append("No failed checks.")
    else:

        for check in failed_checks:

            lines.append(
                f"- **{check['name']}**: "
                f"{check['details']} "
                f"Observed: {check['observed']}. "
                f"Expected: {check['expected']}."
            )

    lines.extend([
        "",
        "## Interpretation",
        "",
        "Passing checks do not establish that the dataset is "
        "free from all quality problems. This framework "
        "tests only the documented rules.",
        "",
        "Failed checks must be investigated before the "
        "affected data is used in analytical models.",
        "",
    ])

    return "\n".join(lines)


def save_reports(report):
    """
    Save the JSON and Markdown reports.

    The reports are generated from the same validation results.
    """

    REPORT_DIR.mkdir(parents=True, exist_ok=True)

    with JSON_REPORT.open("w", encoding="utf-8") as file:
        json.dump(
            report,
            file,
            indent=4,
            ensure_ascii=False,
        )

    markdown = generate_markdown_report(report)

    MARKDOWN_REPORT.write_text(
        markdown,
        encoding="utf-8",
    )


# ---------------------------------------------------------
# 13. MAIN EXECUTION
# ---------------------------------------------------------

def main():
    """
    Run the complete validation pipeline.
    """

    results = []

    print("=" * 70)
    print("RetailIQ RAW DATA QUALITY VALIDATION")
    print("=" * 70)

    with get_connection() as connection:

        table_counts = collect_table_counts(connection)

        validate_structure(connection, results)
        validate_completeness(connection, results)
        validate_uniqueness(connection, results)
        validate_relationships(connection, results)
        validate_order_status(connection, results)
        validate_timestamp_chronology(connection, results)

    report = {
        "project": "RetailIQ",
        "schema": SCHEMA,
        "table_counts": table_counts,
        "checks": [
            check.to_dict()
            for check in results
        ],
    }

    save_reports(report)

    total = len(results)

    passed = sum(
        check.passed
        for check in results
    )

    failed = total - passed

    print()
    print("=" * 70)
    print("VALIDATION SUMMARY")
    print("=" * 70)

    print(f"Total checks: {total}")
    print(f"Passed: {passed}")
    print(f"Failed: {failed}")

    for check in results:

        status = "PASS" if check.passed else "FAIL"

        print(
            f"[{status}] {check.name} "
            f"| observed={check.observed}"
        )

    print()
    print(f"JSON report: {JSON_REPORT}")
    print(f"Markdown report: {MARKDOWN_REPORT}")

    print("=" * 70)


if __name__ == "__main__":
    main()
