# Backlog

Pending work by priority. Finished items move to `CHANGELOG.md`. An item marked
**decision** waits on a design choice before it can be planned.

## P1 — Design decisions the implementation needs
- **decision:** which processes a regulator must leave unchanged. By the letter
  of `DESIGN.md` §2 a thermostat has no regulator, since its switch changes the
  heating at once (§10). Candidate: only the processes internal to `X`.
  Prerequisite of the regulator test and of the pilot on the thermostat.
- **decision:** whether a constraint that only protects another, slowing its
  loss without raising its production, maintains it (`DESIGN.md` §10).
  Prerequisite of the maintenance graph in Python and of the protocell in the
  reference set.
- **decision:** the finite family of perturbations and of acted-on variables
  that the compensation test ranges over, fixed by `(M, E, X)`. The
  definition says "under some perturbation" (`DESIGN.md` §2); without a finite
  family, the absence of a regulator can never be concluded.
- **decision:** the restriction on the regulator search (single components,
  minimal sets, a bounded size).
- **decision:** how output-indexed predictions are located in a distributed
  regulator.
- **decision:** the canonical scope of a model for a classification question
  (when an LLM is a constituent of a larger organization).
- **decision:** the outcome of an undecided test. The persistence, isolation
  and regulator tests are statistical, but enter the decision tree as yes or
  no; only the regulatory gain can be undecided (`DESIGN.md` §4). Prerequisite
  of the decision tree in Lean.
- **decision:** observer independence as invariance, to be recorded in
  `DESIGN.md` §1: a verdict holds only if it survives every admissible
  description of the same system. Which descriptions are admissible is open.
  Contracting a whole organization into one node removes it (`DESIGN.md` §8),
  so not every coarse-graining can be admissible.

## P1 — Core implementation
- Lean: finite graphs, strongly connected components and organizations
  (`≥ 2` constraints), with the decision tree as an enumerable truth table.
- Lean: the tree-soundness theorem (the rows partition the test outcomes).
- Lean: the coarse-graining theorems of `DESIGN.md` §8 (contraction of a
  strongly connected block, refinement, spurious closure under other
  contractions).
- Lean: the composition-monotonicity theorem.
- Lean: export of the enumerated tree table for the Python conformance test.
- Python: the model interface (stocks, processes, signals) and the
  simulator that writes `EpisodeOutcome` arrays on paired random numbers.
- Python: maintenance graph by knock-out on the maintenance rate.
- Python: the regulator test (fast-timescale decoupling and compensation
  under perturbation).
- Python: scrambling of the regulator and the sign of a gain at resolution
  `ε`.
- Python: the anticipation test by intervention on output-indexed predictions.
- Python: `Verdict` and `Diagnostic` JSON export.
- Python: conformance test of the decision tree against the Lean table.
- Pilot on two models (thermostat, chemotactic bacterium): measure the cost
  per step and the variance of paired differences, then fix the number of
  episodes and the length of the step in `DESIGN.md` §6.
- Reference set of about twelve minimal models, each with its expected
  verdict, as the acceptance suite of the core.

## P2 — Repository and manuscript
- Translate the Portuguese content to English: the comments of
  `lean/GTA/Core.lean` and `spec/Literature_Comparative_Matrix_v0.6.md`.
- Fix the DOI of Barandiaran et al. 2009 (the entry cites a Philosophical
  Explorations prefix for an Adaptive Behavior article).
- Verify the DOIs of Bruineberg et al. 2022 and Aubin 1991, and the arXiv
  entries 2512.06771, 2602.22519 and 2606.23122.
- Add the references the design rests on: Montévil & Mossio 2015, Moreno &
  Mossio 2015, Bich et al. 2016, Di Paolo 2005, Deacon 2011.
- CI: add a `lake build` job.
- CI: assert the verdicts of the reference set instead of only running the
  script.
- Declare both licenses (MIT and CC-BY-4.0) in `CITATION.cff`.
- Rewrite the manuscript on the definitions of `DESIGN.md`.
- **decision:** keep the v0.6 artifacts as a historical record or remove them
  once the reference set replaces them.

## Level 2 — After the core
- Valuation `V` and viable selection over admissible actions.
- Refinement of non-adaptive episodes into pathological and value-subordinated
  ones.
- Switched backups in the maintenance graph (contingent knock-outs in the line
  of Halpern–Pearl actual causation).
