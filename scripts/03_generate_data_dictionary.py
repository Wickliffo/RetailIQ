"""
RetailIQ data dictionary generator.

Purpose:
    Convert the raw-data audit into a human-readable
    Markdown data dictionary.

Output:
    docs/reports/source_data_dictionary.md
"""

import json
from pathlib import Path


# ---------------------------------------------------------
# Project paths
# ---------------------------------------------------------

PROJECT_ROOT = Path(__file__).resolve().parent.parent

AUDIT_FILE = (
    PROJECT_ROOT
    / "docs"
    / "reports"
    / "raw_data_audit.json"
)

OUTPUT_FILE = (
    PROJECT_ROOT
    / "docs"
    / "reports"
    / "source_data_dictionary.md"
)


# ---------------------------------------------------------
# Generate the Markdown dictionary
# ---------------------------------------------------------

def generate_dictionary() -> None:
    """
    Generate a Markdown data dictionary from the audit JSON.

    The descriptions are intentionally left as pending
    interpretation until the source audit is reviewed.
    """

    with AUDIT_FILE.open(
        "r",
        encoding="utf-8"
    ) as file:

        audit = json.load(file)

    lines = []

    lines.append("# RetailIQ — Source Data Dictionary\n")

    lines.append(
        "Generated from the raw-data audit. "
        "Descriptions require validation.\n"
    )

    lines.append(
        f"Audit generated: "
        f"{audit['audit_generated_at_utc']}\n"
    )

    for filename, file_info in audit["files"].items():

        lines.append(f"\n## {filename}\n")

        lines.append(
            f"- Records: {file_info['row_count']}\n"
        )

        lines.append(
            f"- Columns: {file_info['column_count']}\n"
        )

        lines.append(
            f"- Exact duplicate rows: "
            f"{file_info['exact_duplicate_rows']}\n"
        )

        lines.append(
            "\n| Column | Missing | Missing % | "
            "Unique | Inferred Type | Description |\n"
        )

        lines.append(
            "|---|---:|---:|---:|---|---|\n"
        )

        for column_name, column_info in (
            file_info["columns"].items()
        ):

            inferred_types = ", ".join(
                column_info["inferred_types"].keys()
            )

            description = "Pending source interpretation"

            lines.append(
                f"| {column_name} "
                f"| {column_info['missing_count']} "
                f"| {column_info['missing_percentage']}% "
                f"| {column_info['unique_non_missing_count']} "
                f"| {inferred_types} "
                f"| {description} |\n"
            )

    OUTPUT_FILE.parent.mkdir(
        parents=True,
        exist_ok=True
    )

    OUTPUT_FILE.write_text(
        "".join(lines),
        encoding="utf-8"
    )

    print(
        f"Dictionary generated: {OUTPUT_FILE}"
    )


# ---------------------------------------------------------
# Entry point
# ---------------------------------------------------------

if __name__ == "__main__":
    generate_dictionary()