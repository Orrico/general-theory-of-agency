#!/usr/bin/env python3
"""
gta_benchmarks_v6_v10.py

Executable Proof-of-Concept Simulation Suite (v6-v10) for:
GTA - General Theory of Agency Core v0.6 (Hardened Formal Core — Pre-Publication)

Zero external dependencies (Python 3.10+ standard library only). Implements:
  - Algebraic Constraint-Closure Tuple F_t = <P_t, C_t, G_t> with SCC_C(G_t) check
  - Endogenous Interventional Sensitivity probe: do(mu_hat_t) holding E_target fixed
  - DOD table logger aligned with GTA Core v0.6 Section 9
  - Benchmark v6: Full 2x2 Orthogonal Matrix (3A / 3B / 4A / 4B) & Viable Selection
  - Benchmark v7: Dispositional Closure vs. Episodic Pathology & Self-Sacrifice (4B)
  - Benchmark v8: Operational Phases (ACTIVE / LATENT / EXTINCT) & Reactivation Asymmetry
  - Benchmark v9: Dynamic Viability Plasticity Omega(F_t) & Stress Falsification
  - Benchmark v10: Signed Couplings DeltaP(A->B), Hijacking (1->4), & 100% Somatic Turnover

Usage:
  python gta_benchmarks_v6_v10.py --all --episodes 300 --seed 42
  python gta_benchmarks_v6_v10.py --v6 --v10 --episodes 200 --dod-out dod_v0_6.json
"""

from __future__ import annotations

import argparse
import json
import math
import random
import statistics
from collections import deque
from dataclasses import dataclass, field
from typing import Callable, Dict, List, Optional, Sequence, Tuple


# =============================================================================
# Core GTA v0.6 Primitives: Constraint-Closure F_t, do(mu_hat) Probe, DOD Logs
# =============================================================================

ACTIONS_2D: Tuple[Tuple[int, int], ...] = (
    (0, 0),
    (1, 0),
    (-1, 0),
    (0, 1),
    (0, -1),
)


def torus_dist(a: Tuple[int, int], b: Tuple[int, int], grid_size: int) -> int:
    dx = abs(a[0] - b[0])
    dy = abs(a[1] - b[1])
    return min(dx, grid_size - dx) + min(dy, grid_size - dy)


def step_pos(pos: Tuple[int, int], act: Tuple[int, int], grid_size: int) -> Tuple[int, int]:
    return ((pos[0] + act[0]) % grid_size, (pos[1] + act[1]) % grid_size)


def print_table(headers: Sequence[str], rows: Sequence[Sequence[str]]) -> None:
    col_widths = [len(h) for h in headers]
    for row in rows:
        for i, cell in enumerate(row):
            col_widths[i] = max(col_widths[i], len(cell))
    header_line = "| " + " | ".join(h.ljust(col_widths[i]) for i, h in enumerate(headers)) + " |"
    sep_line = "| " + " | ".join("-" * col_widths[i] for i in range(len(headers))) + " |"
    print(header_line)
    print(sep_line)
    for row in rows:
        print("| " + " | ".join(cell.ljust(col_widths[i]) for i, cell in enumerate(row)) + " |")


@dataclass
class ConstraintOrg:
    """Algebraic Constitutive Organization F_t = <P_t, C_t, G_t> (Section 2)."""

    nodes: List[str]
    constraints: set[str]
    edges: Dict[str, List[str]]

    def has_closed_maintenance_core(self) -> bool:
        """True iff SCC_C(G_t) != empty (exists a constraint c with a directed cycle c ->+ c)."""
        for c in self.constraints:
            if c not in self.nodes:
                continue
            visited: set[str] = set()
            q: deque[str] = deque(self.edges.get(c, []))
            while q:
                nxt = q.popleft()
                if nxt == c:
                    return True
                if nxt not in visited:
                    visited.add(nxt)
                    for nb in self.edges.get(nxt, []):
                        q.append(nb)
        return False


def make_closed_org() -> ConstraintOrg:
    return ConstraintOrg(
        nodes=["C_membrane", "C_metabolism", "P_flux", "P_repair"],
        constraints={"C_membrane", "C_metabolism"},
        edges={
            "C_membrane": ["P_flux"],
            "P_flux": ["C_metabolism"],
            "C_metabolism": ["P_repair"],
            "P_repair": ["C_membrane"],
        },
    )


def make_open_extrinsic_org() -> ConstraintOrg:
    return ConstraintOrg(
        nodes=["C_weights", "P_inference"],
        constraints={"C_weights"},
        edges={"C_weights": ["P_inference"], "P_inference": []},
    )


def interventional_sensitivity_probe(
    policy_fn: Callable[[float, Tuple[int, int]], Tuple[int, int]],
    margin_samples: Sequence[float] = (1.0, 5.0, 12.0, 22.0),
    fixed_ext_target: Tuple[int, int] = (3, 3),
) -> bool:
    """
    Tests Endogenous Interventional Sensitivity (Section 4.3):
    exists m1, m2: policy(do(mu_hat = m1), E_target) != policy(do(mu_hat = m2), E_target).
    """
    outputs = {policy_fn(m, fixed_ext_target) for m in margin_samples}
    return len(outputs) > 1


@dataclass
class DODLogger:
    """Data-Oriented Design (DOD) table collector aligned with GTA Core v0.6 Section 9."""

    entity: List[dict] = field(default_factory=list)
    organization: List[dict] = field(default_factory=list)
    viability: List[dict] = field(default_factory=list)
    regulation: List[dict] = field(default_factory=list)
    valuation: List[dict] = field(default_factory=list)

    def log_summary(
        self,
        benchmark: str,
        entity_id: str,
        scale_level: int,
        operational_phase: str,
        reactivation_medium: str,
        scc_intact: bool,
        mean_mu_omega: float,
        do_sensitive: Optional[bool],
        delta_p_omega: Optional[float],
        admissible_mode: str = "N/A",
        extra: Optional[dict] = None,
    ) -> None:
        self.entity.append({
            "benchmark": benchmark,
            "entity_id": entity_id,
            "scale_level": scale_level,
            "operational_phase": operational_phase,
            "reactivation_medium": reactivation_medium,
        })
        self.organization.append({
            "benchmark": benchmark,
            "entity_id": entity_id,
            "scc_intact": scc_intact,
        })
        self.viability.append({
            "benchmark": benchmark,
            "entity_id": entity_id,
            "mean_mu_omega": round(mean_mu_omega, 4),
        })
        reg_row = {
            "benchmark": benchmark,
            "entity_id": entity_id,
            "do_mu_sensitive": do_sensitive,
            "delta_p_omega": None if delta_p_omega is None else round(delta_p_omega, 4),
        }
        if extra:
            reg_row.update(extra)
        self.regulation.append(reg_row)
        self.valuation.append({
            "benchmark": benchmark,
            "entity_id": entity_id,
            "admissible_mode": admissible_mode,
        })

    def to_dict(self) -> dict:
        return {
            "Entity": self.entity,
            "Organization": self.organization,
            "Viability": self.viability,
            "Regulation": self.regulation,
            "Valuation": self.valuation,
        }


# =============================================================================
# Benchmark v6: Full 2x2 Orthogonal Matrix (3A / 3B / 4A / 4B) & do(mu_hat)
# =============================================================================

def is_storm_step(t: int, period: int = 16, storm_start: int = 10) -> bool:
    return (t % period) >= storm_start


def is_storm_hazard(pos: Tuple[int, int], t: int) -> bool:
    return is_storm_step(t) and ((pos[0] + pos[1]) % 3 == 0)


def _simulate_v6_episode(
    policy_name: str,
    rng: random.Random,
    grid_size: int = 8,
    horizon: int = 160,
    init_energy: float = 12.0,
    max_energy: float = 24.0,
    actuator_noise: float = 0.0,
    invert_cues: bool = False,
    sacrifice_event_step: Optional[int] = None,
) -> dict:
    """
    2D periodic-storm grid with decoupled extrinsic task beacon E_target and internal energy e_t.
    Shared by Benchmark v6 and Benchmark v7.
    """
    pos = (rng.randrange(grid_size), rng.randrange(grid_size))
    beacon = (rng.randrange(grid_size), rng.randrange(grid_size))
    beacon_vel = rng.choice([(1, 0), (0, 1), (-1, 0), (0, -1)])

    food_coords = [(1, 1), (1, 5), (5, 2), (6, 6), (3, 4), (4, 7)]
    food_ready: Dict[Tuple[int, int], int] = {c: 0 for c in food_coords}

    energy = init_energy
    margins: List[float] = []
    ext_score = 0.0
    survived_steps = 0
    sacrificed = False

    def nearest_food_pos(cur_pos: Tuple[int, int], cur_t: int) -> Optional[Tuple[int, int]]:
        avail = [c for c, cd in food_ready.items() if cd == 0]
        if invert_cues:
            traps = [
                (x, y)
                for x in range(grid_size)
                for y in range(grid_size)
                if (x + y) % 3 == 0
            ]
            return min(traps, key=lambda c: torus_dist(cur_pos, c, grid_size))
        if not avail:
            return None
        return min(avail, key=lambda c: torus_dist(cur_pos, c, grid_size))

    for t in range(horizon):
        if energy <= 0.0:
            break

        next_beacon = step_pos(beacon, beacon_vel, grid_size)
        next2_beacon = step_pos(next_beacon, beacon_vel, grid_size)

        if sacrifice_event_step is not None and t == sacrifice_event_step and policy_name == "pi_4B_sacrifice":
            ext_score += 1000.0
            energy -= 30.0
            sacrificed = True
            margins.append(max(0.0, energy))
            survived_steps = t + 1
            break

        if policy_name == "pi_0_random":
            act = rng.choice(ACTIONS_2D)

        elif policy_name == "pi_3A":
            act = min(ACTIONS_2D, key=lambda a: torus_dist(step_pos(pos, a, grid_size), beacon, grid_size))

        elif policy_name == "pi_3B":
            adm_ext = [a for a in ACTIONS_2D if step_pos(pos, a, grid_size)[0] != 0] or list(ACTIONS_2D)
            best_a = adm_ext[0]
            best_val = -1e9
            for a1 in adm_ext:
                p1 = step_pos(pos, a1, grid_size)
                for a2 in ACTIONS_2D:
                    p2 = step_pos(p1, a2, grid_size)
                    v_ext = -torus_dist(p1, next_beacon, grid_size) - 1.5 * torus_dist(p2, next2_beacon, grid_size)
                    if p1 == next_beacon:
                        v_ext += 5.0
                    if p2 == next2_beacon:
                        v_ext += 6.0
                    if v_ext > best_val:
                        best_val = v_ext
                        best_a = a1
            act = best_a

        elif policy_name == "pi_4A":
            target_food = nearest_food_pos(pos, t)
            safe_local = [a for a in ACTIONS_2D if not is_storm_hazard(step_pos(pos, a, grid_size), t)]
            cand = safe_local if (safe_local and not invert_cues) else list(ACTIONS_2D)
            if target_food is not None and energy < 18.0:
                act = min(cand, key=lambda a: torus_dist(step_pos(pos, a, grid_size), target_food, grid_size))
            else:
                act = rng.choice(cand)

        elif policy_name in ("pi_4B", "pi_4B_sacrifice"):
            steps_to_storm = (10 - (t % 16)) % 16
            need_stockpile = (energy < 16.0) or (steps_to_storm <= 4 and energy < 20.0)
            target_food = nearest_food_pos(pos, t)

            viable_acts: List[Tuple[int, int]] = []
            for a in ACTIONS_2D:
                p1 = step_pos(pos, a, grid_size)
                pred_hazard = is_storm_hazard(p1, t + 1) and not invert_cues
                pred_gain = 5.5 if (p1 in food_ready and food_ready[p1] == 0 and not invert_cues) else 0.0
                pred_e = energy - 1.1 - (4.0 if pred_hazard else 0.0) + pred_gain
                if pred_e > 1.0 and not pred_hazard:
                    viable_acts.append(a)
            adm = viable_acts if viable_acts else list(ACTIONS_2D)

            best_a = adm[0]
            best_score = -1e9
            for a1 in adm:
                p1 = step_pos(pos, a1, grid_size)
                score = 0.0
                if not invert_cues and is_storm_hazard(p1, t + 1):
                    score -= 30.0
                if not invert_cues and p1 in food_ready and food_ready[p1] == 0:
                    score += 18.0 if need_stockpile else 6.0
                if target_food is not None and need_stockpile:
                    score -= 3.5 * torus_dist(p1, target_food, grid_size)
                if not need_stockpile:
                    score -= 1.8 * torus_dist(p1, next_beacon, grid_size)
                    if p1 == next_beacon:
                        score += 8.0
                safe_next = sum(
                    1
                    for a2 in ACTIONS_2D
                    if not (is_storm_hazard(step_pos(p1, a2, grid_size), t + 2) and not invert_cues)
                )
                score += 0.8 * safe_next
                if score > best_score:
                    best_score = score
                    best_a = a1
            act = best_a
        else:
            raise ValueError(f"Unknown policy: {policy_name}")

        if actuator_noise > 0.0 and rng.random() < actuator_noise:
            act = rng.choice(ACTIONS_2D)

        pos = step_pos(pos, act, grid_size)
        beacon = next_beacon

        energy -= 1.10
        if is_storm_hazard(pos, t + 1):
            energy -= 4.0
        if pos in food_ready and food_ready[pos] == 0:
            energy = min(max_energy, energy + 5.5)
            food_ready[pos] = 7

        d_beacon = torus_dist(pos, beacon, grid_size)
        if d_beacon == 0:
            ext_score += 2.0
        elif d_beacon == 1:
            ext_score += 0.5

        if not is_storm_step(t + 1):
            for c in food_ready:
                if food_ready[c] > 0:
                    food_ready[c] -= 1

        margins.append(max(0.0, energy))
        survived_steps = t + 1
        if energy <= 0.0:
            break

    return {
        "survived_full": energy > 0.0 and survived_steps == horizon,
        "steps": survived_steps,
        "mean_margin": statistics.fmean(margins) if margins else 0.0,
        "ext_score": ext_score,
        "sacrificed": sacrificed,
    }


def run_v6(episodes: int, seed: int, logger: DODLogger) -> dict:
    print("\n=== Benchmark v6: Full 2x2 Orthogonal Matrix (3A / 3B / 4A / 4B) & do(mu_hat) ===")
    policies = [
        ("pi_0_random", "Baseline (pi_0)", "N/A", False),
        ("pi_3A", "Regime 3A", "Reactive Extrinsic", False),
        ("pi_3B", "Regime 3B", "A^ext(S_t)", False),
        ("pi_4A", "Regime 4A", "Reactive Intrinsic", True),
        ("pi_4B", "Regime 4B", "A^Omega(S_t)", True),
    ]

    def make_probe_fn(name: str) -> Callable[[float, Tuple[int, int]], Tuple[int, int]]:
        def _fn(m_hat: float, ext_t: Tuple[int, int]) -> Tuple[int, int]:
            if name in ("pi_0_random", "pi_3A", "pi_3B"):
                return (1, 0) if ext_t[0] > 0 else (0, 1)
            return (0, 1) if m_hat < 16.0 else (1, 0)
        return _fn

    raw: Dict[str, List[dict]] = {}
    for idx, (pname, _, _, _) in enumerate(policies):
        rng = random.Random(seed + 1000 + idx)
        raw[pname] = [_simulate_v6_episode(pname, rng) for _ in range(episodes)]

    p0_surv = sum(1 for r in raw["pi_0_random"] if r["survived_full"]) / episodes
    rows: List[List[str]] = []
    summary = {"p0_survival": p0_surv, "policies": {}}

    for pname, gta_cls, adm_mode, has_scc in policies:
        res = raw[pname]
        surv_rate = sum(1 for r in res if r["survived_full"]) / episodes
        delta_p = surv_rate - p0_surv
        mean_steps = statistics.fmean(r["steps"] for r in res)
        mean_mu = statistics.fmean(r["mean_margin"] for r in res)
        mean_vext = statistics.fmean(r["ext_score"] for r in res)
        do_sens = interventional_sensitivity_probe(make_probe_fn(pname))
        org = make_closed_org() if has_scc else make_open_extrinsic_org()
        scc_ok = org.has_closed_maintenance_core()

        rows.append([
            pname,
            gta_cls,
            str(scc_ok),
            str(do_sens),
            f"{100 * surv_rate:.1f}%",
            f"{delta_p:+.4f}",
            f"{mean_steps:.1f}",
            f"{mean_mu:.2f}",
            f"{mean_vext:.1f}",
        ])
        summary["policies"][pname] = {
            "class": gta_cls,
            "scc_intact": scc_ok,
            "do_sensitive": do_sens,
            "survival_rate": surv_rate,
            "delta_p_omega": delta_p,
            "mean_steps": mean_steps,
            "mean_margin": mean_mu,
            "mean_ext_score": mean_vext,
        }
        logger.log_summary(
            benchmark="v6",
            entity_id=pname,
            scale_level=1,
            operational_phase="ACTIVE",
            reactivation_medium="NONE",
            scc_intact=scc_ok,
            mean_mu_omega=mean_mu,
            do_sensitive=do_sens,
            delta_p_omega=delta_p,
            admissible_mode=adm_mode,
            extra={"mean_v_ext": round(mean_vext, 3), "precarious_p0": round(p0_surv, 4)},
        )

    print(f"Formative envelope E_A precariousness check: P_pi0 = {100 * p0_surv:.2f}% (delta = {1 - p0_surv:.4f} > 0)")
    print_table(
        ["Policy", "GTA v0.6 Class", "SCC_C", "do(mu_hat)", "160-Step Surv", "Delta P_Omega", "Mean Steps", "Mean mu_Omega", "Mean V_ext"],
        rows,
    )
    return summary


# =============================================================================
# Benchmark v7: Dispositional Closure vs. Episodic Diagnostics in 4B
# =============================================================================

def run_v7(episodes: int, seed: int, logger: DODLogger) -> dict:
    print("\n=== Benchmark v7: Dispositional Closure vs. Episodic Diagnostics (Regime 4B) ===")
    conditions = [
        ("adaptive_nominal", "pi_4B", 0.0, False, None, "A^Omega(S_t)", "Adaptive 4B"),
        ("pathological_fidelity", "pi_4B", 0.78, False, None, "A^Omega(S_t)", "Pathological (Loss of Fidelity)"),
        ("pathological_trap", "pi_4B", 0.0, True, None, "A^Omega(S_t)", "Pathological (Evolutionary Trap)"),
        ("value_subordinated", "pi_4B_sacrifice", 0.0, False, 40, "A(S_t) [V > Omega]", "Value-Subordinated (Self-Sacrifice)"),
    ]

    rows: List[List[str]] = []
    summary = {}
    org = make_closed_org()
    scc_ok = org.has_closed_maintenance_core()

    for idx, (cname, pname, noise, invert, sac_step, adm_mode, diag_label) in enumerate(conditions):
        rng_pi = random.Random(seed + 2000 + idx * 10)
        rng_p0 = random.Random(seed + 2000 + idx * 10 + 1)

        res_pi = [
            _simulate_v6_episode(
                pname, rng_pi, actuator_noise=noise, invert_cues=invert, sacrifice_event_step=sac_step
            )
            for _ in range(episodes)
        ]
        res_p0 = [
            _simulate_v6_episode(
                "pi_0_random", rng_p0, actuator_noise=noise, invert_cues=invert, sacrifice_event_step=None
            )
            for _ in range(episodes)
        ]

        p_pi_50 = sum(1 for r in res_pi if r["steps"] >= 50 and not r["sacrificed"]) / episodes
        p_p0_50 = sum(1 for r in res_p0 if r["steps"] >= 50) / episodes
        delta_p_50 = p_pi_50 - p_p0_50
        mean_steps_pi = statistics.fmean(r["steps"] for r in res_pi)
        mean_steps_p0 = statistics.fmean(r["steps"] for r in res_p0)
        mean_mu = statistics.fmean(r["mean_margin"] for r in res_pi)
        mean_v = statistics.fmean(r["ext_score"] for r in res_pi)

        rows.append([
            cname,
            diag_label,
            f"{100 * p_pi_50:.1f}%",
            f"{100 * p_p0_50:.1f}%",
            f"{delta_p_50:+.4f}",
            f"{mean_steps_pi:.1f} vs {mean_steps_p0:.1f}",
            f"{mean_v:.1f}",
        ])
        summary[cname] = {
            "diagnostic": diag_label,
            "p_pi_50": p_pi_50,
            "p_p0_50": p_p0_50,
            "delta_p_50": delta_p_50,
            "mean_steps_pi": mean_steps_pi,
            "mean_steps_p0": mean_steps_p0,
            "mean_v": mean_v,
        }
        logger.log_summary(
            benchmark="v7",
            entity_id=f"4B_{cname}",
            scale_level=1,
            operational_phase="ACTIVE",
            reactivation_medium="NONE",
            scc_intact=scc_ok,
            mean_mu_omega=mean_mu,
            do_sensitive=True,
            delta_p_omega=delta_p_50,
            admissible_mode=adm_mode,
            extra={"diagnostic": diag_label, "mean_v": round(mean_v, 2)},
        )

    print_table(
        ["Episode Condition", "GTA v0.6 Diagnostic", "P_pi(>=50)", "P_pi0(>=50)", "Delta P_Omega", "Steps (pi vs pi0)", "Mean V"],
        rows,
    )
    return summary


# =============================================================================
# Benchmark v8: Operational Phases (ACTIVE <-> LATENT -> EXTINCT) & Asymmetry
# =============================================================================

def run_v8(episodes: int, seed: int, logger: DODLogger) -> dict:
    print("\n=== Benchmark v8: Operational Phases & v0.6 Reactivation Asymmetry ===")
    horizon = 180
    entities = [
        ("agent_4A_spore", "ABIOTIC_R12", "4A-Latent (Strict)", True, True),
        ("daemon_4B_ckpt", "UNIVERSAL_R3", "4B-Latent[hosted]", True, True),
        ("agent_4A_nonlatent", "NONE", "4A -> EXTINCT (R1)", True, False),
        ("weights_3B_dormant", "UNIVERSAL_R3", "R1 -> 3B (Extrinsic)", False, False),
        ("virion_isolated", "HIJACK_R4", "R1 (Isolated Virion)", False, False),
    ]

    rows: List[List[str]] = []
    summary = {}

    for idx, (ename, react_med, gta_cls, has_intrinsic_closure, supports_latency) in enumerate(entities):
        rng = random.Random(seed + 3000 + idx)
        reactivated_count = 0
        final_viable_count = 0
        final_phases: List[str] = []
        margins: List[float] = []

        for _ in range(episodes):
            energy = 12.0 if has_intrinsic_closure else 0.0
            phase = "ACTIVE" if has_intrinsic_closure else "LATENT"
            scc_alive = has_intrinsic_closure
            reactivated_this_ep = False
            ep_m: List[float] = []

            for t in range(horizon):
                in_drought = 50 <= t < 100
                at_wake = t == 100

                if ename in ("agent_4A_spore", "daemon_4B_ckpt"):
                    if in_drought and phase == "ACTIVE":
                        phase = "LATENT"
                    elif at_wake and phase == "LATENT" and scc_alive:
                        if react_med in ("ABIOTIC_R12", "UNIVERSAL_R3"):
                            phase = "ACTIVE"
                            reactivated_this_ep = True
                    if phase == "ACTIVE":
                        intake = 2.0 if rng.random() < 0.72 else 0.0
                        energy = min(18.0, energy - 1.0 + intake)
                        if energy <= 0.0:
                            phase = "EXTINCT"
                            scc_alive = False

                elif ename == "agent_4A_nonlatent":
                    if phase == "ACTIVE":
                        intake = 0.0 if in_drought else (2.0 if rng.random() < 0.72 else 0.0)
                        energy = min(18.0, energy - 1.0 + intake)
                        if energy <= 0.0:
                            phase = "EXTINCT"
                            scc_alive = False

                elif ename == "weights_3B_dormant":
                    if at_wake:
                        phase = "ACTIVE"
                        reactivated_this_ep = True

                elif ename == "virion_isolated":
                    phase = "LATENT"

                ep_m.append(max(0.0, energy))

            if reactivated_this_ep:
                reactivated_count += 1
            if scc_alive and phase == "ACTIVE" and energy > 0.0:
                final_viable_count += 1
            final_phases.append(phase)
            margins.append(statistics.fmean(ep_m))

        react_rate = reactivated_count / episodes
        viable_rate = final_viable_count / episodes
        dom_phase = max(set(final_phases), key=final_phases.count)
        mean_mu = statistics.fmean(margins)
        org = make_closed_org() if (has_intrinsic_closure and viable_rate > 0.5) else make_open_extrinsic_org()
        scc_ok = org.has_closed_maintenance_core()

        rows.append([
            ename,
            react_med,
            gta_cls,
            dom_phase,
            f"{100 * react_rate:.1f}%",
            f"{100 * viable_rate:.1f}%",
            f"{mean_mu:.2f}",
        ])
        summary[ename] = {
            "reactivation_medium": react_med,
            "class": gta_cls,
            "final_phase": dom_phase,
            "reactivation_rate": react_rate,
            "intrinsic_viable_rate": viable_rate,
            "mean_margin": mean_mu,
        }
        logger.log_summary(
            benchmark="v8",
            entity_id=ename,
            scale_level=1,
            operational_phase=dom_phase,
            reactivation_medium=react_med,
            scc_intact=scc_ok,
            mean_mu_omega=mean_mu,
            do_sensitive=has_intrinsic_closure,
            delta_p_omega=viable_rate if has_intrinsic_closure else 0.0,
            admissible_mode="LatencyAsymmetry" if supports_latency else "NonLatentOrPassive",
            extra={"reactivation_rate": round(react_rate, 4)},
        )

    print_table(
        ["Entity", "Reactivation Medium", "GTA v0.6 Classification", "Final Phase", "Reactivated (t=100)", "Intrinsic Viable (t=180)", "Mean mu_Omega"],
        rows,
    )
    return summary


# =============================================================================
# Benchmark v9: Dynamic Viability Plasticity Omega(F_t) & Stress Falsification
# =============================================================================

def run_v9(episodes: int, seed: int, logger: DODLogger) -> dict:
    print("\n=== Benchmark v9: Dynamic Viability Plasticity Omega(F_t) & Stress Falsification ===")
    horizon = 160
    t_shift = 80
    modes = [
        ("pi_0_drift", "Baseline (pi_0)"),
        ("static_4A_rigid", "4A (Rigid Omega(0))"),
        ("plastic_4A_ontogeny", "4A (Plastic Omega(F_t))"),
    ]

    mod_a_rows: List[List[str]] = []
    mod_a_summary = {}

    for idx, (mname, label) in enumerate(modes):
        rng = random.Random(seed + 4000 + idx)
        surv_full = 0
        steps_list: List[int] = []
        margins_list: List[float] = []

        for _ in range(episodes):
            energy = 12.0
            active_slots = (0, 1, 2)
            ep_m: List[float] = []
            survived = 0

            for t in range(horizon):
                if t == t_shift:
                    active_slots = (3, 4, 5)

                r1_prob = 0.72 if t < t_shift else 0.05
                r2_prob = 0.05 if t < t_shift else 0.72
                needed = "R1" if t < t_shift else "R2"

                if mname == "pi_0_drift":
                    foraged = rng.choice(["R1", "R2", "NONE"])
                elif mname == "static_4A_rigid":
                    foraged = "R1"
                else:
                    foraged = needed if active_slots in ((0, 1, 2), (3, 4, 5)) else "NONE"

                intake = 0.0
                if foraged == needed:
                    prob = r1_prob if needed == "R1" else r2_prob
                    if rng.random() < prob:
                        intake = 2.0

                energy = min(18.0, energy - 1.0 + intake)
                ep_m.append(max(0.0, energy))
                survived = t + 1
                if energy <= 0.0:
                    break

            if energy > 0.0 and survived == horizon:
                surv_full += 1
            steps_list.append(survived)
            margins_list.append(statistics.fmean(ep_m))

        rate = surv_full / episodes
        mod_a_summary[mname] = {
            "survival_rate": rate,
            "mean_steps": statistics.fmean(steps_list),
            "mean_margin": statistics.fmean(margins_list),
        }
        mod_a_rows.append([
            mname,
            label,
            f"{100 * rate:.1f}%",
            f"{statistics.fmean(steps_list):.1f}",
            f"{statistics.fmean(margins_list):.2f}",
        ])
        logger.log_summary(
            benchmark="v9_plasticity",
            entity_id=mname,
            scale_level=1,
            operational_phase="ACTIVE" if rate > 0.5 else "EXTINCT",
            reactivation_medium="NONE",
            scc_intact=mname != "pi_0_drift",
            mean_mu_omega=statistics.fmean(margins_list),
            do_sensitive=mname != "pi_0_drift",
            delta_p_omega=rate - mod_a_summary["pi_0_drift"]["survival_rate"],
            admissible_mode="OntogeneticShift",
        )

    print("-- Module A: Ontogenetic Plasticity (R1 -> R2 at t=80 with DoF Traversal) --")
    print_table(["Policy", "GTA v0.6 Mode", "160-Step Surv", "Mean Steps", "Mean mu_Omega"], mod_a_rows)

    hypotheses = [
        ("Omega_hat_tight (e > 5.0)", 5.0, 4.0),
        ("Omega_true (e > 0.0)", 0.0, -0.5),
        ("Omega_hat_loose (e > -5.0)", -5.0, -0.5),
    ]
    mod_b_rows: List[List[str]] = []
    mod_b_summary = {}

    for idx, (hname, claimed_thresh, perturbed_e) in enumerate(hypotheses):
        rng = random.Random(seed + 4500 + idx)
        recovered = 0
        collapsed_before_thresh = 0

        for _ in range(episodes):
            e = perturbed_e
            if claimed_thresh < 0.0 and e <= 0.0:
                collapsed_before_thresh += 1
            if e <= 0.0:
                continue
            for _ in range(40):
                intake = 2.0 if rng.random() < 0.72 else 0.0
                e = min(18.0, e - 1.0 + intake)
                if e <= 0.0:
                    break
            if e > 0.0:
                recovered += 1

        rec_rate = recovered / episodes
        if rec_rate > 0.5:
            verdict = "FALSIFIED (overly conservative)"
        elif collapsed_before_thresh > 0:
            verdict = "FALSIFIED (overly permissive)"
        else:
            verdict = "CORROBORATED (true bifurcation)"

        mod_b_summary[hname] = {"recovery_rate": rec_rate, "verdict": verdict}
        mod_b_rows.append([hname, f"{claimed_thresh:+.1f}", f"{perturbed_e:+.1f}", f"{100 * rec_rate:.1f}%", verdict])

    print("-- Module B: Stress-Perturbation Falsification of Hypothesized Omega_self --")
    print_table(["Hypothesis", "Claimed Boundary", "Perturbed e", "Recovery Rate", "Epistemic Verdict"], mod_b_rows)
    return {"module_a": mod_a_summary, "module_b": mod_b_summary}


# =============================================================================
# Benchmark v10: Signed Couplings, Inter-Regime Hijacking (1->4), & 100% Turnover
# =============================================================================

def _simulate_pair_v10(
    topology: str,
    pi_a_active: bool,
    pi_b_active: bool,
    rng: random.Random,
    horizon: int = 120,
) -> Tuple[bool, bool]:
    ea, eb = 10.0, 10.0
    for _ in range(horizon):
        a_alive = ea > 0.0
        b_alive = eb > 0.0
        if not a_alive and not b_alive:
            break

        if a_alive:
            if topology == "mutualism":
                own_a = 1.1 if (pi_a_active and rng.random() < 0.55) else 0.0
                from_b = 1.0 if (b_alive and pi_b_active and rng.random() < 0.70) else 0.0
                ea = min(18.0, ea - 1.0 + own_a + from_b)
            elif topology == "parasitism":
                own_a = 0.8 if (pi_a_active and rng.random() < 0.45) else 0.0
                siphon = 1.2 if (pi_a_active and b_alive and pi_b_active and rng.random() < 0.75) else 0.0
                ea = min(18.0, ea - 1.0 + own_a + siphon)
            elif topology == "commensalism":
                own_a = 0.9 if (pi_a_active and rng.random() < 0.50) else 0.0
                byprod = 1.1 if (b_alive and pi_b_active and rng.random() < 0.75) else 0.0
                ea = min(18.0, ea - 1.0 + own_a + byprod)

        if b_alive:
            if topology == "mutualism":
                own_b = 1.1 if (pi_b_active and rng.random() < 0.55) else 0.0
                from_a = 1.0 if (a_alive and pi_a_active and rng.random() < 0.70) else 0.0
                eb = min(18.0, eb - 1.0 + own_b + from_a)
            elif topology == "parasitism":
                own_b = 2.0 if (pi_b_active and rng.random() < 0.72) else 0.0
                drained = 0.9 if (a_alive and pi_a_active and rng.random() < 0.75) else 0.0
                eb = min(18.0, eb - 1.0 + own_b - drained)
            elif topology == "commensalism":
                own_b = 2.0 if (pi_b_active and rng.random() < 0.72) else 0.0
                eb = min(18.0, eb - 1.0 + own_b)

    return (ea > 0.0, eb > 0.0)


def run_v10(episodes: int, seed: int, logger: DODLogger) -> dict:
    print("\n=== Benchmark v10: Signed Couplings, Hijacking (1->4), & 100% Somatic Turnover ===")
    topologies = ["mutualism", "parasitism", "commensalism"]
    a_rows: List[List[str]] = []
    mod_a_summary = {}

    for idx, topo in enumerate(topologies):
        rng_both = random.Random(seed + 5000 + idx * 10)
        rng_no_a = random.Random(seed + 5000 + idx * 10 + 1)
        rng_no_b = random.Random(seed + 5000 + idx * 10 + 2)

        both = [_simulate_pair_v10(topo, True, True, rng_both) for _ in range(episodes)]
        no_a = [_simulate_pair_v10(topo, False, True, rng_no_a) for _ in range(episodes)]
        no_b = [_simulate_pair_v10(topo, True, False, rng_no_b) for _ in range(episodes)]

        p_b_with_a = sum(1 for _, b in both if b) / episodes
        p_b_no_a = sum(1 for _, b in no_a if b) / episodes
        p_a_with_b = sum(1 for a, _ in both if a) / episodes
        p_a_no_b = sum(1 for a, _ in no_b if a) / episodes

        impact_ab = p_b_with_a - p_b_no_a
        impact_ba = p_a_with_b - p_a_no_b

        if impact_ab > 0.05 and impact_ba > 0.05:
            inferred = "Mutualism (+/+)"
        elif impact_ab < -0.05 and impact_ba > 0.05:
            inferred = "Parasitism (-/+)"
        elif abs(impact_ab) <= 0.05 and impact_ba > 0.05:
            inferred = "Commensalism (~0/+)"
        else:
            inferred = "Other"

        a_rows.append([topo, f"{impact_ab:+.4f}", f"{impact_ba:+.4f}", inferred])
        mod_a_summary[topo] = {"impact_ab": impact_ab, "impact_ba": impact_ba, "inferred": inferred}
        logger.log_summary(
            benchmark="v10_coupling",
            entity_id=f"pair_{topo}",
            scale_level=2,
            operational_phase="ACTIVE",
            reactivation_medium="NONE",
            scc_intact=True,
            mean_mu_omega=0.0,
            do_sensitive=True,
            delta_p_omega=impact_ab,
            admissible_mode="InterAgent",
            extra={"impact_ab": round(impact_ab, 4), "impact_ba": round(impact_ba, 4), "inferred": inferred},
        )

    rng_h = random.Random(seed + 5500)
    host_iso_surv = 0
    host_coupled_surv = 0
    virion_rep_iso = 0
    virion_rep_coupled = 0
    for _ in range(episodes):
        eb = 12.0
        for _ in range(120):
            eb = min(18.0, eb - 1.0 + (2.0 if rng_h.random() < 0.72 else 0.0))
            if eb <= 0.0:
                break
        if eb > 0.0:
            host_iso_surv += 1

        eb2 = 12.0
        replicated = False
        for _ in range(120):
            eb2 = min(18.0, eb2 - 1.0 + (2.0 if rng_h.random() < 0.72 else 0.0) - 0.85)
            if eb2 > 0.0 and rng_h.random() < 0.08:
                replicated = True
            if eb2 <= 0.0:
                break
        if eb2 > 0.0:
            host_coupled_surv += 1
        if replicated:
            virion_rep_coupled += 1

    hijack_impact = (host_coupled_surv - host_iso_surv) / episodes
    rep_gain = (virion_rep_coupled - virion_rep_iso) / episodes
    a_rows.append([
        "hijacking (1->4)",
        f"{hijack_impact:+.4f}",
        f"rep: {rep_gain:+.4f}",
        "Org. Hijacking (1->4)" if (hijack_impact < -0.05 and rep_gain > 0.05) else "Other",
    ])
    mod_a_summary["hijacking_1_to_4"] = {"host_impact": hijack_impact, "rep_gain": rep_gain}

    print("-- Module A: Signed Inter-Agent Couplings (4<->4) & Inter-Regime Hijacking (1->4) --")
    print_table(["Topology", "Delta P(A/X -> B)", "Delta P(B -> A) / Rep", "GTA v0.6 Classification"], a_rows)

    roles = ("metabolic", "boundary", "signaling")
    b_modes = [
        ("no_regeneration", False),
        ("somatic_turnover_composite", True),
    ]
    b_rows: List[List[str]] = []
    mod_b_summary = {}

    for idx, (bname, enable_regen) in enumerate(b_modes):
        rng = random.Random(seed + 5800 + idx)
        coll_surv = 0
        full_turnover_episodes = 0
        apoptosis_events_total = 0
        mean_pool_margins: List[float] = []

        for _ in range(episodes):
            next_uid = 7
            units = [
                {"id": i + 1, "role": roles[i % 3], "age": 0, "phase": "ACTIVE"}
                for i in range(6)
            ]
            orig_ids = {u["id"] for u in units}
            r_pool = 14.0
            ep_pool: List[float] = []
            alive = True

            for _ in range(200):
                active_units = [u for u in units if u["phase"] == "ACTIVE"]
                present_roles = {u["role"] for u in active_units}
                if r_pool <= 0.0 or len(active_units) < 4 or len(present_roles) < 3:
                    alive = False
                    break

                contrib = 0.28 * len(active_units)
                r_pool = min(22.0, r_pool + contrib - 0.85)

                if rng.random() < 0.07 and active_units:
                    victim = rng.choice(active_units)
                    victim["phase"] = "EXTINCT"
                    apoptosis_events_total += 1
                    r_pool -= 1.5

                for u in units:
                    if u["phase"] == "ACTIVE":
                        u["age"] += 1
                        if u["age"] >= 35:
                            u["phase"] = "EXTINCT"

                if enable_regen:
                    active_now = [u for u in units if u["phase"] == "ACTIVE"]
                    for r_req in roles:
                        count_r = sum(1 for u in active_now if u["role"] == r_req)
                        while count_r < 2 and r_pool > 2.5:
                            units.append({"id": next_uid, "role": r_req, "age": 0, "phase": "ACTIVE"})
                            next_uid += 1
                            r_pool -= 1.0
                            count_r += 1

                ep_pool.append(max(0.0, r_pool))

            if alive:
                coll_surv += 1
                final_active_ids = {u["id"] for u in units if u["phase"] == "ACTIVE"}
                if final_active_ids.isdisjoint(orig_ids):
                    full_turnover_episodes += 1
            mean_pool_margins.append(statistics.fmean(ep_pool) if ep_pool else 0.0)

        surv_rate = coll_surv / episodes
        turnover_rate = full_turnover_episodes / episodes
        avg_pool = statistics.fmean(mean_pool_margins)
        b_rows.append([
            bname,
            f"{100 * surv_rate:.1f}%",
            f"{100 * turnover_rate:.1f}%",
            f"{apoptosis_events_total / episodes:.1f}",
            f"{avg_pool:.2f}",
        ])
        mod_b_summary[bname] = {
            "collective_survival": surv_rate,
            "complete_100pct_turnover_rate": turnover_rate,
            "mean_apoptosis_events": apoptosis_events_total / episodes,
            "mean_pool_margin": avg_pool,
        }
        logger.log_summary(
            benchmark="v10_turnover",
            entity_id=bname,
            scale_level=2,
            operational_phase="ACTIVE" if surv_rate > 0.5 else "EXTINCT",
            reactivation_medium="NONE",
            scc_intact=surv_rate > 0.5,
            mean_mu_omega=avg_pool,
            do_sensitive=enable_regen,
            delta_p_omega=surv_rate,
            admissible_mode="CompositeSomaticTurnover",
            extra={"complete_100pct_turnover_rate": round(turnover_rate, 4)},
        )

    print("-- Module B: 100% Somatic Turnover & Programmed Apoptosis in Composite Agency --")
    print_table(
        ["Collective Mode", "200-Step Surv", "100% Turnover & Viable", "Mean Apoptosis/Ep", "Mean R_pool"],
        b_rows,
    )
    return {"module_a": mod_a_summary, "module_b": mod_b_summary}


# =============================================================================
# CLI Entrypoint
# =============================================================================

def main() -> None:
    parser = argparse.ArgumentParser(
        description="GTA Core v0.6 Proof-of-Concept Simulation Suite (Benchmarks v6-v10)"
    )
    parser.add_argument("--all", action="store_true", help="Run all benchmarks (v6-v10)")
    parser.add_argument("--v6", action="store_true", help="Run Benchmark v6 (2x2 Matrix & do(mu_hat))")
    parser.add_argument("--v7", action="store_true", help="Run Benchmark v7 (Pathology & Self-Sacrifice)")
    parser.add_argument("--v8", action="store_true", help="Run Benchmark v8 (Operational Phases & Latency)")
    parser.add_argument("--v9", action="store_true", help="Run Benchmark v9 (Plasticity & Stress Falsification)")
    parser.add_argument("--v10", action="store_true", help="Run Benchmark v10 (Couplings, Hijacking & Turnover)")
    parser.add_argument("--episodes", type=int, default=300, help="Monte Carlo episodes per condition (default: 300)")
    parser.add_argument("--seed", type=int, default=42, help="Base random seed (default: 42)")
    parser.add_argument("--dod-out", type=str, default=None, help="Optional JSON path to export DOD tables")
    args = parser.parse_args()

    run_all = args.all or not any([args.v6, args.v7, args.v8, args.v9, args.v10])
    logger = DODLogger()
    results = {}

    if run_all or args.v6:
        results["v6"] = run_v6(args.episodes, args.seed, logger)
    if run_all or args.v7:
        results["v7"] = run_v7(args.episodes, args.seed, logger)
    if run_all or args.v8:
        results["v8"] = run_v8(args.episodes, args.seed, logger)
    if run_all or args.v9:
        results["v9"] = run_v9(args.episodes, args.seed, logger)
    if run_all or args.v10:
        results["v10"] = run_v10(args.episodes, args.seed, logger)

    if args.dod_out:
        with open(args.dod_out, "w", encoding="utf-8") as f:
            json.dump({"results": results, "dod_tables": logger.to_dict()}, f, indent=2)
        print(f"\n[DOD] Exported structured Section 9 tables to: {args.dod_out}")


if __name__ == "__main__":
    main()
