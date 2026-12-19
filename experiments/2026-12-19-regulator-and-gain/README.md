# Regulator and regulatory gain — December 19, 2026

Simulations behind two changes to the definitions of `DESIGN.md` §2: what counts
as a regulator, and when the regulatory gain has a sign. They compare the
definitions of commit `807e5be` (old) with those of commit `e29f710` (new).

These are exploratory models, built by hand to probe the definitions. They are not
the reference set of `DESIGN.md` §6 and do not validate the theory.

The regimes carry the names of those commits: in the forager, which has a
regulator and does not anticipate, Regime 4 is today's `OR` and 4₀ is `O+R`.

## Results

| Question | Script | Result |
|---|---|---|
| Does the old validity rule misjudge the gain? | `gain_rules.py` | Yes, in both directions, in 11 of 48 conditions |
| Does the old decoupling clause accept a regulator of an internal process? | `internal_regulator.py` | No: rejected in 12 of 12 conditions, all with a positive gain |
| Which definition of a regulator gives the known answers? | `regulator_definitions.py` | Old: 5 wrong of 13. New: 0 of 13, in each of 8 seeds |

The full output of each script is in `results/`.

### Sign of the gain

A forager looks for food on one of 2, 4, 16 or 64 sides.

- **Floor (8 conditions):** nobody in 1,000 episodes survived with the motor
  scrambled, against 92% or more intact. The old rule answered `UNDETERMINED`; the
  new one answers Regime 4. Under the old rule, a single surviving episode was
  enough to change the verdict.
- **Ceiling (3 conditions):** 99.8% or more survived scrambled. The old rule
  concluded Regime 4₀, though no gain of `ε = 0.05` could have shown; the new one
  answers `UNDETERMINED`.

### Definition of a regulator

`regulator_definitions.py` runs 13 cases with an expected answer, and a fireplace
with none. The old definition wrongly rejects a repressor and an activator, and
wrongly accepts the draft of a flame, a heater and a pump that is always on.

| Clause of the new definition, removed or changed | Case that then fails |
|---|---|
| carrier | a flame whose heat smothers its own fuel |
| not kinetics | the occupancy of an enzyme by its substrate |
| compensation lost by scrambling, tested by knock-out instead | a pump that is always on |
| signals only, constraints allowed as candidates | none: no case here shows that it is needed |

## Limits

- **The cases were adjusted.** In the first version the repressor barely
  compensated its perturbation and the new definition missed it. Its model, the
  draft and the occupancy were then made stronger, so that each clause decides
  some case. The always-on pump and the smothered flame were added for the same
  reason.
- **The test of compensation is a convention of these scripts:** the deviation
  left with the regulator is less than half of the one left without it, and the
  latter is above 5% of the nominal level. The 5% was added after noise passed for
  compensation in one seed. Each case has one perturbation and one observed stock.
  `BACKLOG.md` holds both as open decisions.
- **The internal regulator lives in a harsh environment:** at most 51% of its
  episodes persist. Its rejection by the old clause does not depend on that.
- **Constraints are listed by hand** in `regulator_definitions.py`, not computed
  from turnover times.
- **Intact and scrambled conditions use different seeds,** so their differences are
  not paired as `DESIGN.md` §6 asks of the implementation.

## Running

Each script takes no arguments and prints its table. It uses every core.

```bash
cd experiments/2026-12-19-regulator-and-gain
python3 gain_rules.py > results/gain_rules.txt
python3 internal_regulator.py > results/internal_regulator.txt
python3 regulator_definitions.py > results/regulator_definitions.txt
```

They need NumPy, unlike the simulations of `benchmarks/`, which use the standard
library only. The results were produced with Python 3.14.10 and NumPy 2.5.4, with
the seeds fixed in each script. On NixOS:

```bash
nix shell --impure --expr 'with import (builtins.getFlake "nixpkgs") {}; python3.withPackages (p: [p.numpy])' -c python3 gain_rules.py
```

The scripts are the clean version of the throwaway ones used on that day, and
reproduce their numbers.
