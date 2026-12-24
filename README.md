# Weighted Polygon Averaging: Spectral Dynamics and Limiting Geometry

**William M. Huttner** — M.A. thesis in Mathematics, San Francisco State University, December 2026

📄 **[Read the thesis (accessible, tagged PDF)](thesis-accessible.pdf)** · [Untagged PDF](thesis.pdf)

This repository holds the LaTeX source of the thesis together with the Wolfram Language notebooks, packages, data files, scripts, generated figures and generated tables used for its computational parts.

## Abstract

Take a closed polygon with n vertices, possibly self-intersecting, and repeatedly replace every vertex by the point a fixed fraction 0 < α < 1 of the way to the next vertex. The polygon shrinks toward its centroid, but after rescaling, typical polygons untangle, become convex, and their vertices approach an ellipse. This thesis explains this behavior and bounds how long it takes.

The averaging operator A_α is circulant, so it is diagonalized by the discrete Fourier basis. Its nonconstant modes decay at rates ordered by frequency, and the logarithmic spectral gap between the two slowest frequencies is γ_n(α) = 6π²α(1 − α)/n² + O(n⁻⁴). The slowest pair of modes describes real-linear images of the regular n-gon, whose vertices lie on an ellipse, a circle, or a line segment. When that curve is a nondegenerate ellipse or circle, a time-dependent normalization converges exponentially to a fixed polygon.

These spectral facts yield deterministic results. Strict convexity and strict radial convexity, once reached, are never lost. Whenever the two first-harmonic coefficients have different moduli, polygons eventually become strictly convex and strictly radially convex, with explicit bounds on when, and a computable mode-weighted certificate guarantees both properties from a given step onward. For random polygons with independent half-normal vertex radii and uniform directions, the expected time until both properties hold is at most 16n²/[α(1 − α)] for all n ≥ 4.

Numerical computations agree closely with the spectral-gap expansion, and Monte Carlo sample means of the waiting times are well described by quadratic fits in n with coefficients approximately proportional to 1/[α(1 − α)]. Matching lower bounds and limiting constants remain open.

## Repository contents

| Path | Contents |
| --- | --- |
| `thesis-accessible.pdf` | The thesis, tagged for screen readers (headings, tables, figure and formula alt text) |
| `thesis.pdf` | The same thesis as built directly by pdfLaTeX (untagged) |
| `thesis.tex`, `introduction.tex`, `chap1.tex` … `chap5.tex`, `appendix.tex` | LaTeX source (uses the university's `sfsuthesis.cls`) |
| `probabilistic-convexification/` | LaTeX fragments for the probabilistic results, with `verification.py` and its recorded results (see its own README) |
| `notebooks/` | 22 Wolfram Language notebooks: `theory/`, `simulations/`, `analysis/`, `appendix-diagnostics/` |
| `packages/` | Shared Wolfram Language code loaded by the notebooks |
| `data/` | Monte Carlo summaries and other CSV inputs and outputs |
| `figures/`, `tables/` | Generated figures (PDF, pgfplots data) and LaTeX tables used by the thesis |
| `scripts/` | Python scripts for figures and PDF post-processing |

Appendix D of the thesis maps every numerical result to the notebook or script and the data files that produce it.

## Building the thesis

The thesis uses pdfLaTeX and Biber. From the repository root:

```sh
pdflatex thesis.tex
biber thesis
pdflatex thesis.tex
pdflatex thesis.tex
```

or, equivalently, `latexmk -pdf thesis.tex`. The verified PDF from this source tree is 146 pages.

## Reproducing the computations

The notebooks are portable: they do not depend on where the repository is placed, provided its directory structure is preserved. Each notebook loads `packages/ThesisInitialization.wl`, which locates the repository root and sets the paths to the `data`, `figures`, `tables` and `packages` directories. The two high-replication notebooks (`pilot-k16.nb` and `production-k4096.nb`) also load the code they share:

- `packages/HighReplicationCommon.wl` — seeding, polygon geometry and the convexity predicates
- `packages/HighReplicationVerification.wl` — OLS/WLS comparison and curvilinear-fit verification

### First test

1. Open Mathematica and open any notebook in `notebooks/`.
2. Choose **Evaluation → Quit Kernel → Local**, so the notebook runs in a fresh kernel.
3. Choose **Evaluation → Evaluate Notebook**.

The initialization cell should find the repository automatically; no path needs editing.

### How the notebooks depend on one another

The notebooks fall into four groups: independent theory notebooks; simulation notebooks that generate CSV data; analysis notebooks that read supplied CSV data; and second-stage analysis notebooks that read CSV files written by other analysis notebooks. Notebooks depend on one another only through CSV files; generated figures and tables are end products and are never read back as inputs.

**A. High-replication production pipeline**

```
notebooks/simulations/high-replication/production-k4096.nb
 └─ data/convexification-means-n4-24-k4096.csv
     ├─ notebooks/analysis/quadratic-fit-coefficients.nb
     │   └─ data/convexification-quadratic-fit-coefficients-n16-24.csv
     │       └─ notebooks/analysis/empirical-prefactor-analysis.nb
     ├─ notebooks/analysis/relative-deviation-diagnostics.nb
     ├─ notebooks/analysis/representative-quadratic-fits.nb
     ├─ notebooks/appendix-diagnostics/normalized-convexification-curves.nb
     ├─ notebooks/appendix-diagnostics/quadratic-fits-all-alpha.nb
     ├─ notebooks/appendix-diagnostics/regression-residuals.nb
     └─ notebooks/appendix-diagnostics/relative-deviation-diagnostics.nb
```

**B. Broad-range production pipeline**

```
notebooks/simulations/broad-range/broad-range-production.nb
 └─ data/quadratic-coefficients-by-alpha-n16-95-geometric-grid.csv
     └─ notebooks/analysis/broad-range-scaling-analysis.nb
```

**C. Lightweight pilot simulation**

```
notebooks/simulations/high-replication/pilot-k16.nb
 └─ data/convexification-means-n4-24-k16.csv
```

The k = 16 pilot output is not used by any later notebook; it is a quick, inexpensive test of the simulation machinery.

### Independent notebooks

These need no input files and can be run in any order:

- `notebooks/theory/fourier/fourier-basis.nb`, `circulant-operators.nb`
- `notebooks/theory/spectral/convexity-criteria.nb`, `convexification-dynamics.nb`, `spectral-gap.nb`, `uniform-spectral-gap-expansion-check.nb`
- `notebooks/theory/first-harmonic/canonical-pair-plane.nb`, `pair-aligned-dynamics.nb`, `ellipse-limit-sequence.nb`
- `notebooks/analysis/spectral-gap-verification.nb`, which writes `figures/spectral-gap-leading-order.dat` and `figures/spectral-gap-residuals.dat`, read by pgfplots for Figures 4.1 and 4.2

The ellipse figures used in the thesis (`figures/ellipse-limit-sequence.pdf`, `figures/ellipse-limit-irregular-sequence.pdf`) and `ellipse-verification.json` are produced by `notebooks/theory/first-harmonic/regenerate-ellipse-figures.py`.

### Python script for Figures 4.3 and 4.4

The two Chapter 4 relative-deviation figures are drawn with Matplotlib from `data/convexification-means-n4-24-k4096.csv`:

```sh
python3 scripts/relative-deviation-figures.py
```

`notebooks/analysis/relative-deviation-diagnostics.nb` computes the same deviations but exports no files.

### Suggested review order

1. **Initialization** — open any notebook in a fresh kernel and confirm the repository is found.
2. **Theory notebooks** — run several; they need no input files.
3. **`spectral-gap-verification.nb`** — tests symbolic and numerical computation and figure-data generation.
4. **`pilot-k16.nb`** — the recommended end-to-end test of the simulation code; it regenerates `data/convexification-means-n4-24-k16.csv`.
5. **The k = 4096 analysis notebooks** — the supplied `data/convexification-means-n4-24-k4096.csv` lets the seven notebooks listed under pipeline A run in any order without the production simulation.
6. **Second-stage analysis** — run `quadratic-fit-coefficients.nb`, then `empirical-prefactor-analysis.nb`, which produces the coefficient regressions and empirical spectral prefactors.
7. **Broad-range analysis** — the supplied `data/quadratic-coefficients-by-alpha-n16-95-geometric-grid.csv` lets `broad-range-scaling-analysis.nb` run without the broad-range simulation.

### Production simulations

The two expensive calculations, `production-k4096.nb` and `broad-range-production.nb`, generate the production CSV files that the analysis notebooks read. They are not needed to check the analysis, since their outputs are included, but they can be rerun to reproduce the full Monte Carlo chain.

Both support a configuration field `"RunMode"`:

- `"Resume"` (default) loads a compatible checkpoint when one exists, reuses completed α values, and simulates only the missing ones. A checkpoint is written after each completed α value, so an interrupted run can continue.
- `"Fresh"` ignores any checkpoint and recomputes everything, for a complete audit of the Monte Carlo calculation.

`"CheckpointFile"` and `"RunMode"` are excluded from the checkpoint-compatibility comparison, so moving the repository or switching modes does not invalidate a checkpoint. At the end of each run the notebooks report how many α values were loaded, how many were computed, and how many trajectories were simulated; a fast Resume run with a complete checkpoint reports zero newly simulated trajectories.

The pilot notebook uses a much smaller replication count and is only a reproducibility test; the production notebook performs the high-replication calculation used for the thesis results.
