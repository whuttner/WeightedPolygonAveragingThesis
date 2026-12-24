#!/usr/bin/env python3
"""Regenerate Figures 4.4 and 4.5 (Chapter 4): relative deviations of the
normalized SRC and SC sample means from their fitted quadratic coefficients.

Input:   data/convexification-means-n4-24-k4096.csv
Outputs: figures/convexification-relative-deviation-src.pdf  (Figure 4.4)
         figures/convexification-relative-deviation-sc.pdf   (Figure 4.5)

For each alpha the coefficient a_hat is the least-squares fit of
mean ~ a n^2 over 16 <= n <= 24, a_hat = sum n^2 m / sum n^4, and the plotted
deviation is 100 * (m / n^2 - a_hat) / a_hat for 4 <= n <= 24.  This is the
same fit used in notebooks/analysis/relative-deviation-diagnostics.nb and
tables/convexification-quadratic-fit-coefficients-n16-24.tex.

Run from the project root:  python3 scripts/relative-deviation-figures.py
Requires matplotlib (the published figures were made with version 3.10).
"""
import csv
from pathlib import Path

import matplotlib
matplotlib.use("pdf")
import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data" / "convexification-means-n4-24-k4096.csv"
FIGURES = ROOT / "figures"

ALPHAS = [0.15, 0.30, 0.50]
FIT_N = (16, 24)
BAND = 5.0  # percent
METRICS = {
    "src": ("AvgMsrcRetained", "SRC relative deviation (%)"),
    "sc": ("AvgMscRetained", "SC relative deviation (%)"),
}


def read_means(path):
    rows = {}
    with open(path, newline="") as handle:
        for row in csv.DictReader(handle):
            alpha = round(float(row["Alpha"]), 10)
            rows.setdefault(alpha, []).append(
                (int(round(float(row["N"]))),
                 float(row["AvgMsrcRetained"]),
                 float(row["AvgMscRetained"]))
            )
    return {alpha: sorted(values) for alpha, values in rows.items()}


def deviations(values, column):
    """Return (n list, percent deviations) for one alpha and metric."""
    index = {"AvgMsrcRetained": 1, "AvgMscRetained": 2}[column]
    fit = [(n, v[index]) for v in values for n in [v[0]]
           if FIT_N[0] <= n <= FIT_N[1]]
    a_hat = sum(n**2 * m for n, m in fit) / sum(n**4 for n, _ in fit)
    ns = [v[0] for v in values]
    return ns, [100.0 * (v[index] / v[0]**2 - a_hat) / a_hat for v in values]


def make_figure(means, column, ylabel, out_path):
    fig, ax = plt.subplots(figsize=(8.2, 5.4))
    for alpha in ALPHAS:
        ns, dev = deviations(means[round(alpha, 10)], column)
        ax.plot(ns, dev, marker="o", markersize=3, linewidth=1.5,
                label=rf"$\alpha = {alpha:.2f}$")
    for level in (BAND, -BAND):
        ax.axhline(level, color="C0", linestyle="--", linewidth=1)
    ax.axvline(FIT_N[0], color="C0", linestyle=":", linewidth=1)
    ax.set_xlim(4, 24)
    ax.set_xticks(range(4, 25, 4))
    ax.set_xlabel(r"$n$")
    ax.set_ylabel(ylabel)
    ax.grid(True, linewidth=0.4, alpha=0.4)
    ax.legend(loc="lower right")
    fig.tight_layout()
    # Trim the blank border so the caption sits a normal distance below.
    fig.savefig(out_path, bbox_inches="tight", pad_inches=0.03)
    plt.close(fig)
    print("Wrote", out_path.relative_to(ROOT))


def main():
    means = read_means(DATA)
    for key, (column, ylabel) in METRICS.items():
        make_figure(means, column, ylabel,
                    FIGURES / f"convexification-relative-deviation-{key}.pdf")


if __name__ == "__main__":
    main()
