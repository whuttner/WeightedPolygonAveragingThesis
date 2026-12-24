Integrated probability and convexification analysis -- November 1, 2026

THESIS STRUCTURE
Chapter 2 inputs geometric-certificate.tex: deterministic mode-weighted
certificate, smooth-curve-to-polygon proof, dimension-dependent radii.
Chapter 4 inputs expected-bound.tex: raw ensemble, exact waiting times,
expected upper-bound theorem, spectral smoothing and expectation proof.
The probability appendix inputs probability-proofs.tex: Gaussian
conditioning, matrix Chernoff, small-ball estimates, logarithmic moment,
and separately reported certificate-verification samples.
The existing standalone probabilistic-convexification.tex is retained.

BUILD
Compile ../thesis.tex from the thesis root with latexmk -pdf (biber).
The integrated fragments are inputs, not standalone LaTeX documents.
Compile the standalone note from this directory if needed.

CHECKS
verification.py and verification.json retain the supplement's independent
certificate checks. Run python3 verification.py with NumPy installed.
These are not the original Wolfram SC/SRC Monte Carlo data and are not
pooled with those measurements. They are implementation checks, not proofs.
The theorem concerns exact criteria for the half-normal radial,
uniform-angle ensemble. Matching lower bounds, asymptotic equivalents,
limiting prefactors and fixed numerical tolerance guarantees remain open.
