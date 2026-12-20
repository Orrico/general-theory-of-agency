# AGENTS.md

Rules for agents working in this repository. People start at `README.md`; the
architecture and the decisions in force are in `DESIGN.md`; pending work is in
`BACKLOG.md`; history is in `CHANGELOG.md`.

## Project
A pre-publication research program: a general theory of agency, its Lean 4
formalization, and the simulations that test it. The paper is published only
at `v1.0.0`.

## Authority
- `DESIGN.md` defines the theory's core: definitions, algorithm, decision
  tree, data inventory. Code, specification and manuscript follow it; a change
  to a definition, the tree or an invariant is made in `DESIGN.md` first.
- The artifacts of `v0.6.0` (`lean/GTA/Core.lean`,
  `benchmarks/gta_benchmarks_v6_v10.py`, `spec/`, `paper/manuscript_v0.6.md`)
  predate `DESIGN.md` and do not implement it. Do not extend them as if they
  conformed; `BACKLOG.md` lists their replacement.

## Critical zones
- **The decision tree** (`DESIGN.md` §4) is a truth table whose rows partition
  the test outcomes. The Lean model is its single source and exports the
  enumerated table; the Python implementation is tested against that table.
  Never encode the tree a second time by hand.
- **Claims.** A statement in the README, the manuscript or the changelog that
  something is proven, executed or measured needs the command that shows it,
  run at the current commit. "Proven" requires the theorem to be in the library
  `GTAClosure` and `lake build GTAClosure` to pass with no `sorry`; "executed" requires the script in the repository and its seed.

## Verification
| Check | Command | Notes |
|---|---|---|
| Lean build of the core | `cd lean && lake build GTAClosure` | Must pass, with no `declaration uses 'sorry'` warning: the exit code is 0 even with one |
| Lean build, default | `cd lean && lake build` | Builds the superseded `v0.6` file alone. Toolchain pinned in `lean/lean-toolchain` (`v4.12.0`); build output goes to `lean/.lake/` (ignored). Fails today at `lean/GTA/Core.lean:660` |
| Benchmarks smoke | `python3 benchmarks/gta_benchmarks_v6_v10.py --all --episodes 20 --seed 42 --dod-out benchmarks/results/ci_smoke.json` | What CI runs, with Python 3.11; `*_smoke.json` is ignored |
| Benchmarks full | `python3 benchmarks/gta_benchmarks_v6_v10.py --all --episodes 300 --seed 42 --dod-out <path>` | Write exploratory output outside `benchmarks/results/` unless the result is meant to be committed |

On a host without `python3` or `elan` on the path (NixOS), wrap the command:
`nix shell nixpkgs#python311 -c python3 …` and `nix shell nixpkgs#elan -c lake build GTAClosure`.

## Conventions
- **Language:** all repository content is in English — code, comments,
  specification, manuscript, commit messages.
- **Commits:** Conventional Commits (`feat:`, `fix:`, `docs:`, `refactor:`, …).
- **Dependencies:** allowed wherever they help the project or speed up its tests
  and experiments (NumPy, for example). Say next to the code which ones it needs
  and the versions that produced a committed result.
- **Simulation data:** episode outcomes in flat per-condition arrays; full
  trajectories only as a debugging sample. Intervened and baseline conditions
  run on the same random numbers. A sign is reported with its confidence
  interval and the resolution `ε` (`DESIGN.md` §2).
- **Licenses:** code (`benchmarks/`, `experiments/`, `lean/`, `.github/`) is MIT; specification
  and manuscript (`spec/`, `paper/`) are CC-BY-4.0.

## Pitfalls
- CI only checks that the benchmark script does not crash: it asserts no
  result and does not build Lean. A green CI says nothing about the theory.
- At 20 episodes per condition the v10 parasitism classification flips to
  "Other" in about half of the seeds; small runs are not evidence.
- The v6–v10 suite hard-codes several of its outcomes (the `do(mu_hat)` probe,
  the SCC flags, the v8 phase script, the v9 plastic policy, the v10 isolated
  replication count). Its tables are not measurements.
- `max(set(...))` in v8 breaks ties by set order, which depends on
  `PYTHONHASHSEED`.
- The v1–v5 baseline scripts are not in the repository; the numbers reported
  for them cannot be reproduced from it.
