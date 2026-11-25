# Changelog

All notable changes to the **General Theory of Agency (GTA)** research program are documented here.
Versioning follows a pre-publication `0.x` scheme: the formal paper will only be published at **`v1.0.0`** once experimental validation is mature.

## [0.6.0] - 2026-11-25
### Re-versioning & Hardened Formal Core
- **Re-versioned** internal drafts (formerly numbered `v1.0`–`v1.6` / draft `v2.0`) to **`v0.6.0`** to reflect pre-publication status ahead of full experimental maturity (`v1.0.0`).
- **Formal Core:** Consolidated Constraint-Closure Tuple `F_t = <P_t, C_t, G_t>`, endogenous interventional sensitivity `do(mu_hat_t)`, non-degenerate formative envelope `E_A`, substrate-asymmetric latency (`4A/4B-Latent` vs. `4B-Latent[hosted]` vs. isolated virions), inter-regime organizational hijacking (`Regime 1 ↪ Regime 4`), and orthogonal Level 2 alignment.
- **Lean 4 (`lean/GTA/Core.lean`):** Updated namespace to `GTA_Core_v0_6` with 12 zero-sorry structural theorems and concrete witnesses.
- **Benchmarks (`benchmarks/gta_benchmarks_v6_v10.py`):** Cleaned, executable zero-dependency Python 3.10+ suite aligned to `v0.6` with Section 9 DOD JSON export (`dod_v0_6.json`).
- **Repository:** Initialized GitHub-ready structure with CI workflow, `CITATION.cff`, dual license, and BibTeX references (`paper/references.bib`).
