### GTA Core v0.6 — Proof-of-Concept Simulation Benchmarks & Validation Roadmap

**Associated Specification:** `GTA - General Theory of Agency Core v0.6.md` (Hardened Formal Core — Pre-Publication)  
**Lean Complement:** `lean/GTA/Core.lean` (`GTA_Core_v0.6.lean`, 12 structural theorems in pure Lean 4; the build fails at Theorem 11, on which Theorem 12 depends)  
**Baseline Scripts (not in the repository):** `atg_viability_sim.py` (v1), `atg_viability_sim_v2.py` (v2), `atg_viability_sim_v3.py` (v3), `atg_viability_sim_v4.py` (v4), `atg_collective_sim_v5.py` (v5)  
**Implemented Extension Suite (Ready for Local Execution):** `benchmarks/gta_benchmarks_v6_v10.py` (v6–v10, zero-dependency Python 3.10+ with DOD JSON export)  
**Epistemic Scope:** Illustrative proof-of-concept demonstrations of internal consistency, operationalizability, and formal demarcation under controlled dynamics (aligned with Section 11.3 of GTA Core v0.6 and Bruineberg et al., 2022). *Synthetic execution tables for v6–v10 are intentionally left unpopulated until full local runs are committed to `benchmarks/results/`.*

#### Executive Alignment Summary (v1–v10 against GTA Core v0.6)

| Benchmark | Status | Core GTA v0.6 Construct Demonstrated | Key Metric / Diagnostic |
| ------ | ------ | ------ | ------ |
| **Exp. 1 (v1)** | Reported, not reproducible | Non-trivial precariousness inside formative envelope $\mathcal{E}_A$ ($\mathbb{P}_{\pi_0} \le 1-\delta$) | Saturation of $\Delta \mathbb{P}_{\Omega} = 0$ under zero-precariousness abundance |
| **Exp. 2 (v2)** | Reported, not reproducible | Dispositional viability gain ($\Delta \mathbb{P}_{\Omega} > 0$) against free substrate baseline ($\pi_0$) | $\Delta \mathbb{P}_{\Omega}([11,40]) = +0.7804$ (vs. static) / $+0.6875$ (vs. random) |
| **Exp. 3 (v3)** | Reported, not reproducible | Minimal trajectory history ($\mathcal{H}_t$) without predictive model $P$ or valuation $V$ | Marginal gain in 4A (140.40 → 141.33 steps), motivating Level 2 deliberation |
| **Exp. 4 (v4)** | Reported, not reproducible | Ontological Axis demarcation: **3A** (Extrinsic Regulator) vs. **4A** (Basal Intrinsic Agent) | 3A Temp Error 1.04 with 0.00% self-survival vs. 4A 99.33% self-survival |
| **Exp. 5 (v5)** | Reported, not reproducible | Composite Agency ($\Omega_C$), bidirectional closure, and extractive sub-unit attrition | 0.00% (aggregation) vs. 95.20% (extractive tax) vs. 99.60% (composite) |
| **Bench. 6 (v6)** | Coded (`gta_benchmarks_v6_v10.py`) | Full 2×2 Orthogonal Taxonomy (**3A/3B/4A/4B**), $\operatorname{SCC}_{\mathcal{C}}(\mathcal{G}_t)$, $\operatorname{do}(\hat{\mu}_t)$ probe, and $\mathcal{A}^{\text{ext}}$ vs. $\mathcal{A}^{\Omega}$ | High $V_{\text{ext}}$ in 3B with `do(mu_hat)=False` & $\Delta \mathbb{P}_{\Omega} \le 0$ vs. 4B `do(mu_hat)=True` & $\Delta \mathbb{P}_{\Omega} > 0$ |
| **Bench. 7 (v7)** | Coded (`gta_benchmarks_v6_v10.py`) | Episodic diagnostics in certified 4B: Adaptive, Pathological (fidelity/plasticity), and Value-Subordinated ($V \succ \Omega_{\text{self}}$) | $\Delta \mathbb{P}_{\Omega}(\pi \mid E_t) \le 0$ under noise, sensory trap, or altruistic override $\mathcal{A}(S_t)$ |
| **Bench. 8 (v8)** | Coded (`gta_benchmarks_v6_v10.py`) | Operational Phases ($\phi_t$) & **v0.6 Reactivation Asymmetry** (`ABIOTIC_R12`, `UNIVERSAL_R3`, `HIJACK_R4`) | 4A-Latent (strict) & 4B-Latent[hosted] survive drought; non-latent $\to$ EXTINCT; virion inert |
| **Bench. 9 (v9)** | Coded (`gta_benchmarks_v6_v10.py`) | Dynamic Viability Plasticity ($\Omega_{\text{self}}(t) = \Omega(\mathcal{F}_t)$ + DoF traversal) & Stress-Perturbation Falsification | Plastic 4A survives $R_1 \to R_2$ shift; perturbations falsify $\hat{\Omega}_{\text{tight}}/\hat{\Omega}_{\text{loose}}$ and corroborate $\Omega_{\text{true}}$ |
| **Bench. 10 (v10)** | Coded (`gta_benchmarks_v6_v10.py`) | Signed couplings $\Delta \mathbb{P}_{\Omega}(A \to B)$, **v0.6 Inter-Regime Hijacking (1↪4)**, & **100% Somatic Turnover / Apoptosis** | Mutualism ($+/+$), Parasitism ($-/+$), Commensalism ($\approx 0/+$), Hijacking ($\Delta \mathbb{P}<0$, rep gain $>0$), 100% turnover |

#### Part I: Reported Baseline Proof-of-Concept Suite (v1–v5)

The numerical results below are reported from runs of the Monte Carlo scripts v1–v5, indexed to the hardened notation of **GTA Core v0.6**. They cannot be reproduced from the repository: the scripts are not in it.

##### Experiments 1 & 2: Precariousness of $\mathcal{E}_A$ and Counterfactual Closure (v1 & v2)
* **Setup:** 1D ring grid ($N = 36$ cells), $T = 200$ steps, 300 episodes/policy, $\omega_{\text{self},1}(S_t) = e_t > 0$. `v1` tests zero-precariousness abundance (`regen_rate = 0.22`, no hazards); `v2` tests a qualified precarious envelope (`regen_rate = 0.08`, 12% hazards `-3.5`, cost `1.15/step`).
* **Result v1:** Unmodulated `pi_0_random` survived 100% of episodes ($\mathbb{P}_{\pi_0} = 1.0$, violating Section 4.3's $\delta > 0$ precariousness qualification and saturating $\Delta \mathbb{P}_{\Omega} = 0$).
* **Result v2 (300 Episodes):**

| Policy | GTA v0.6 Classification | Median Survival | Mean Survival | 200-Step Surv | Mean $\mu_{\Omega}$ | $\mathbb{P}(\text{viable } [11,40] \mid S_{10} \in \mathcal{V})$ | $\Delta \mathbb{P}_{\Omega}$ (vs. `pi_0_random`) |
| ------ | ------ | ------ | ------ | ------ | ------ | ------ | ------ |
| `pi_0_static` | Passive baseline ($\pi_{0,\text{static}}$) | 11.0 | 10.88 | 0.00% | 0.33 | 0.00% | -0.0929 |
| `pi_0_random` | Free drift baseline ($\pi_{0,\text{random}}$) | 15.5 | 19.61 | 0.33% | 0.68 | 9.29% | 0.0000 |
| `pi_comp` | **Regime 4A** (Basal Intrinsic Agent) | 200.0 | 140.40 | 59.67% | 11.98 | 78.04% | **+0.6875** (+0.7804 vs. static) |

##### Experiment 3: Local Trajectory History $\mathcal{H}_t$ Without Level 2 Anticipation (v3)
* Adding a 6-step hazard memory buffer (`pi_comp_mem`) to v2 yielded only marginal improvement (140.40 → 141.33 mean steps; 59.67% 200-step survival; $\mu_{\Omega}$ 11.98 → 12.02), showing that local memory without predictive planning ($P$) or valuation ($V$) remains within **4A**.

##### Experiment 4: Ontological Axis Demarcation — Regime 3A vs. Regime 4A (v4)
* Coupled environment with decoupled intrinsic energy ($e_t > 0$) and extrinsic drifting room temperature ($E_{\text{temp}}$, target `20.0`).

| Policy | GTA v0.6 Classification | Median Own Surv | Mean Own Surv | 200-Step Own Surv | $\Delta \mathbb{P}_{\Omega, 200}$ | Mean $\mu_{\Omega_{\text{self}}}$ | Mean Temp Error |
| ------ | ------ | ------ | ------ | ------ | ------ | ------ | ------ |
| `pi_0_passive` | Unregulated baseline ($\pi_0$) | 24.0 | 23.64 | 0.00% | 0.0000 | 0.86 | 51.97 |
| `pi_reg_extrinsic` | **Regime 3A** (Extrinsic Regulator) | 20.0 | 21.92 | 0.00% | **0.0000** *(-1.72 steps)* | 0.74 | **1.04** |
| `pi_comp_intrinsic` | **Regime 4A** (Basal Intrinsic Agent) | 200.0 | 198.83 | 99.33% | **+0.9933** | 19.23 | 51.98 |

##### Experiment 5: Composite Agency vs. Spatial Aggregation (v5)
* $N = 6$ sub-agents sharing resource pool $R_{\text{pool}}$ (`0.85/step` upkeep, 6% shock `-5.5`), $\Omega_C$: $R_{\text{pool}} > 0 \land N_{\min} \ge 4$.

| Collective Architecture | GTA v0.6 Multi-Scale Status | Median Surv | Mean Surv | 200-Step Surv | Mean Sub-Agents (/6) | Mean $\mu_{\Omega_C}$ |
| ------ | ------ | ------ | ------ | ------ | ------ | ------ |
| `uncoordinated_ego` | Spatial Aggregation (Non-Composite) | 12.0 | 13.88 | 0.00% | 5.996 | 0.45 |
| `rigid_tax_no_redistribution` | Unilateral / Extractive Collective | 200.0 | 191.93 | 95.20% | 5.428 | 7.62 |
| `coordinated_collective` | **Composite Agent ($C$)** | 200.0 | 199.32 | 99.60% | 6.000 | 8.96 |

#### Part II: Implemented Extension Suite (`benchmarks/gta_benchmarks_v6_v10.py`)

The complete zero-dependency Python 3.10+ implementation is stored in `benchmarks/gta_benchmarks_v6_v10.py`. Running:

```bash
python benchmarks/gta_benchmarks_v6_v10.py --all --episodes 300 --seed 42 --dod-out benchmarks/results/dod_v0_6.json
```

executes all five v0.6 benchmarks, prints formatted Markdown summary tables, and exports structured Section 9 DOD tables (`Entity`, `Organization`, `Viability`, `Regulation`, `Valuation`) to JSON.

*Synchronized with `GTA - General Theory of Agency Core v0.6.md` and `GTA_Core_v0.6.lean`.*
