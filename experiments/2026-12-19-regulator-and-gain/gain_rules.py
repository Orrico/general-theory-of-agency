"""Old and new rule for the sign of the regulatory gain, on a forager.

A cell holds energy E, a catalyst C and a transporter M. Food lies on one of K
sides and moves; the motor signal picks the side. Scrambling draws the motor from
its marginal, so the larger K is, the less a scrambled cell eats.
"""
from multiprocessing import Pool

import numpy as np

from intervals import gain_interval, persistence_interval

EPISODES = 1000
BURN = 500
RESOLUTION = 0.05
SIDES = (2, 4, 16, 64)
SEEDS = (21, 77)
FOOD = (0.8, 1.0, 1.4, 2.0, 4.0, 8.0)


def forager(sides, food, steps, seed, scrambled=False, isolated=False):
    """Whether C and M persist in each episode, and the step at which both are lost."""
    g = np.random.default_rng(seed)
    E, C, M = (np.full(EPISODES, units) for units in (40, 30, 30))
    side = g.integers(0, sides, EPISODES)
    persists = np.ones(EPISODES, bool)
    lost_at = np.full(EPISODES, steps + 1)
    for t in range(BURN + steps):
        live = t >= BURN
        moves = g.random(EPISODES) < 1 / 50
        side = np.where(moves, 1 - side if sides == 2 else g.integers(0, sides, EPISODES), side)
        motor = g.integers(0, sides, EPISODES) if live and scrambled else side
        fed = (motor == side) & (not (live and isolated))
        intake = g.poisson(food * M / (M + 10) * fed)
        saturation = E / (E + 10)
        new_C = g.poisson(0.02 * C * saturation / (1 + C / 30))
        new_M = g.poisson(0.02 * C * saturation / (1 + M / 30))
        upkeep = g.poisson(0.05 * E)
        affordable = new_C + new_M <= E
        new_C, new_M = new_C * affordable, new_M * affordable
        E = np.minimum(E + intake - new_C - new_M - np.minimum(upkeep, E - new_C - new_M), 400)
        C = C + new_C - g.binomial(C, 1 / 200)
        M = M + new_M - g.binomial(M, 1 / 200)
        if live:
            persists &= (C >= 1) & (M >= 1)
            lost_at = np.where((C < 1) & (M < 1) & (lost_at > steps), t - BURN, lost_at)
        else:
            C, M = np.maximum(C, 1), np.maximum(M, 1)
    return persists, lost_at


def verdicts(intact, scrambled):
    """Verdict of the rule of commit 807e5be and of the one that replaces it."""
    lo, hi = gain_interval(intact, scrambled)
    room_above = persistence_interval(scrambled)[1] < 1 - RESOLUTION
    if not 0 < scrambled.mean() < 1:
        old = "UNDETERMINED"
    else:
        old = "4" if lo > 0 else "4_0" if hi < RESOLUTION else "UNDETERMINED"
    ruled_out = hi < 0 or (hi < RESOLUTION and room_above)
    new = "4" if lo > 0 else "4_0" if ruled_out else "UNDETERMINED"
    return old, new


def rows(case):
    sides, seed = case
    _, lost_at = forager(sides, 3.0, 6000, seed, isolated=True)
    horizon = int(np.quantile(lost_at, 0.95))
    lines = []
    for food in FOOD:
        intact, _ = forager(sides, food, horizon, seed + 1)
        scrambled, _ = forager(sides, food, horizon, seed + 2, scrambled=True)
        old, new = verdicts(intact, scrambled)
        lines.append(f"{sides:5d} {seed:4d} {horizon:7d} {food:5.1f} {intact.mean():7.3f} {scrambled.mean():9.3f}  "
                     f"{old:12s}  {new:12s}  {'changed' if old != new else ''}".rstrip())
    return lines


if __name__ == "__main__":
    print("sides seed horizon  food  intact scrambled  old rule      new rule")
    with Pool() as pool:
        for lines in pool.imap(rows, [(sides, seed) for sides in SIDES for seed in SEEDS]):
            print("\n".join(lines))
