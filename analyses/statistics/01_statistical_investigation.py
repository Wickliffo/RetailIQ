from pathlib import Path

import numpy as np
import pandas as pd
from scipy.stats import fisher_exact, mannwhitneyu
from statsmodels.stats.contingency_tables import Table2x2
from statsmodels.stats.multitest import multipletests
from statsmodels.stats.proportion import (
    confint_proportions_2indep,
    proportions_ztest,
)


BASE_DIR = Path(__file__).resolve().parent
DATA_DIR = BASE_DIR / "data"
RESULTS_DIR = BASE_DIR / "results"

BOOTSTRAP_REPLICATES = 5000
RANDOM_SEED = 42
ALPHA = 0.05

RESULTS_DIR.mkdir(parents=True, exist_ok=True)


def load_data(filename, expected_rows):
    """Load and validate an order-level CSV dataset."""
    path = DATA_DIR / filename
    df = pd.read_csv(path)

    if len(df) != expected_rows:
        raise ValueError(
            f"{filename}: expected {expected_rows} rows, got {len(df)}"
        )

    if df["order_id"].duplicated().any():
        raise ValueError(f"{filename}: duplicate order IDs found")

    if df.isna().any().any():
        raise ValueError(f"{filename}: missing values found")

    return df


def parse_boolean(series, column_name):
    """Convert CSV boolean values safely."""
    true_values = {"true", "1", "t", "yes", "y"}
    false_values = {"false", "0", "f", "no", "n"}

    def _parse_item(value):
        if isinstance(value, bool):
            return value
        if isinstance(value, (int, float)):
            if value == 1:
                return True
            if value == 0:
                return False
            raise ValueError(f"Unexpected boolean values in {column_name}")
        if isinstance(value, str):
            normalized = value.strip().lower()
            if normalized in true_values:
                return True
            if normalized in false_values:
                return False
        raise ValueError(f"Unexpected boolean values in {column_name}")

    return series.map(_parse_item).astype(bool)


def bootstrap_median_difference(
    group_a,
    group_b,
    rng,
    repetitions=BOOTSTRAP_REPLICATES,
):
    """Percentile bootstrap CI for median(A) minus median(B)."""
    a = np.asarray(group_a, dtype=float)
    b = np.asarray(group_b, dtype=float)

    differences = np.empty(repetitions)

    for i in range(repetitions):
        sample_a = rng.choice(a, size=len(a), replace=True)
        sample_b = rng.choice(b, size=len(b), replace=True)

        differences[i] = np.median(sample_a) - np.median(sample_b)

    lower, upper = np.percentile(differences, [2.5, 97.5])
    return float(lower), float(upper)


def cliffs_delta_from_u(u_statistic, n_a, n_b):
    """Cliff's delta; positive means group A tends to have larger values."""
    return float((2 * u_statistic / (n_a * n_b)) - 1)


def cliffs_delta_with_ci(group_a, group_b):
    """
    Calculate Cliff's delta and a DeLong-style asymptotic 95% CI.

    Ties receive half credit. Variance is estimated from per-observation
    placement values without performing pairwise comparisons.
    """
    a = np.asarray(group_a, dtype=float)
    b = np.asarray(group_b, dtype=float)

    if len(a) < 2 or len(b) < 2:
        raise ValueError("Both groups need at least two observations")

    b_sorted = np.sort(b)
    a_sorted = np.sort(a)

    a_left = np.searchsorted(b_sorted, a, side="left")
    a_right = np.searchsorted(b_sorted, a, side="right")
    v10 = (a_left + a_right) / (2 * len(b))

    b_left = np.searchsorted(a_sorted, b, side="left")
    b_right = np.searchsorted(a_sorted, b, side="right")
    v01 = (
        len(a) - b_right + 0.5 * (b_right - b_left)
    ) / len(a)

    auc = float(np.mean(v10))
    delta = 2 * auc - 1

    variance_auc = (
        np.var(v10, ddof=1) / len(a)
        + np.var(v01, ddof=1) / len(b)
    )
    standard_error = 2 * np.sqrt(variance_auc)

    lower = max(-1.0, delta - 1.96 * standard_error)
    upper = min(1.0, delta + 1.96 * standard_error)

    return float(delta), float(lower), float(upper)


def distribution_test(
    hypothesis_id,
    description,
    group_a,
    group_b,
    rng,
    group_a_name,
    group_b_name,
):
    """Mann-Whitney test plus distribution summaries and effect sizes."""
    a = np.asarray(group_a, dtype=float)
    b = np.asarray(group_b, dtype=float)

    test = mannwhitneyu(
        a,
        b,
        alternative="two-sided",
        method="asymptotic",
    )

    ci_low, ci_high = bootstrap_median_difference(a, b, rng)
    delta, delta_ci_low, delta_ci_high = cliffs_delta_with_ci(a, b)

    return {
        "hypothesis": hypothesis_id,
        "comparison": description,
        "test": "Mann-Whitney U",
        "group_a": group_a_name,
        "n_a": len(a),
        "median_a": float(np.median(a)),
        "mean_a": float(np.mean(a)),
        "group_b": group_b_name,
        "n_b": len(b),
        "median_b": float(np.median(b)),
        "mean_b": float(np.mean(b)),
        "median_difference_a_minus_b": float(
            np.median(a) - np.median(b)
        ),
        "median_difference_ci_95_low": ci_low,
        "median_difference_ci_95_high": ci_high,
        "cliffs_delta": delta,
        "cliffs_delta_ci_95_low": delta_ci_low,
        "cliffs_delta_ci_95_high": delta_ci_high,
        "statistic": float(test.statistic),
        "p_value": float(test.pvalue),
    }


def binary_comparison(
    hypothesis_id,
    description,
    group_a_name,
    successes_a,
    total_a,
    group_b_name,
    successes_b,
    total_b,
):
    """Two-proportion z-test, risk difference CI and odds ratio CI."""
    failures_a = total_a - successes_a
    failures_b = total_b - successes_b

    count = np.array([successes_a, successes_b])
    nobs = np.array([total_a, total_b])

    statistic, p_value = proportions_ztest(
        count,
        nobs,
        alternative="two-sided",
    )

    risk_a = successes_a / total_a
    risk_b = successes_b / total_b

    ci_low, ci_high = confint_proportions_2indep(
        count1=successes_a,
        nobs1=total_a,
        count2=successes_b,
        nobs2=total_b,
        method="newcombe",
        compare="diff",
    )

    # Rows: group A, group B. Columns: outcome, no outcome.
    contingency_table = np.array([
        [successes_a, failures_a],
        [successes_b, failures_b],
    ])

    expected_counts = (
        np.outer(
            contingency_table.sum(axis=1),
            contingency_table.sum(axis=0),
        )
        / contingency_table.sum()
    )

    minimum_expected_count = float(expected_counts.min())

    if minimum_expected_count < 5:
        raise ValueError(
            f"{hypothesis_id}: expected cell count below 5 "
            f"({minimum_expected_count:.4f})"
        )

    table = Table2x2(contingency_table)
    odds_ratio = float(table.oddsratio)
    odds_ratio_ci = table.oddsratio_confint()

    return {
        "hypothesis": hypothesis_id,
        "comparison": description,
        "test": "Two-proportion z-test",
        "group_a": group_a_name,
        "n_a": total_a,
        "events_a": successes_a,
        "rate_a": risk_a,
        "group_b": group_b_name,
        "n_b": total_b,
        "events_b": successes_b,
        "rate_b": risk_b,
        "risk_difference_a_minus_b": risk_a - risk_b,
        "risk_difference_ci_95_low": float(ci_low),
        "risk_difference_ci_95_high": float(ci_high),
        "odds_ratio_a_vs_b": odds_ratio,
        "odds_ratio_ci_95_low": float(odds_ratio_ci[0]),
        "odds_ratio_ci_95_high": float(odds_ratio_ci[1]),
        "minimum_expected_cell_count": minimum_expected_count,
        "statistic": float(statistic),
        "p_value": float(p_value),
    }


def main():
    rng = np.random.default_rng(RANDOM_SEED)

    print("Loading and validating datasets...")

    freight = load_data("freight_delivery.csv", 96470)
    seller = load_data("seller_delivery.csv", 96470)
    payment = load_data("payment_cancellation.csv", 99440)
    payment_sensitivity = load_data(
        "payment_cancellation_sensitivity.csv", 99440
    )
    order_value = load_data("order_value_cancellation.csv", 98666)

    freight["is_late_delivery"] = parse_boolean(
        freight["is_late_delivery"], "is_late_delivery"
    )
    seller["is_late_delivery"] = parse_boolean(
        seller["is_late_delivery"], "is_late_delivery"
    )
    payment["is_canceled"] = parse_boolean(
        payment["is_canceled"], "is_canceled"
    )
    payment_sensitivity["has_not_defined"] = parse_boolean(
        payment_sensitivity["has_not_defined"], "has_not_defined"
    )
    payment_sensitivity["is_canceled"] = parse_boolean(
        payment_sensitivity["is_canceled"], "is_canceled"
    )

    anomalies = payment_sensitivity[
        payment_sensitivity["has_not_defined"]
    ]

    if len(anomalies) != 3:
        raise ValueError(
            f"Expected 3 not_defined orders, found {len(anomalies)}"
        )

    if not (
        anomalies["payment_group"].eq("other_payment_methods").all()
        and anomalies["is_canceled"].all()
    ):
        raise ValueError(
            "Unexpected characteristics in not_defined payment records"
        )

    order_value["is_canceled"] = parse_boolean(
        order_value["is_canceled"], "is_canceled"
    )

    print("All five datasets passed validation.")

    # H1: Freight value and delivery outcome.
    late_freight = freight.loc[
        freight["is_late_delivery"], "total_freight_value"
    ]
    non_late_freight = freight.loc[
        ~freight["is_late_delivery"], "total_freight_value"
    ]

    h1 = distribution_test(
        "H1",
        "Freight value: late vs non-late deliveries",
        late_freight,
        non_late_freight,
        rng,
        "late_delivery",
        "non_late_delivery",
    )

    # H2: Seller count and late delivery.
    single = seller[seller["seller_group"] == "single_seller"]
    multiple = seller[seller["seller_group"] == "multiple_sellers"]

    h2 = binary_comparison(
        "H2",
        "Late delivery: multiple-seller vs single-seller orders",
        "multiple_sellers",
        int(multiple["is_late_delivery"].sum()),
        len(multiple),
        "single_seller",
        int(single["is_late_delivery"].sum()),
        len(single),
    )

    # H2 robustness: two-sided Fisher exact test.
    h2_contingency_table = np.array([
        [
            int(multiple["is_late_delivery"].sum()),
            len(multiple) - int(multiple["is_late_delivery"].sum()),
        ],
        [
            int(single["is_late_delivery"].sum()),
            len(single) - int(single["is_late_delivery"].sum()),
        ],
    ])

    h2_fisher = fisher_exact(
        h2_contingency_table,
        alternative="two-sided",
    )

    h2_fisher_summary = {
        "group_a": "multiple_sellers",
        "group_a_late": int(h2_contingency_table[0, 0]),
        "group_a_not_late": int(h2_contingency_table[0, 1]),
        "group_b": "single_seller",
        "group_b_late": int(h2_contingency_table[1, 0]),
        "group_b_not_late": int(h2_contingency_table[1, 1]),
        "fisher_odds_ratio": float(h2_fisher.statistic),
        "fisher_p_value": float(h2_fisher.pvalue),
        "minimum_expected_cell_count": float(
            np.outer(
                h2_contingency_table.sum(axis=1),
                h2_contingency_table.sum(axis=0),
            ).min() / h2_contingency_table.sum()
        ),
    }

    pd.DataFrame([h2_fisher_summary]).to_csv(
        RESULTS_DIR / "h2_fisher_sensitivity_results.csv",
        index=False,
    )

    # H3: Voucher-only payment and cancellation.
    voucher = payment[payment["payment_group"] == "voucher_only"]
    other_payment = payment[
        payment["payment_group"] == "other_payment_methods"
    ]

    h3 = binary_comparison(
        "H3",
        "Cancellation: voucher-only vs other payment methods",
        "voucher_only",
        int(voucher["is_canceled"].sum()),
        len(voucher),
        "other_payment_methods",
        int(other_payment["is_canceled"].sum()),
        len(other_payment),
    )

    # H3 sensitivity: exclude orders containing not_defined payment types.
    defined_payments = payment_sensitivity[
        ~payment_sensitivity["has_not_defined"]
    ]
    sensitivity_voucher = defined_payments[
        defined_payments["payment_group"] == "voucher_only"
    ]
    sensitivity_other = defined_payments[
        defined_payments["payment_group"] == "other_payment_methods"
    ]

    h3_sensitivity = binary_comparison(
        "H3_sensitivity",
        "Cancellation: voucher-only vs defined payment methods",
        "voucher_only",
        int(sensitivity_voucher["is_canceled"].sum()),
        len(sensitivity_voucher),
        "other_defined_payment_methods",
        int(sensitivity_other["is_canceled"].sum()),
        len(sensitivity_other),
    )

    pd.DataFrame([h3_sensitivity]).to_csv(
        RESULTS_DIR / "h3_payment_sensitivity_results.csv",
        index=False,
    )

    # H4: Order value and cancellation; explicitly exploratory.
    canceled_values = order_value.loc[
        order_value["is_canceled"], "total_order_value"
    ]
    non_canceled_values = order_value.loc[
        ~order_value["is_canceled"], "total_order_value"
    ]

    h4 = distribution_test(
        "H4",
        "Order value: canceled vs non-canceled orders (exploratory)",
        canceled_values,
        non_canceled_values,
        rng,
        "canceled",
        "non_canceled",
    )

    results = pd.DataFrame([h1, h2, h3, h4])

    # Holm correction applies to the three predeclared primary hypotheses.
    primary_mask = results["hypothesis"].isin(["H1", "H2", "H3"])
    adjusted = multipletests(
        results.loc[primary_mask, "p_value"].to_numpy(),
        alpha=ALPHA,
        method="holm",
    )

    results["p_value_holm"] = np.nan
    results.loc[primary_mask, "p_value_holm"] = adjusted[1]

    results["significant_raw_005"] = results["p_value"] < ALPHA
    results["significant_holm_005"] = (
        results["p_value_holm"] < ALPHA
    )

    results.to_csv(
        RESULTS_DIR / "statistical_test_results.csv",
        index=False,
    )

    # Descriptive summary.
    descriptive = pd.DataFrame([
        {
            "dataset": "freight_delivery",
            "rows": len(freight),
            "late_or_canceled": int(
                freight["is_late_delivery"].sum()
            ),
        },
        {
            "dataset": "seller_delivery",
            "rows": len(seller),
            "late_or_canceled": int(
                seller["is_late_delivery"].sum()
            ),
        },
        {
            "dataset": "payment_cancellation",
            "rows": len(payment),
            "late_or_canceled": int(payment["is_canceled"].sum()),
        },
        {
            "dataset": "order_value_cancellation",
            "rows": len(order_value),
            "late_or_canceled": int(
                order_value["is_canceled"].sum()
            ),
        },
    ])

    descriptive.to_csv(
        RESULTS_DIR / "dataset_summary.csv",
        index=False,
    )

    # Human-readable report.
    report = [
        "# RetailIQ — Batch 12 Statistical Investigation",
        "",
        "## Methodology",
        "",
        "- Two-sided tests with alpha = 0.05.",
        "- Mann–Whitney U for distribution comparisons.",
        "- Two-proportion z-tests for binary outcomes.",
        "- Risk-difference and odds-ratio 95% confidence intervals.",
        "- Bootstrap percentile 95% CIs for median differences.",
        "- DeLong-style asymptotic 95% CIs for Cliff's delta.",
        f"- Bootstrap repetitions: {BOOTSTRAP_REPLICATES}.",
        f"- Random seed: {RANDOM_SEED}.",
        "- Holm correction applied to primary hypotheses H1–H3.",
        "- H4 is exploratory and is not included in the Holm family.",
        "",
        "## Results",
        "",
    ]

    for _, row in results.iterrows():
        report.extend([
            f"### {row['hypothesis']}: {row['comparison']}",
            "",
            f"- Test: {row['test']}",
            f"- Statistic: {row['statistic']:.6g}",
            f"- Raw p-value: {row['p_value']:.6g}",
            f"- Holm-adjusted p-value: "
            f"{row['p_value_holm']:.6g}"
            if pd.notna(row["p_value_holm"])
            else "- Holm-adjusted p-value: not applicable (exploratory)",
            "",
        ])

        if row["test"] == "Mann-Whitney U":
            report.extend([
                f"- Group A: n={row['n_a']}, "
                f"median={row['median_a']:.4f}, "
                f"mean={row['mean_a']:.4f}",
                f"- Group B: n={row['n_b']}, "
                f"median={row['median_b']:.4f}, "
                f"mean={row['mean_b']:.4f}",
                f"- Median difference (A - B): "
                f"{row['median_difference_a_minus_b']:.4f}",
                f"- Median difference 95% CI: "
                f"[{row['median_difference_ci_95_low']:.4f}, "
                f"{row['median_difference_ci_95_high']:.4f}]",
                f"- Cliff's delta: {row['cliffs_delta']:.6f}",
                f"- Cliff's delta 95% CI: "
                f"[{row['cliffs_delta_ci_95_low']:.6f}, "
                f"{row['cliffs_delta_ci_95_high']:.6f}]",
            ])
        else:
            report.extend([
                f"- Group A: {row['group_a']}, "
                f"{row['events_a']}/{row['n_a']} "
                f"({row['rate_a']:.4%})",
                f"- Group B: {row['group_b']}, "
                f"{row['events_b']}/{row['n_b']} "
                f"({row['rate_b']:.4%})",
                f"- Risk difference (A - B): "
                f"{row['risk_difference_a_minus_b']:.4%}",
                f"- Risk difference 95% CI: "
                f"[{row['risk_difference_ci_95_low']:.4%}, "
                f"{row['risk_difference_ci_95_high']:.4%}]",
                f"- Odds ratio (A vs B): {row['odds_ratio_a_vs_b']:.4f}",
                f"- Odds ratio 95% CI: "
                f"[{row['odds_ratio_ci_95_low']:.4f}, "
                f"{row['odds_ratio_ci_95_high']:.4f}]",
                f"- Minimum expected cell count: "
                f"{row['minimum_expected_cell_count']:.2f}",
            ])

        report.append("")

    report.extend([
        "## H2 Fisher exact sensitivity check",
        "",
        "A two-sided Fisher exact test was applied to the H2",
        "seller-count contingency table as a supplementary",
        "robustness check.",
        "",
        f"- Fisher exact odds ratio: "
        f"{h2_fisher_summary['fisher_odds_ratio']:.6f}.",
        f"- Fisher exact two-sided p-value: "
        f"{h2_fisher_summary['fisher_p_value']:.6g}.",
        f"- Minimum expected cell count: "
        f"{h2_fisher_summary['minimum_expected_cell_count']:.2f}.",
        "",
        "The exact test supports the same conclusion as the",
        "primary two-proportion z-test. It is not an additional",
        "hypothesis and is not included in the Holm correction.",
        "This remains an observational association, not a causal effect.",
        "",
        "## H3 sensitivity analysis",
        "",
        "The primary H3 comparison includes three orders whose payment",
        "records contain the not_defined payment type. A sensitivity",
        "comparison excludes those three orders to check whether they",
        "materially affect the result.",
        "",
        f"- Excluded not_defined orders: {len(anomalies)}.",
        f"- Voucher-only: {h3_sensitivity['events_a']}/"
        f"{h3_sensitivity['n_a']} "
        f"({h3_sensitivity['rate_a']:.4%}).",
        f"- Other defined methods: {h3_sensitivity['events_b']}/"
        f"{h3_sensitivity['n_b']} "
        f"({h3_sensitivity['rate_b']:.4%}).",
        f"- Risk difference: "
        f"{h3_sensitivity['risk_difference_a_minus_b']:.4%}.",
        f"- Risk-difference 95% CI: "
        f"[{h3_sensitivity['risk_difference_ci_95_low']:.4%}, "
        f"{h3_sensitivity['risk_difference_ci_95_high']:.4%}].",
        f"- Odds ratio: {h3_sensitivity['odds_ratio_a_vs_b']:.4f}.",
        f"- Odds-ratio 95% CI: "
        f"[{h3_sensitivity['odds_ratio_ci_95_low']:.4f}, "
        f"{h3_sensitivity['odds_ratio_ci_95_high']:.4f}].",
        f"- Two-sided p-value: {h3_sensitivity['p_value']:.6g}.",
        "",
        "This is a robustness check of H3, not an additional primary",
        "hypothesis. It is not included in the H1-H3 Holm correction.",
        "The comparison remains observational and does not establish",
        "that payment method causes cancellation.",
        "",
        "## Interpretation limitations",
        "",
        "- These are observational associations, not causal effects.",
        "- The Mann–Whitney test compares distributions, not means.",
        "- Cliff's delta ranges from -1 to +1; zero indicates no",
        "  distributional dominance. Positive values favour Group A.",
        "- Cliff's delta confidence intervals use a DeLong-style",
        "  asymptotic variance estimate with half credit for ties.",
        "- H4 uses only orders with observed order values; missingness is",
        "  disproportionately concentrated among canceled orders.",
        "- The bootstrap intervals are percentile intervals and depend",
        "  on the observed sample and resampling assumptions.",
        "- Statistical significance does not establish business importance.",
        "- The tests do not adjust for confounding variables.",
        "- Some customers placed multiple orders. Within-customer",
        "  dependence is not modeled or cluster-adjusted.",
        "- Expected cell counts are checked automatically for the",
        "  binary comparisons; each must be at least five.",
        "",
    ])

    (RESULTS_DIR / "statistical_findings.md").write_text(
        "\n".join(report),
        encoding="utf-8",
    )

    print("\n===== STATISTICAL TEST SUMMARY =====")
    print(
        results[
            [
                "hypothesis",
                "test",
                "statistic",
                "p_value",
                "p_value_holm",
                "significant_holm_005",
            ]
        ].to_string(index=False)
    )

    print("\n===== OUTPUT FILES =====")
    for path in sorted(RESULTS_DIR.iterdir()):
        print(path, f"({path.stat().st_size:,} bytes)")

    print("\nAnalysis completed.")


if __name__ == "__main__":
    main()