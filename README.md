# General Theory of Agency (GTA) — `v0.7` (Pre-Publication Research Program)

**Author:** Jonas Orrico (Independent Researcher)  
**Current version:** `v0.7.0` — measured-closure core (design)  
**Publication gate:** the paper is submitted only at **`v1.0.0`**, once the core
is implemented, formally verified and tested on a reference set of systems.

---

## What GTA is

GTA is a substrate-neutral theory of agency. It answers two questions about
any system — a cell, a flame, a thermostat, an LLM with tools, a
self-sustaining software process, a collective — without appeal to
consciousness, metabolism or human intentions:

1. **Is it an agent?** Does it maintain itself, and does it regulate its own
   persistence?
2. **Of which kind?** Is its normativity its own (intrinsic) or imposed from
   outside (extrinsic), and does it act reactively or by anticipating the
   consequences of its actions?

GTA answers them with a short algorithm run on an intervenable causal model
of the system and its environment. Every step is an intervention, so the
verdict is a function of the model and the environments it lives in, not of
choices made by whoever applies the theory:

- **Closure.** Knock out each constraint of the system and measure which
  others lose their maintenance. The sets of constraints that maintain and
  produce one another are the system's organizations; an agent is the fixed
  point of its own maintenance, and its boundary is computed, not drawn.
- **Regulation.** A regulator is a set of signals, carried by constraints of the
  system, whose dependence on their input compensates perturbations —
  second-order control, not mere feedback.
- **Scrambling.** Cut the regulator's dependence on its input while keeping
  its output statistics. If the organization then persists less, the
  regulation serves the system's own persistence.

The outcomes fall in one truth table:

| Regime | What it is | Examples |
|---|---|---|
| transient | does not persist | a fluctuation |
| **1** passive | persists without flows | a rock, an isolated virion |
| **2** dissipative | sustained by flows, no regulator | a flame, a hurricane |
| **3A / 3B** | regulates, no closure of its own (extrinsic) | a thermostat / an LLM with a harness |
| **4₀** | closure without adaptive regulation | a minimal protocell |
| **4A / 4B** | closure and regulation that sustains it (intrinsic) | a bacterium / a self-sustaining planner |

`A` and `B` separate reactive control from anticipation: selection of actions
through predictions of their consequences. Operational phases (active, latent,
extinct), latency that needs no host, hijacking of a host (a virus),
couplings between agents (mutualism, parasitism, commensalism) and composite
agency follow from the same two operations. A verdict is relative to a
distribution of environments and comes with its confidence interval; where
the test cannot decide, the answer is `UNDETERMINED`.

The full definitions, the algorithm, the data model and the decisions behind
them are in [`DESIGN.md`](DESIGN.md).

---

## Status

`v0.7` defines the core; its implementation is pending.

- The design is in `DESIGN.md`; the work to implement it is in
  [`BACKLOG.md`](BACKLOG.md).
- The `v0.6` artifacts still in the repository (`lean/GTA/Core.lean`,
  `benchmarks/gta_benchmarks_v6_v10.py`, `spec/`, `paper/manuscript_v0.6.md`)
  predate this design and are superseded by it. They have known defects: the
  Lean build fails at Theorem 11, several benchmark outcomes are hard-coded
  rather than measured, and the v1–v5 results they cite cannot be reproduced
  from the repository.

---

## Repository layout

```text
general-theory-of-agency/
├── README.md                     # This file
├── DESIGN.md                     # The theory's core: definitions, algorithm, decisions
├── BACKLOG.md                    # Pending work by priority
├── CHANGELOG.md                  # What changed, when and why
├── AGENTS.md                     # Rules and verification commands for coding agents
├── CITATION.cff
├── LICENSE
├── .github/workflows/ci.yml      # Smoke run of the v0.6 benchmarks
├── paper/
│   ├── manuscript_v0.6.md        # v0.6 working draft (superseded)
│   └── references.bib
├── spec/                         # v0.6 literature matrix and benchmark notes (superseded)
├── lean/                         # Lean 4 project (v0.6 formalization, superseded)
│   ├── lakefile.lean
│   ├── lean-toolchain
│   └── GTA/Core.lean
├── experiments/                  # Exploratory simulations behind design changes, one folder each
└── benchmarks/
    ├── gta_benchmarks_v6_v10.py  # v0.6 simulation suite (superseded)
    ├── v1_v5_baseline/README.md  # Placeholder for the v1–v5 scripts
    └── results/                  # Output directory for JSON results
```

---

## Running the v0.6 artifacts

They are kept for reference until the core replaces them.

```bash
# Benchmarks (Python 3.10+, standard library only)
python3 benchmarks/gta_benchmarks_v6_v10.py --all --episodes 300 --seed 42 --dod-out benchmarks/results/dod_v0_6.json

# Lean 4 (requires elan; toolchain pinned in lean/lean-toolchain) — currently fails at Theorem 11
cd lean && lake build
```

---

## Roadmap to `v1.0`

- [x] **`v0.6`:** first formal core, Lean 4 sketch and v6–v10 benchmark suite.
- [x] **`v0.7` (current):** measured-closure core designed (`DESIGN.md`);
  v0.6 defects identified.
- [ ] **`v0.8`:** core implemented — Lean (graphs, decision tree, coarse-graining
  and composition theorems) and Python (knock-outs, regulator test,
  scrambling, anticipation) — with a pilot and a reference set of systems
  whose verdicts are known.
- [ ] **`v0.9`:** manuscript rewritten on the core, external feedback,
  reproducibility audit.
- [ ] **`v1.0`:** paper publication / arXiv preprint.

---

## License

- **Code** (`benchmarks/`, `experiments/`, `lean/`, `.github/`): [MIT License](LICENSE)
- **Specification and manuscript** (`spec/`, `paper/`):
  [CC-BY-4.0](https://creativecommons.org/licenses/by/4.0/)

If you reference this work, see [`CITATION.cff`](CITATION.cff).
