"""Definitions of a regulator against cases with a known answer.

Each case is a model of stocks, signals and processes, as in DESIGN.md section 2, a
sustained perturbation, one observed stock and one candidate regulator. `decoupling`
is the definition of commit 807e5be, `carried signals` the one that replaces it,
`keeps running` a simpler alternative that was discarded. The last four columns
change one clause of the new definition at a time.
"""
from multiprocessing import Pool

import numpy as np

EPISODES, BURN, AFTER, TAIL, FAST = 400, 1500, 1200, 400, 10
SEEDS = range(1, 9)


class Model:
    """stocks {name: units}; signals (name, reads, function); processes (name, consumes,
    produces, reads, rate); environment and its shock {name: value}; observed stock;
    constraints, given here and not computed from turnover times."""

    def __init__(self, stocks, signals, processes, environment, shock, observed, constraints):
        self.stocks, self.signals, self.processes = stocks, signals, processes
        self.environment, self.shock = environment, shock
        self.observed, self.constraints = observed, constraints

    def run(self, seed, knockout=None, scramble=None, pool=None, shocked=False, sample=None):
        """Mean of the observed stock before and after the intervention, process rates
        over FAST steps after it, and nominal values of the component `sample`."""
        g = np.random.default_rng(seed)
        units = {name: np.full(EPISODES, value, float) for name, value in self.stocks.items()}
        environment, rates = dict(self.environment), {}
        observed, sampled = [], []
        for t in range(BURN + AFTER):
            live = t >= BURN
            if live and shocked:
                environment.update(self.shock)
            values = {**units, **environment}
            for name, _, function in self.signals:
                values[name] = np.zeros(EPISODES) if live and name == knockout else function(values) * np.ones(EPISODES)
                if live and name == scramble:
                    values[name] = g.choice(pool, EPISODES)
            if live and knockout in units:
                units[knockout][:] = 0
                values[knockout] = units[knockout]
            if live and scramble in units:
                values[scramble] = g.choice(pool, EPISODES)
            if sample and BURN - 600 <= t < BURN:
                sampled.append(values[sample].copy())
            for name, consumes, produces, _, rate in self.processes:
                mean = np.maximum(rate(values), 0) * np.ones(EPISODES)
                if live and t < BURN + FAST:
                    rates.setdefault(name, []).append(mean.mean())
                events = g.poisson(mean).astype(float)
                for stock in consumes:
                    events = np.minimum(events, units[stock])
                for stock in consumes:
                    units[stock] = units[stock] - events
                for stock in produces:
                    units[stock] = units[stock] + events
            if BURN - TAIL <= t < BURN or t >= BURN + AFTER - TAIL:
                observed.append(units[self.observed].mean())
        return (np.mean(observed[:TAIL]), np.mean(observed[TAIL:]),
                {name: np.mean(values) for name, values in rates.items()},
                np.concatenate(sampled) if sample else None)

    def is_kinetics(self, signal):
        """Whether the signal reads nothing but what each process it acts on consumes
        and the constraints that process also reads directly."""
        reads = {name: set(names) for name, names, _ in self.signals}
        reached = {signal}
        for name, names, _ in self.signals:
            if reached & set(names):
                reached.add(name)
        driven = [p for p in self.processes if reached & set(p[3])]
        return all(reads[signal] <= set(p[1]) | (set(p[3]) & set(self.constraints)) for p in driven)


def judge(model, candidate, seed):
    """Verdict of each definition, rate ratios under knock-out, and observed levels."""
    base = seed * 1000
    _, _, nominal, pool = model.run(base + 1, sample=candidate)
    _, _, without, _ = model.run(base + 1, knockout=candidate)
    before, kept, _, _ = model.run(base + 2, shocked=True)
    _, knocked_out, _, _ = model.run(base + 2, knockout=candidate, shocked=True)
    _, scrambled, _, _ = model.run(base + 2, scramble=candidate, pool=pool, shocked=True)

    def lost(level):
        """Compensation is lost: the deviation is above 5% and at least twice the one kept."""
        return abs(level - before) > 0.05 * before and abs(kept - before) < 0.5 * abs(level - before)

    ratios = [without[p[0]] / nominal[p[0]] for p in model.processes if p[1] and p[2] and nominal[p[0]] > 1e-9]
    reads = {name: names for name, names, _ in model.signals}
    signal = candidate in reads
    carried = signal and any(name in model.constraints for name in reads[candidate])
    regulates = not (signal and model.is_kinetics(candidate))
    return {
        "decoupling": all(abs(ratio - 1) < 0.1 for ratio in ratios) and lost(knocked_out),
        "keeps running": all(ratio >= 0.1 for ratio in ratios) and bool(model.constraints) and lost(knocked_out),
        "carried signals": carried and regulates and lost(scrambled),
        "no carrier": signal and regulates and lost(scrambled),
        "no kinetics": carried and lost(scrambled),
        "by knock-out": carried and regulates and lost(knocked_out),
        "any component": (carried or candidate in model.constraints) and regulates and lost(scrambled),
    }, ratios, (before, kept, knocked_out, scrambled)


def saturation(units, half):
    return units / (units + half)


def flame(signal, shock, held=(), fuel=lambda v: 5.0, loss=lambda v: 0.08, names=("draft",)):
    return Model({"F": 50, "Q": 60, **{name: 1 for name in held}}, [signal], [
        ("fuel", (), ("F",), names if signal[0] == "backpressure" else (), fuel),
        ("burn", ("F",), ("Q",), (), lambda v: 0.1 * v["F"] * saturation(v["Q"], 5)),
        ("fuel loss", ("F",), (), (), lambda v: 0.01 * v["F"]),
        ("heat loss", ("Q",), (), names if signal[0] == "draft" else (), lambda v: v["cold"] * v["Q"] * loss(v)),
    ], {"cold": 1.0}, {"cold": shock}, "Q", held)


def cell(signals, synthesis, environment, shock, observed="E", stocks=None, extra=(), constraints=(), intake=("M",), synthesis_reads=("C",)):
    return Model({"E": 100, "C": 30, "M": 30, **(stocks or {})}, signals, [
        ("intake", (), ("E",), intake, lambda v: v["food"] * saturation(v["M"], 10) * v.get("match", 1)),
        ("make C", ("E",), ("C",), synthesis_reads, lambda v: synthesis(v) / (1 + v["C"] / 30)),
        ("make M", ("E",), ("M",), synthesis_reads, lambda v: synthesis(v) / (1 + v["M"] / 30)),
        ("upkeep", ("E",), (), (), lambda v: 0.05 * v["E"]),
        ("lose C", ("C",), (), (), lambda v: v["C"] / 200),
        ("lose M", ("M",), (), (), lambda v: v["M"] / 200), *extra,
    ], environment, shock, observed, ("C", "M", *constraints))


def plain(v):
    return 0.02 * v["C"] * saturation(v["E"], 10)


def two_catalysts(v):
    return 0.06 * (v["C"] + v["C2"]) * saturation(v["E"], 10)


def rising_draft(v):
    return np.clip((v["Q"] / 60) ** 6, 0, 30)


def drawn_loss(v):
    return 0.02 + 0.06 * v["draft"]


FREE_FLAME = flame(("draft", ("Q",), rising_draft), 1.8, loss=drawn_loss)
FIREPLACE = flame(("draft", ("Q", "chimney"), lambda v: v["chimney"] * rising_draft(v)), 1.8, ("chimney",), loss=drawn_loss)
SMOTHERED = flame(("backpressure", ("Q",), lambda v: np.clip(2 - (v["Q"] / 60) ** 4, 0, 2)), 1.5,
                  fuel=lambda v: 5.0 * v["backpressure"], names=("backpressure",))
THERMOSTAT = Model({"T": 100, "strip": 1, "heater": 1}, [("relay", ("T", "strip"), lambda v: (v["T"] < 100) * v["strip"])], [
    ("heat", (), ("T",), ("relay", "heater"), lambda v: 20 * v["relay"] * v["heater"]),
    ("leak", ("T",), (), (), lambda v: v["cold"] * 0.05 * v["T"]),
], {"cold": 1.0}, {"cold": 2.0}, "T", ("strip", "heater"))
ONE_CATALYST = cell([], plain, {"food": 5.0}, {"food": 3.0})
TWO_CATALYSTS = cell([], two_catalysts, {"food": 12.0}, {"food": 7.0}, stocks={"C2": 30}, constraints=("C2",), synthesis_reads=("C", "C2"), extra=(
    ("make C2", ("E",), ("C2",), ("C", "C2"), lambda v: two_catalysts(v) / (1 + v["C2"] / 30)),
    ("lose C2", ("C2",), (), (), lambda v: v["C2"] / 200)))
FORAGER = cell([("motor", ("sensor",), lambda v: v["sensor"] * (v["side"] + 1)),
                ("match", ("motor",), lambda v: v["motor"] == v["side"] + 1)],
               plain, {"food": 5.0, "side": 0}, {"side": 1}, stocks={"sensor": 1}, constraints=("sensor",), intake=("M", "match"))
ALWAYS_ON = cell([("pump on", ("pump",), lambda v: v["pump"]), ("match", ("pump on",), lambda v: v["pump on"])],
                 plain, {"food": 5.0}, {}, stocks={"pump": 1}, constraints=("pump",), intake=("M", "match"))
OCCUPANCY = cell([("occupancy", ("E", "C"), lambda v: np.clip(v["E"] / 120, 0, 2) ** 6 * (v["C"] > 0))],
                 lambda v: 0.12 * v["C"] * v["occupancy"], {"food": 12.0}, {"food": 7.0}, synthesis_reads=("C", "occupancy"))
REPRESSOR = cell([("throttle", ("E", "repressor"), lambda v: v["repressor"] * np.clip((150 - v["E"]) / 60, 0, 1))],
                 lambda v: 0.12 * v["C"] * saturation(v["E"], 10) * (1 - 0.95 * v["throttle"]), {"food": 12.0}, {"food": 7.0},
                 stocks={"repressor": 1}, constraints=("repressor",), synthesis_reads=("C", "throttle"))
ACTIVATOR = cell([("alarm", ("D", "activator"), lambda v: v["activator"] * saturation(v["D"], 40) ** 2)],
                 plain, {"food": 5.0, "stress": 1.0}, {"stress": 3.0}, observed="D",
                 stocks={"D": 20, "P": 100, "activator": 1}, constraints=("activator",), extra=(
                     ("damage", ("P",), ("D",), (), lambda v: v["stress"] * 0.01 * v["P"]),
                     ("repair", ("D",), ("P",), ("alarm",), lambda v: 0.5 * v["alarm"] * v["D"])))

# name, model, candidate, expected answer (None: reported, none expected)
CASES = [
    ("flame: heat", FREE_FLAME, "Q", False),
    ("flame: draft", FREE_FLAME, "draft", False),
    ("flame: heat smothers the fuel", SMOTHERED, "backpressure", False),
    ("fireplace: chimney draft", FIREPLACE, "draft", None),
    ("thermostat: relay", THERMOSTAT, "relay", True),
    ("thermostat: heater", THERMOSTAT, "heater", False),
    ("cell: only catalyst", ONE_CATALYST, "C", False),
    ("cell: one of two catalysts", TWO_CATALYSTS, "C2", False),
    ("cell: transporter", FORAGER, "M", False),
    ("cell: pump always on", ALWAYS_ON, "pump on", False),
    ("cell: occupancy of an enzyme", OCCUPANCY, "occupancy", False),
    ("forager: motor", FORAGER, "motor", True),
    ("cell: repressor", REPRESSOR, "throttle", True),
    ("cell: activator", ACTIVATOR, "alarm", True),
]


def evaluate(job):
    seed, index = job
    _, model, candidate, _ = CASES[index]
    return judge(model, candidate, seed)


def main():
    jobs = [(seed, index) for seed in SEEDS for index in range(len(CASES))]
    with Pool() as pool:
        results = dict(zip(jobs, pool.map(evaluate, jobs, chunksize=1)))
    definitions = list(results[jobs[0]][0])
    print("Times each definition answered yes, in", len(SEEDS), "seeds; * marks a wrong answer in some seed\n")
    print(f"{'case':30s} expected  " + "  ".join(definitions))
    for index, (name, _, _, expected) in enumerate(CASES):
        answers = []
        for definition in definitions:
            yes = sum(results[seed, index][0][definition] for seed in SEEDS)
            wrong = expected is not None and yes != expected * len(SEEDS)
            answers.append(f"{str(yes) + ('*' if wrong else ''):{len(definition)}s}")
        print(f"{name:30s} {'-' if expected is None else 'yes' if expected else 'no':8s}  " + "  ".join(answers).rstrip())
    asked = [index for index, case in enumerate(CASES) if case[3] is not None]
    print(f"\nWrong answers among the {len(asked)} cases with an expected one, by seed")
    for seed in SEEDS:
        wrong = [sum(results[seed, i][0][d] != CASES[i][3] for i in asked) for d in definitions]
        print(f"  seed {seed}: " + ", ".join(f"{d} {w}" for d, w in zip(definitions, wrong)))
    print(f"\nSeed {SEEDS[0]}: observed stock before the perturbation and after it, and internal rates under knock-out over nominal")
    print(f"{'case':30s} before    kept  knocked out  scrambled  rates")
    for index, (name, *_) in enumerate(CASES):
        _, ratios, (before, kept, knocked_out, scrambled) = results[SEEDS[0], index]
        print(f"{name:30s} {before:6.1f}  {kept:6.1f}  {knocked_out:11.1f}  {scrambled:9.1f}  " + (" ".join(f"{r:.2f}" for r in ratios) or "-"))


if __name__ == "__main__":
    main()
