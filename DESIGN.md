# Design — General Theory of Agency (GTA)

This document holds the architecture and the decisions in force. Replaced
decisions move to `CHANGELOG.md`; pending work lives in `BACKLOG.md`.

## 1. Premise

GTA classifies an **intervenable causal model** `M` of a system and its
environment, relative to a **distribution of environments** `E`. It does not
classify the world directly, in the same way thermodynamics is relative to a
choice of macrostate. The one residual modelling parameter is the granularity
(coarse-graining) and scope of `M`, which includes the unit a stock is counted
in and how its processes are divided; §8 states what the theory proves about it
and §10 what remains open.

Everything else is derived from interventions on `M`:

- **Closure:** sets of constraints that maintain and produce one another in a
  measured maintenance graph.
- **Regulation:** signals carried by constraints of the system, whose dependence
  on their input compensates perturbations.
- **Scrambling:** a counterfactual that cuts the dependence of the regulator's
  output on its input while preserving its statistics.

There is no modeller-chosen baseline policy, viability margin, formative
envelope or regulated target.

The core is Level 1. Valuation `V` and viable selection over admissible
actions are Level 2 and are outside the core (§9).

## 2. Definitions

- **Model** `M`: any finite set of stocks, processes and signals, each process
  and signal with its reads declared.
  - **Stock:** a whole number of units that only processes change (an enzyme,
    energy, a part).
  - **Process:** the stocks it consumes, the stocks it produces, the stocks and
    signals it reads, and its rate as a function of those reads, per unit of
    time.
  - **Signal:** a value recomputed at every step as a function of the signals
    and stocks it reads (a sensor, a memory, a neuron, a prediction). Zero
    encodes its absence.

  ```
   stock c ┄┄ read ┄┄┐
                     ▼
   stock a ──────▶ process ──────▶ stock d ──────▶ loss process
                     ▲
   signal s ┄ read ┄┄┘      s = function(signals and stocks read, noise)
  ```

  A **component** is a stock or a signal. Noise is an input of the mechanisms,
  drawn per episode, step and mechanism, so an intervention on one leaves the
  random numbers of the others unchanged.
- **Knock-out** `do(knockout c)`: the component `c` is held at zero.
- **Persistence:** a stock persists over an interval iff it holds at least one
  unit throughout it; an organization persists iff each of its constraints
  does. An entity persists iff its organization does; without an organization,
  iff each of its constraints does; without constraints, as long as any of its
  stocks holds a unit.
- **Turnover time** of a stock: its mean units divided by its mean loss rate, in
  nominal operation; infinite when it has no loss.
  - `Δt_fast` of a process: the shortest turnover time among the stocks it
    consumes or produces.
  - `Δt_maint` of a constraint: its own turnover time.
- **Acting on:** a stock acts on a process that does not consume it iff the
  process reads it, directly or through a chain of signals. A sensor acts on
  what its signal drives.
- **Constraint** (Montévil & Mossio 2015): a stock that acts on some process and
  whose turnover time is at least 10 times the `Δt_fast` of that process. The
  ratio is its **separation**. A constraint is computed from `M`, never
  declared. `C_M` is the set of constraints of `M`.
- **Horizon** `H` of an entity `X`: how long `X` lasts on what it already holds.
  It is the time by which, with `X` isolated, every constraint of `X` that has a
  loss is lost in 95% of the episodes (every stock, when `X` has no
  constraints). If isolation never loses them, it is the same time with the
  production of those constraints cut. If nothing in `X` has a loss, `X`
  persists by inertia over any horizon.
- **Production rate** of a constraint `d`: the units of `d` that processes
  produce or repair per unit of time, with losses not subtracted.
- **Maintenance graph** `G` over `C_M`: an edge `c → d` iff `do(knockout c)`
  lowers the production rate of `d` (a **production edge**) or its mean units (a
  **protection edge**, when the production rate does not fall). `G` is measured,
  never drawn, and has loops: `c → c` is a production edge when `c` acts on its
  own production. Measuring rates and units, rather than the persistence of `d`,
  keeps the edges of constraints that maintain `d` in parallel: removing one of
  them lowers both even when the other keeps `d` alive.
- **Organization:** a set of constraints is **closed** iff it is strongly
  connected by edges of `G` among its members and each member receives a
  production edge from a member, itself included. An organization `O` is a
  maximal closed set with at least two constraints. A single self-maintaining
  constraint is self-organization, not closure; constraints that only protect
  one another, such as the stones of an arch, are not closed.
- **Entity** `X`: a statistical delimitation of `M` (internal, sensory, active
  and external states, as with a Markov blanket). An entity is input; an
  organization is computed. A Markov blanket delimits entities, never agency.
- **Constituent** of an organization: an entity whose constraints meet some `O`
  without containing one.
- **Isolation test:** `do(cut every flow across the boundary of X)`. `X` is
  self-sustained by flows iff isolation lowers `P(X persists over H)`.
- **Perturbation:** an intervention on an environment variable of `M`, applied
  to an environment drawn from `E`. An environment drawn from `E` without
  intervention is **nominal**.
- **Scrambling** `scr`: replace the mechanism of the output channel of `R` with
  its own marginal distribution. The output keeps its statistics, and its
  dependence on the input of `R` is cut (Kolchinsky & Wolpert 2018, applied to
  the regulatory channel).
- **Regulator** `R` (Bich et al. 2016): a set of signals of `X` such that
  - **carrier:** each output of `R` reads a constraint of `X`, directly or
    through signals of `R`;
  - **not kinetics:** no output of `R` is the kinetics of the process it acts on.
    It is when it reads nothing but the stocks that process consumes and the
    constraints that process also reads directly, as the occupancy of an enzyme
    by its substrate does. And
  - **compensation:** under some perturbation, some variable of `M` that `R` acts
    on, inside or outside `X`, returns toward its pre-perturbation distribution
    with `R`, and does not under `scr(R)`.

  Regulation is second-order control. A constitutive constraint, such as a
  catalyst or a heater, changes what it does only by being produced or lost; a
  regulator changes what it does while its carriers stay the same. It may act on
  the boundary of `X` (the controller of a forager) or on an internal process (a
  repressor, an activator), and that process may stop without it. A system
  whose only feedback is its own constitutive flow (a flame and its draft) has no
  regulator: no constraint carries that feedback. The persistence of `X` over
  `H` may drop under `scr(R)`; that drop is what the regulatory gain measures.
- **Regulatory gain:**
  `ΔP = P(O persists over H | M, E) − P(O persists over H | scr(M), E)`.
  A floor does not hide a positive gain: an organization that never persists
  without its regulation is the clearest case of one. A ceiling does: when `O`
  persists anyway, a gain has no **room** to appear. There is room **above** iff
  the confidence interval of the persistence under scrambling lies below
  `1 − ε`, and room **below** iff it lies above `ε`.
- **Sign of a gain** at the resolution `ε` of the experiment (the smallest
  `|ΔP|` its number of episodes detects, §6), from its confidence interval
  `[lo, hi]`:
  - **positive:** `lo > 0`;
  - **negative:** `hi < 0`;
  - **null:** `lo ≤ 0 ≤ hi`, `−ε < lo` and `hi < ε`, with room above and below;
  - **undecided:** otherwise.

  The four values are exclusive and exhaustive. A gain is **non-positive**
  when it is negative, or when it is not positive, `hi < ε` and there is room
  above: a positive gain of at least `ε` could have appeared and is ruled out. A
  gain that is truly zero is therefore decidable, which a test
  requiring the interval to exclude 0 never achieves. Every verdict reports
  the `ε` it used.
- **Anticipation** `A`: the regulator selects its outputs through predictions
  of their consequences. `R` contains variables indexed by candidate outputs
  such that
  - each covaries with the outcome its output would produce, measured by
    intervening on that output in `M`, and
  - intervening on the variable of an output, with the sensory states and the
    other internal states fixed, changes whether that output is selected.

  A planner with a fixed internal model and an agent that learns its model
  both qualify. A reactive regulator, including one with memory or a low-pass
  filter whose state predicts the environment, holds no output-indexed
  prediction and does not.
- **Agent:** an entity `X` that persists over `H` and has a regulator, when the
  end or the choice is its own. The **end** is its own iff the regulation sustains its own organization:
  `X` has some `O ⊆ C_X` and the regulatory gain is positive. The **choice** is
  its own iff the regulator anticipates (`A`). Neither supposes consciousness.
  - **Intrinsic agent:** the end is its own, whether it anticipates or not. Its
    boundary is `O`, which is computed.
  - **Instrumental agent:** only the choice is its own, whether it has an
    organization or not. Its boundary is `X`, which is input, so a verdict on it
    depends on where the modeller delimits the entity.

  A regulator with neither is a **reactive regulator** (a thermostat). An entity
  with an organization that is not an agent is a **precursor** (a minimal
  protocell).

## 3. Algorithm

```
input   M : intervenable causal model (stocks, processes, signals)
        E : distribution of environments (measured, not chosen)
        X : candidate entity (statistical delimitation)

1. C_M ← constraints of M                  (turnover times)
   H   ← horizon of X                      (isolation)
2. G   ← maintenance graph over C_M        (one knock-out per constraint)
3. Os  ← maximal closed sets of G with ≥ 2 constraints
4. R   ← regulator of X                    (carried signals, scrambled under perturbation)
5. ΔP, room ← scrambling of R, estimated over E
6. A   ← anticipation of R                 (interventions on output-indexed predictions)
7. verdict ← decision tree (§4)
8. diagnostics ← episodic gain per episode or sub-environment of E (§4)
```

## 4. Decision tree

The regime is computed on `M` in active operation. The phase (§5) is a
separate property of the current state.

The rows partition the space of test outcomes: each combination matches
exactly one row. `—` means any value.

| `X` persists over `H` | some `O ⊆ C_X` | regulator | isolation lowers persistence | regulatory gain | `A` | Regime | Category |
|---|---|---|---|---|---|---|---|
| no | — | — | — | — | — | transient | not an agent |
| yes | no | no | no | — | — | `S` | not an agent: passive |
| yes | no | no | yes | — | — | `F` | not an agent: dissipative |
| yes | no | yes | — | — | no | `R` | reactive regulator |
| yes | no | yes | — | — | yes | `RA` | instrumental agent |
| yes | yes | no | — | — | — | `O` | precursor |
| yes | yes | yes | — | positive | no | `OR` | intrinsic agent |
| yes | yes | yes | — | positive | yes | `ORA` | intrinsic agent |
| yes | yes | yes | — | non-positive | no | `O+R` | precursor |
| yes | yes | yes | — | non-positive | yes | `O+RA` | instrumental agent |
| yes | yes | yes | — | neither | no | `OR` or `O+R` | `UNDETERMINED` in `E` |
| yes | yes | yes | — | neither | yes | `ORA` or `O+RA` | agent, its type `UNDETERMINED` in `E` |

Each letter of a code is a property the system has: `S` persists without flows,
`F` is sustained by flows, `O` has an organization, `R` regulates, `A`
anticipates. `OR` written together means that the regulation sustains the
organization, and `O+R` that it does not. The codes are not a scale: `RA` and
`OR` each have a property the other lacks.

`O` and `O+R` (closure without adaptive regulation, e.g. a minimal protocell) are
classes the decision tree predicts. They separate autopoiesis from adaptivity
(Di Paolo 2005). `O+RA` is a system that maintains itself and chooses in favour of
something else, such as a self-sustaining process that plans only for its user.

**Regime and episode.** The regime is dispositional: `ΔP` is estimated over the
whole distribution `E`. Episodic diagnostics compute the same gain on a single
episode or on a sub-environment of `E` and never change the regime:

- **adaptive episode:** positive episodic gain;
- **non-adaptive episode:** non-positive episodic gain, as under actuator
  noise, a sensory trap or self-sacrifice.

An intrinsic agent caught in a trap within `E` stays `OR` or `ORA`. It becomes
`O+R` or `O+RA` only if `E` is narrowed to the trap itself. Level 2 refines non-adaptive
episodes into pathological and value-subordinated ones, which needs the
valuation `V`.

The tree is the single specification of the classes. Its inputs are a finite
set of booleans, so the Lean model enumerates the full table and the Python
implementation is tested against that table.

## 5. Derived constructs

- **Phase.** The relevant constraint set is `O` in the regimes with an
  organization, and `C_X` in `R` and `RA`.
  - `ACTIVE` while the processes run;
  - `LATENT` when the processes are halted and every relevant constraint
    persists;
  - `EXTINCT` when a relevant constraint is lost.

  `F` has no persisting constraints, so halting it is `EXTINCT`: a rekindled
  flame is a new flame. `S` has no processes and no phase.
- **Autonomous latency:** reactivation from `LATENT` needs a medium that
  contains no other organization `O′` whose persistence drops during the
  reactivation. Water reactivating a spore and an operating system reloading a
  checkpointed process both qualify. Stored model weights are a latent `RA`:
  their constraints persist, and their reactivation depends on a harness that
  must lie within the scope of `M` (§10).
- **Organizational hijacking (`S` ↪ `OR`, `ORA`):** `X` has no organization, `G` over
  `X ⊕ B` has edges from constraints of `B` to constraints of `X` and none back,
  `P(O_B persists)` drops, and replication of `X` rises. An isolated virion is
  `S`.
- **Couplings between agents:** the signs of the cross regulatory gains,
  obtained by scrambling the regulator of each agent and measuring the other's
  persistence, each sign as defined in §2: mutualism positive/positive,
  parasitism negative/positive, commensalism null/positive. Any other
  combination, including an undecided sign, is unclassified.
- **Composite agency:** organizations computed on a model whose constraints are
  collective. The nodes of `G` are constraint functions, not material
  individuals, so continuity under complete turnover of constituents is a
  stated principle of the representation, not a theorem.
- **Constituents:** an LLM whose weights are maintained by the organization
  that trains and serves it is a constituent of that organization when `M`
  includes it. It is an intrinsic agent only if some `O ⊆ C_X` lies within its own stack.
  A process that pays for its own compute makes the compute allocation a
  constraint it maintains, and that constraint enters its `O`.

## 6. Data inventory

| Entity | Fields | Cardinality | Access | Writer | Source |
|---|---|---|---|---|---|
| Stock | id, initial units | 5–30 constraints per reference model | read in bulk by every step | model `M` | given |
| Process | id, stocks consumed, stocks produced, reads, rate function | about two per stock | read in bulk by every step | model `M` | assumed |
| Signal | id, reads, update function | few per reference model; one per unit in a neural regulator | read in bulk by every step | model `M` | assumed |
| Environment | parameters, weight, perturbations | one distribution per run | read in bulk by steps 1, 2, 4–6, 8 | input `E` | given |
| Constraint set | stock ids, turnover times, separations | one per `M` | read by steps 2–4, 7 | step 1 | measured |
| Horizon | time, isolation or cut production | one per `X` | read by steps 4–8 | step 1 | measured |
| MaintenanceEdge | from, to, kind, drop in production rate and in units, intervals | ≤ n² per `M` | written in bulk by step 2, read by step 3 | step 2 | measured |
| Organization | constraint ids | few per `M` | read by steps 5, 7, 8 | step 3 | derived |
| Regulator | signal ids, carrier ids | at most one per `X` | read by steps 5, 6 | step 4 | measured |
| EpisodeOutcome | condition id, episode id, seed, mean units, production, loss and time of loss per stock, episodic gain | ~10³ per condition | written once per episode by the simulator runs of steps 1, 2, 4–6; read in bulk by steps 1–8 | simulator | given; episode count fixed by the pilot |
| Trajectory sample | state per step | a few episodes per condition | written for debugging only | simulator | given |
| Verdict | regime, category, phase, ΔP and persistence under scrambling with intervals, A, lowest separation, H | one per `(M, E, X)` | exported as JSON | step 7 | derived |
| Diagnostic | episode or sub-environment id, episodic gain with interval | one per episode or sub-environment | exported as JSON | step 8 | derived |

Each datum has one writer. Full trajectories are not persisted: at n = 30 a
condition holds about 1.2 GB of them and a model about 115 GB, while every step
reads only per-episode outcomes. Episode outcomes are kept in flat
per-condition arrays, never as object graphs, because every reader consumes
them in bulk.

**Scale.** The first target is a reference set of about twelve minimal models,
one per row of the decision tree plus the edge cases of the definitions
(parallel redundancy, filter versus planner, hijacking, coupling, turnover),
each with a known expected verdict.

- Each condition runs about 1,000 episodes over the measured horizon, assumed
  to be about 5,000 steps. The number of episodes sets the resolution
  `ε = 0.05` of §2 at 95% in the worst case
  (`N ≳ 0.5 · (1.96 / |ΔP|)²`).
- A condition and its intervened counterpart (knock-out, scrambling, output
  intervention) run on the same random numbers, so their difference is
  paired.
- A pilot on two models measures the cost per step and the variance of the
  paired differences, and fixes the number of episodes and the length of the
  step, which must be shorter than the shortest `Δt_fast`.
- Estimated load: about `3n + 6` conditions per model, about 5·10⁸ steps for
  n = 30, within the standard library: at about 30 µs per step for 30 stocks
  and 60 processes, some 4 hours on one core. The cost per step and the steps
  per horizon come from throwaway prototypes that are not in the repository; the
  pilot replaces them.

## 7. Data flow

```
M, E, X ──▶ [1 timescales] ──C_M──▶ [2 knock-outs] ──G──▶ [3 closed sets] ──Os─┐
                 └──H──▶ steps 4–8                                             ▼
M, E, X ──▶ [4 regulator] ──R──▶ [5 scrambling] ──ΔP, room──────────────▶ [7 tree] ──▶ Verdict
                            └──▶ [6 output-indexed predictions] ──A───────────▲
    EpisodeOutcome, R, Os ──▶ [8 episodic gain] ──▶ Diagnostic
```

Steps 1, 2 and 4–6 run the simulator, which writes the EpisodeOutcomes; each
step reduces them to its own output. Steps 1–6 each write only that output;
step 7 writes the Verdict; step 8 writes the Diagnostics.

## 8. Artifacts

| Artifact | Holds |
|---|---|
| `lean/` | Finite graphs, closed sets, the decision tree and its theorems; exports the enumerated tree table |
| `benchmarks/` | Simulators, knock-outs, scrambling, estimators, Verdict and Diagnostic export; tested against the Lean table |
| `paper/` | The manuscript, built on the definitions of this document |

Lean proves graph-level properties:

- **Coarse-graining:**
  - contracting a closed block creates no new organization, since a closed set
    through the block in the quotient lifts to a closed set of the original
    graph (the quotient keeps the kind of each edge, and its loops)
    (`Graph.Contraction.organization_iff`);
  - such a contraction preserves an organization iff the organization keeps at
    least two constraint nodes in the quotient
    (`Graph.Contraction.organization_survives_iff`);
  - refining a node with a production loop into a closed block preserves every
    organization
    (`Graph.Contraction.organization_iff`, from the quotient to the graph);
  - contracting a block that is strongly connected but not closed can create an
    organization: with `a ⇄ r ⇄ b`, where `a` and `b` produce themselves and
    nothing produces `r`, contracting `{a, r}` closes a set with `b`
    (`contraction_without_producer_creates_organization`);
  - contracting a block that is not strongly connected can create closure that
    the original graph lacks (with `a → b → c`, contracting `{a, c}` closes a
    cycle with `b`) (`contraction_of_disconnected_creates_organization`). This is
    the precise sense in which coarse-graining is unsafe.

  The theorems are in `lean/GTA/CoarseGraining.lean`, for any number of blocks
  contracted at once.
- **Composition monotonicity:** a closed set stays closed when edges are added,
  and two closed sets that share a member have a closed union, so every
  organization of `X` and of `B` lies within one of any graph that contains the
  edges of both
  (`Graph.Closed.of_extends`, `Graph.Closed.union` and
  `Graph.Organization.exists_of_extends`, in `lean/GTA/Closure.lean`).
- **Tree soundness:** the tree is total and its regimes are mutually exclusive.

Probabilities, estimation and simulation live in Python.

## 9. Decisions in force

| Decision | Reason |
|---|---|
| The core is measured closure, a measured regulator and scrambling, replacing a chosen baseline policy, a chosen viability margin and a chosen formative envelope | Those choices let the modeller decide the verdict; measured closure and a canonical baseline make it a function of `M` and `E` |
| `E` is input, and a verdict is relative to it, with `UNDETERMINED` when a gain had no room to appear | Quantifying over all environments makes any regulator an agent in some environment; one-sided precariousness let a lethal environment hide the sign of `ΔP` |
| Maintenance edges are measured on the production rate and the units, not on persistence | A persistence knock-out loses both edges of two constraints that maintain the same constraint in parallel, breaking closure in the most robust systems. Production alone misses protection: a protocell whose catalyst is made at the rate its food arrives loses the edge from the membrane that retains it. Units alone miss a constraint that both makes and degrades another |
| Each constraint of an organization is produced by one of its members, and an organization is a maximal closed set | With protection edges, stones that shield one another would be an organization without producing anything. Requiring production of a whole strongly connected component instead would let a stone that shelters a cell undo the cell's organization. It gives up vesicles whose catalyst is supplied from outside |
| Regulation is second-order control: signals carried by constraints of `X`, other than the kinetics of a process, whose scrambling ends compensation under perturbation | A limit on how much a knock-out may change the internal processes rejected regulators of those processes: a repressor changes the rate it holds back, and the process an activator switches on stops without it. It also let through the draft of a flame, which changes its combustion little. The carrier excludes the flow's own feedback; scrambling instead of a knock-out excludes what is needed but informs nothing, such as a heater or a pump that is always on. Naming a regulated target would reintroduce a chosen target; a clause on persistence in nominal environments contradicts `ΔP > 0`. It gives up the line between a flue and a thermostat: a draft carried by a chimney is a regulator, as a bimetallic strip is |
| A positive gain stands at any floor; a gain is ruled out only where it had room to appear, at the resolution `ε` | Requiring `0 < P(O persists \| scr(M), E) < 1` left undetermined the agents that depend most on their regulation, and made the verdict turn on whether one episode in a thousand survived. It also accepted as evidence against a gain a persistence under scrambling of 0.999, where no gain of `ε` could show |
| An agent is an entity with a regulator whose end or whose choice is its own | Asking only for an organization makes an agent of a protocell that answers to nothing. Asking only for an own end leaves out every system that plans for someone else, which is what is called an agent in artificial intelligence. Asking only for regulation makes an agent of a thermostat. It gives up a narrow concept: a thermostat that plans is a minimal instrumental agent, and calling any system instrumental depends on the anticipation test |
| A system that maintains itself and anticipates in favour of something else is an instrumental agent (`O+RA`) | Classing it with the protocell would contradict the definition, since its choice is its own |
| The boundary of an instrumental agent is the entity given as input | It may have no organization from which to compute one; the cost is that its verdict depends on how the entity is delimited |
| Regimes are named by the properties present, not by numbers | Numbers read as a scale, in which an LLM with tools would be less than a bacterium; each has a property the other lacks |
| Anticipation is selection through output-indexed predictions of consequences | Predictive information in the regulator is also carried by memory and low-pass filters, which are reactive; adaptation to an intervention on the world's mechanism measures learning, classes fixed-model planners as non-anticipatory, and cannot be observed when the sensory statistics are held fixed |
| The regime is dispositional over `E`; episodic diagnostics never change it | Normativity implies the possibility of failure; a trap or a sacrifice within `E` is an episode of an agent, not a change of regime |
| Valuation `V` and viable selection are Level 2, outside the core | Keeps Level 1 minimal; the core separates adaptive from non-adaptive episodes, and Level 2 refines the non-adaptive ones |
| The first simulation target is a reference set of minimal models with known verdicts, ~10³ paired episodes per condition, with episode count fixed by a pilot | The theory must classify known cases before scale; pairing on common random numbers lowers the variance of every intervened difference |
| Episode outcomes are persisted; full trajectories only as a debugging sample | Every step reads per-episode outcomes; full trajectories cost about 115 GB per model at n = 30 |
| The decision tree is a truth table whose rows partition the test outcomes, and the sign of a gain has four values at the resolution `ε` | Conditions written row by row overlapped (a transient also matched `S`; a bimetallic thermostat matched `S` and `R`) and left a gap (a valid gain whose interval contains 0); a truly zero gain is decidable only against a resolution, and `ε` is the one the number of episodes already fixes |
| `M` is a finite set of stocks, processes and signals with declared reads | A black-box simulator exposes neither rates nor flows; structural equations expose only the net change of a variable, which is zero at a steady state with or without a knock-out, so maintenance edges vanish. Processes separate production from loss, make the flows across a boundary explicit, and let constraints be computed instead of declared |
| Stocks are counted in whole units, and persistence is holding at least one | A real-valued stock that decays never reaches zero, so persistence would need a threshold chosen by the modeller |
| A knock-out holds a component at zero, and a signal encodes absence as zero | Freezing a component at its mean keeps part of its effect, and an absence value declared per signal would be one more modeller input |
| Rates are per unit of time | With rates per step, the length of the step would change the verdict |
| Timescales are turnover times measured in nominal operation | Spectral separation gives modes that mix stocks, so no timescale belongs to one constraint, and it needs derivatives that switching signals do not have |
| A constraint is separated by a factor of at least 10, the same for every model, and the verdict reports the separation | With "longer" alone, the heat of a flame counts as a constraint of the flow that renews it. The factor is a convention of the theory, never set per model. It gives up coarse models: a constraint that acts only on a slow reserve is missed until the fast intermediate is modelled |
| `H` is measured, as the time `X` lasts on what it already holds, instead of given | Over one turnover time everything persists by inertia and no test tells anything apart; a given horizon would let the modeller move the verdict. Cutting production alone ignores the reserves of `X`, which still keep it alive at that time |
| Persistence of an entity is asked of its organization, else of its constraints, else of its stocks | A flame has no constraints but outlasts what it holds, and a discharge does not; one definition has to separate them |
| The reads of a mechanism are declared and their number is not bounded | Declared reads make the causal structure checkable; a bound would exclude real systems, and no bound is shown to make the regulator search complete |
| All repository content is in English | One language for code, specification and manuscript |

## 10. Open questions

- **Switched backups:** a constraint `c2` that maintains `d` only after `c1`
  fails leaves the production and the units of `d` unchanged under either single
  knock-out. Detecting it needs contingent knock-outs in the line of
  Halpern–Pearl actual causation (knock out `W`, then `W ∪ {c}`), whose cost
  grows combinatorially in `|W|` and whose bound on `|W|` would be a new
  residual parameter.
- **Regulator search:** candidate regulators are sets of signals, so an
  exhaustive search is combinatorial; a restriction (single signals, minimal
  sets, a bounded size) has to be chosen and justified. It also settles which
  qualifying set is `R`.
- **Kinetics written as a signal:** an enzyme that acts on its process only
  through its own occupancy has the same reads as an activator that senses what
  its process consumes. The kinetics clause recognizes the first only when the
  process also reads the enzyme directly, so the verdict can depend on how the
  model writes the rate.
- **Locating output-indexed predictions:** the anticipation test needs the
  variables of `R` indexed by candidate outputs; in a distributed regulator
  (a neural network) they may be implicit, and the search for them has to be
  defined.
- Whether the knock-out graph of a coarse model equals the quotient of the
  knock-out graph of a fine one. The coarse-graining results of §8 hold for
  quotient graphs; applying them to measured graphs needs this equality or a
  bound on its failure. In the same way, whether the measured graph of `X ⊕ B`
  contains that of `X`: composition monotonicity needs it, and a switched backup
  supplied by `B` could remove an edge.
- The scope of `M`. Whether an LLM is a constituent of a larger organization,
  and whether a latent `RA` can be reactivated, depends on what `M` includes;
  the theory must state which scope is the canonical one for a classification
  question.
