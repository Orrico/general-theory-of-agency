# General Theory of Agency (GTA) — `v0.6` (Pre-Publication Research Program)

**Author:** Jonas Orrico (Independent Researcher)  
**Current Version:** `v0.6.0` (Hardened Formal Core — Active Experimental Phase)  
**Publication Gate:** The formal paper will only be submitted/published at **`v1.0.0`**, after the full simulation suite (`v1–v10` and extended multi-substrate experiments) is executed, stress-tested, and empirically matured.

---

## Overview

The **General Theory of Agency (GTA)** is a substrate-neutral, non-anthropomorphic foundational framework for defining, demarcating, and modeling agentive systems without presupposing biological metabolism, consciousness, sentience, or human intentionality.

### Three-Layer Architecture
1. **Level 1 — GTA Core:** Algebraic constitutive organization (`F_t = <P_t, C_t, G_t>` with strongly connected maintenance core `SCC_C(G_t)`), dynamic intrinsic viability (`Omega_self(t)`), endogenous interventional sensitivity (`do(mu_hat_t)`), dispositional viability gain (`Delta P_Omega > 0` against free substrate dynamics `pi_0`), active–latent operational phases (`phi_t`), and the orthogonal 2×2 taxonomy (**3A / 3B / 4A / 4B**).
2. **Level 2 — Control & Domain Specializations:** Anticipatory planning (`P`) and explicit cognitive valuation (`V`) under the Principle of Viable Selection (`A_adm`), applied orthogonally across extrinsic (**3B**) and intrinsic (**4B**) deliberative systems.
3. **Level 3 — Applied GTA:** Computational (Data-Oriented Design) and empirical implementations across autonomous software, AI, biology, and multi-scale collectives.

---

## Repository Structure

```text
general-theory-of-agency/
├── README.md
├── CHANGELOG.md
├── CITATION.cff
├── LICENSE
├── .gitignore
├── .github/workflows/ci.yml
├── paper/
│   ├── manuscript_v0.6.md          # Pre-publication working draft (target publication: v1.0)
│   └── references.bib              # 14 core literature references (2009–2026)
├── spec/
│   ├── Literature_Comparative_Matrix_v0.6.md
│   └── Simulation_Benchmarks_v0.6.md
├── lean/
│   ├── lakefile.lean
│   ├── lean-toolchain
│   └── GTA/Core.lean               # 12 zero-sorry structural theorems in pure Lean 4 (GTA_Core_v0_6)
└── benchmarks/
    ├── gta_benchmarks_v6_v10.py    # Executable Python 3.10+ suite (zero external dependencies)
    ├── v1_v5_baseline/README.md    # Drop-in directory for original v1–v5 scripts
    └── results/                    # Output directory for DOD JSON & Monte Carlo runs
```

---

## Quickstart

### 1. Run Simulation Benchmarks (`v6–v10`, Python 3.10+)
```bash
python3 benchmarks/gta_benchmarks_v6_v10.py --all --episodes 300 --seed 42 --dod-out benchmarks/results/dod_v0_6.json
```

Run individual modules:
```bash
python3 benchmarks/gta_benchmarks_v6_v10.py --v6 --v7 --episodes 100
```

### 2. Verify Lean 4 Formalization (`lean/GTA/Core.lean`)
Requires [Lean 4](https://leanprover.github.io/) (`elan` / `lake`):
```bash
cd lean
lake build
```
*(Or test directly with `lean lean/GTA/Core.lean` — zero Mathlib or external dependencies.)*

---

## Roadmap to `v1.0` (Paper Publication)

- [x] **`v0.6` (Current):** Hardened formal core (`F_t`, `do(mu_hat_t)`, latency asymmetry, inter-regime hijacking `1 ↪ 4`, 12 Lean 4 theorems, coded `v6–v10` benchmark suite).
- [ ] **`v0.7`:** Full Monte Carlo execution (`v6–v10`, multi-seed statistical confidence intervals, ablations) and integration of baseline `v1–v5` scripts.
- [ ] **`v0.8`:** Expanded experiments (LLM + harness vs. self-sustaining daemon `3B → 4B` transition, stress-perturbation sensitivity sweeps, multi-scale collectives).
- [ ] **`v0.9`:** External peer feedback, LaTeX camera-ready formatting, and reproducibility audit.
- [ ] **`v1.0`:** Formal paper publication / arXiv preprint release.

---

## License

- **Code** (`benchmarks/`, `lean/`): [MIT License](LICENSE)
- **Specification & Manuscript** (`spec/`, `paper/`): [CC-BY-4.0](https://creativecommons.org/licenses/by/4.0/)
