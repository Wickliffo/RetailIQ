
"""
Tests for the RetailIQ data-quality evaluation functions.

Purpose:
    Test the quality-rule logic independently of the database.
"""

from retailiq.quality import (
    evaluate_duplicate_count,
    evaluate_orphan_count,
    evaluate_missing_count,
    evaluate_allowed_values,
    evaluate_timestamp_violations,
)


def test_zero_duplicates_pass():
    """A unique field with zero duplicate occurrences passes."""

    result = evaluate_duplicate_count(
        count=0,
        check_name="test_unique",
    )

    assert result.passed is True


def test_duplicates_fail():
    """A unique field with duplicate occurrences fails."""

    result = evaluate_duplicate_count(
        count=3,
        check_name="test_unique",
    )

    assert result.passed is False
    assert result.observed == 3


def test_zero_orphans_pass():
    """A valid relationship without orphans passes."""

    result = evaluate_orphan_count(
        count=0,
        check_name="test_relationship",
    )

    assert result.passed is True


def test_orphans_fail():
    """An invalid relationship with orphans fails."""

    result = evaluate_orphan_count(
        count=5,
        check_name="test_relationship",
    )

    assert result.passed is False


def test_zero_missing_values_pass():
    """A field without missing values passes."""

    result = evaluate_missing_count(
        count=0,
        check_name="test_completeness",
    )

    assert result.passed is True


def test_missing_values_fail():
    """Missing values are detected."""

    result = evaluate_missing_count(
        count=7,
        check_name="test_completeness",
    )

    assert result.passed is False
    assert result.observed == 7


def test_allowed_values_pass():
    """No invalid categories means the rule passes."""

    result = evaluate_allowed_values(
        invalid_count=0,
        check_name="test_status",
        allowed_values=["delivered", "canceled"],
    )

    assert result.passed is True


def test_invalid_values_fail():
    """Unexpected categories make the rule fail."""

    result = evaluate_allowed_values(
        invalid_count=2,
        check_name="test_status",
        allowed_values=["delivered", "canceled"],
    )

    assert result.passed is False


def test_zero_timestamp_violations_pass():
    """Correct timestamp chronology passes."""

    result = evaluate_timestamp_violations(
        violation_count=0,
        check_name="test_chronology",
    )

    assert result.passed is True


def test_timestamp_violations_fail():
    """Invalid chronology is detected."""

    result = evaluate_timestamp_violations(
        violation_count=4,
        check_name="test_chronology",
    )

    assert result.passed is False
