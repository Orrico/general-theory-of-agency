# Changelog

All notable changes to the **General Theory of Agency (GTA)** research program are documented here.
Versioning follows a pre-publication `0.x` scheme: the formal paper will only be published at **`v1.0.0`** once experimental validation is mature.

## [Unreleased]
### Design
- **Form of a model:** `M` is a finite set of stocks, processes and signals
  with declared reads (`DESIGN.md` §2). It replaces components with given
  timescales: constraints and their timescales are now computed from `M`.
  Persistence is holding at least one unit, and a knock-out holds a component
  at zero.
- **Timescales and horizon:** `Δt_fast` and `Δt_maint` are turnover times, a
  constraint is separated by a factor of at least 10, and `H` is measured by
  isolating the entity. It replaces the horizon given as an input. Persistence
  is defined for entities, with or without constraints.
- **Maintenance and organization:** a constraint that protects another, keeping
  its units from falling, now maintains it, and an organization is a maximal
  closed set, each member produced by a member. It replaces edges on production
  alone and organizations as strongly connected components. The coarse-graining
  theorems are restated for closed blocks.
- **Regulator:** a set of signals carried by constraints of the entity, other
  than the kinetics of a process, whose scrambling ends compensation. It replaces
  the decoupling clause, in which a knock-out changed every internal process by
  less than 10%, and the knock-out as the test of compensation. That clause
  rejected the regulators of internal processes and accepted the draft of a flame
  and a heater that is always on. Compensation now counts for variables inside
  the entity too.
- **Sign of the regulatory gain:** a positive gain stands even when nothing
  persists under scrambling, and a null or non-positive one needs room for a gain
  of `ε` to have appeared. It replaces the validity condition
  `0 < P(O persists | scr(M), E) < 1`.
- **Agent:** an entity with a regulator whose end or whose choice is its own,
  either intrinsic or instrumental. It replaces "an entity with an organization",
  which made an agent of a protocell that regulates nothing and contradicted the
  README. A system that maintains itself and anticipates in favour of something
  else, formerly Regime 4₀, is now an instrumental agent.
- **Names of the regimes:** letters for the properties present replace the
  numbers: 1 is `S`, 2 is `F`, 3A is `R`, 3B is `RA`, 4₀ is `O`, `O+R` or `O+RA`,
  4A is `OR` and 4B is `ORA`.

### Lean
- **`lean/GTA/Closure.lean`:** the maintenance graph, closed sets and organizations
  of `DESIGN.md` §2, with the composition theorems of its §8 and a witness for
  each condition of the definitions. `lake build GTAClosure` checks it, with no
  `sorry`; the default `lake build` still fails at the superseded `Core.lean`.
- **`lean/GTA/CoarseGraining.lean`:** the coarse-graining theorems of `DESIGN.md`
  §8, in the same library: contracting closed blocks creates no organization and
  keeps those that still have two nodes, and two examples in which contracting
  another block creates one.
- **Two statements of `DESIGN.md` §8 gained their conditions:** refinement holds for
  a node with a production loop, and composition for a graph that contains the
  edges of both systems.

### Experiments
- **`experiments/2026-12-19-regulator-and-gain/`:** the exploratory simulations
  behind the last two changes, with their scripts, results and limits.

### Corrected
- **Claims of the `v0.6` artifacts:** `paper/manuscript_v0.6.md`,
  `spec/Simulation_Benchmarks_v0.6.md` and the header of `lean/GTA/Core.lean`
  no longer claim 12 zero-sorry theorems: `lake build` fails at Theorem 11, and
  Theorem 12 and `baselineCollective_survives_100pct_turnover` depend on it.
  The v1–v5 results are stated as reported and not reproducible from the
  repository, which does not hold their scripts.

## [0.7.0] - 2026-11-25
### Redesign of the formal core
- **`DESIGN.md`:** new core of the theory. A model is classified by measured
  closure (strongly connected components of a knock-out maintenance graph), a
  measured regulator (fast-timescale decoupling and compensation under
  perturbation) and scrambling of the regulator, relative to a distribution of
  environments. It replaces the modeller-chosen baseline policy, viability
  margin and formative envelope of `v0.6.0`, which let the modeller decide the
  verdict. The decision tree is a truth table; anticipation is selection
  through output-indexed predictions; signs are decided at the resolution of
  the experiment.
- **`AGENTS.md` and `BACKLOG.md`:** added. The backlog records the defects
  found in the `v0.6.0` artifacts: the Lean build fails at Theorem 11, several
  benchmark outcomes are hard-coded, and the v1–v5 results are not
  reproducible from the repository.
- **Correction:** the `0.6.0` entry below claims 12 zero-sorry theorems. The
  Lean build fails at Theorem 11, so that claim did not hold.
- **`README.md`:** rewritten around the `v0.7` core, with the status of the
  superseded `v0.6` artifacts and a new roadmap (`v0.8` implements the core).
- **Version:** `0.7.0` in `CITATION.cff` and `lean/lakefile.lean`.

## [0.6.0] - 2026-11-25
### Re-versioning & Hardened Formal Core
- **Re-versioned** internal drafts (formerly numbered `v1.0`–`v1.6` / draft `v2.0`) to **`v0.6.0`** to reflect pre-publication status ahead of full experimental maturity (`v1.0.0`).
- **Formal Core:** Consolidated Constraint-Closure Tuple `F_t = <P_t, C_t, G_t>`, endogenous interventional sensitivity `do(mu_hat_t)`, non-degenerate formative envelope `E_A`, substrate-asymmetric latency (`4A/4B-Latent` vs. `4B-Latent[hosted]` vs. isolated virions), inter-regime organizational hijacking (`Regime 1 ↪ Regime 4`), and orthogonal Level 2 alignment.
- **Lean 4 (`lean/GTA/Core.lean`):** Updated namespace to `GTA_Core_v0_6` with 12 zero-sorry structural theorems and concrete witnesses.
- **Benchmarks (`benchmarks/gta_benchmarks_v6_v10.py`):** Cleaned, executable zero-dependency Python 3.10+ suite aligned to `v0.6` with Section 9 DOD JSON export (`dod_v0_6.json`).
- **Repository:** Initialized GitHub-ready structure with CI workflow, `CITATION.cff`, dual license, and BibTeX references (`paper/references.bib`).
