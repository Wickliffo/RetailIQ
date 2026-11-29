
"""
RetailIQ raw-data quality framework.

Purpose:
    Define reusable quality checks and report structures.
    This module separates the validation logic from the script
    that connects to PostgreSQL and executes the checks.
"""

from dataclasses import dataclass, asdict
from typing import Any


@dataclass
class QualityCheck:
    """
    Represents the result of one data-quality check.

    Attributes:
        name: Name of the validation rule.
        category: Quality dimension being tested.
        passed: Whether the check passed.
        observed: Actual result observed during execution.
        expected: Expected result or condition.
        severity: Severity if the check fails.
        details: Additional context.
    """

    name: str
    category: str
    passed: bool
    observed: Any
    expected: Any
    severity: str
    details: str

    def to_dict(self):
        """Convert the check result into a JSON-compatible dictionary."""
        return asdict(self)


def make_check(
    name: str,
    category: str,
    passed: bool,
    observed: Any,
    expected: Any,
    severity: str = "HIGH",
    details: str = "",
) -> QualityCheck:
    """
    Standardize the construction of validation results.

    This prevents different validation functions from returning
    inconsistent report structures.
    """

    return QualityCheck(
        name=name,
        category=category,
        passed=bool(passed),
        observed=observed,
        expected=expected,
        severity=severity,
        details=details,
    )


def evaluate_duplicate_count(
    count: int,
    check_name: str,
    category: str = "uniqueness",
) -> QualityCheck:
    """Pass if a field expected to be unique has no duplicates."""

    return make_check(
        name=check_name,
        category=category,
        passed=count == 0,
        observed=count,
        expected=0,
        severity="HIGH",
        details="Duplicate occurrences in a field expected to be unique.",
    )


def evaluate_orphan_count(
    count: int,
    check_name: str,
) -> QualityCheck:
    """Pass if a foreign-key relationship has no orphan records."""

    return make_check(
        name=check_name,
        category="referential_integrity",
        passed=count == 0,
        observed=count,
        expected=0,
        severity="HIGH",
        details="Records reference parent keys that do not exist.",
    )


def evaluate_missing_count(
    count: int,
    check_name: str,
    severity: str = "MEDIUM",
) -> QualityCheck:
    """Report missing values without assuming every field is mandatory."""

    return make_check(
        name=check_name,
        category="completeness",
        passed=count == 0,
        observed=count,
        expected=0,
        severity=severity,
        details="Null or blank values found in the checked field.",
    )


def evaluate_allowed_values(
    invalid_count: int,
    check_name: str,
    allowed_values: list[str],
) -> QualityCheck:
    """Pass when a field contains no values outside the allowed set."""

    return make_check(
        name=check_name,
        category="validity",
        passed=invalid_count == 0,
        observed=invalid_count,
        expected=allowed_values,
        severity="HIGH",
        details="Values outside the documented allowed set.",
    )


def evaluate_timestamp_violations(
    violation_count: int,
    check_name: str,
    severity: str = "MEDIUM",
) -> QualityCheck:
    """Report invalid temporal relationships."""

    return make_check(
        name=check_name,
        category="chronology",
        passed=violation_count == 0,
        observed=violation_count,
        expected=0,
        severity=severity,
        details="Records violate the tested timestamp ordering.",
    )
