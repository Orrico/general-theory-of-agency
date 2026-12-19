"""The old decoupling clause against a regulator of an internal process.

When energy falls below a threshold, a signal holds back the synthesis of the
cell's constraints. Plenty alternates with famine, and an exhausted cell decays 20
times faster, so holding back synthesis is what carries it through a famine. The
clause of commit 807e5be asked that a knock-out change every internal process by
less than 10% over its fast timescale.
"""
from multiprocessing import Pool

import numpy as np

from intervals import gain_interval

BURN = 500
HORIZON = 1546  # horizon measured by isolating the two-sided forager
FAST = 10  # steps over which the knock-out is measured
CASES = [(food, seed, threshold) for food, seed in ((12.0, 21), (20.0, 21), (20.0, 77)) for threshold in (80, 120, 200, 300)]


def cell(food, threshold, mode, steps, seed, episodes=1000):
    """Persistence per episode, mean synthesis rate per step, share of time held back."""
    g = np.random.default_rng(seed)
    E, C, M = (np.full(episodes, units) for units in (150, 30, 30))
    plenty = np.ones(episodes, bool)
    persists = np.ones(episodes, bool)
    rates, held_back = [], []
    for t in range(BURN + steps):
        live = t >= BURN
        plenty = np.where(g.random(episodes) < 1 / 100, ~plenty, plenty)
        hold = E < threshold
        held_back.append(hold.mean())
        if live and mode == "scrambled":
            hold = g.random(episodes) < np.mean(held_back[BURN // 2:BURN])
        if live and mode == "knockout":
            hold = np.zeros(episodes, bool)
        intake = g.poisson(food * plenty * M / (M + 10))
        rate = 0.1 * C * (E / (E + 10)) * np.where(hold, 0.1, 1.0) / (1 + (C + M) / 60)
        if live:
            rates.append(rate.mean())
        synthesis = np.minimum(g.poisson(2 * rate), E)
        to_C = g.binomial(synthesis, 0.5)
        upkeep = np.minimum(g.poisson(0.5 + 0.003 * E), E - synthesis)
        E = np.minimum(E + intake - synthesis - upkeep, 400)
        decay = np.where(E == 0, 0.1, 0.005)
        C = C + to_C - g.binomial(C, decay)
        M = M + synthesis - to_C - g.binomial(M, decay)
        if live:
            persists &= (C >= 1) & (M >= 1)
        else:
            C, M = np.maximum(C, 1), np.maximum(M, 1)
    return persists, np.mean(rates), np.mean(held_back[BURN // 2:BURN])


def row(case):
    food, seed, threshold = case
    _, nominal, held_back = cell(food, threshold, "intact", FAST, seed, episodes=20000)
    _, without, _ = cell(food, threshold, "knockout", FAST, seed, episodes=20000)
    intact, _, _ = cell(food, threshold, "intact", HORIZON, seed + 1)
    scrambled, _, _ = cell(food, threshold, "scrambled", HORIZON, seed + 2)
    change = without / nominal - 1
    lo, hi = gain_interval(intact, scrambled)
    return (f"{food:4.0f} {seed:4d} {threshold:9d} {held_back:9.0%} {change:+11.1%}  {'passes' if abs(change) < 0.1 else 'rejected':10s} "
            f"{intact.mean():6.3f} {scrambled.mean():9.3f}  [{lo:+.3f}, {hi:+.3f}]")


if __name__ == "__main__":
    print("food seed threshold held back rate change  old clause intact scrambled  gain")
    with Pool() as pool:
        for line in pool.imap(row, CASES):
            print(line)
