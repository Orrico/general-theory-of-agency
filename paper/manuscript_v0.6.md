# A General Theory of Agency: Algebraic Constraint-Closure, Interventional Demarcation, and Substrate-Neutral Latency

**Author:** Jonas Orrico  
**Affiliation:** Independent Researcher  
**Draft Status:** Pre-Publication Working Draft (`v0.6` — Hardened Formal Core; Target Publication: `v1.0`)  
**Keywords:** Agency, Organizational Closure, Constraint-Closure, Viability Theory, Interventional Demarcation, Active–Latent Phases, Artificial Intelligence, Multi-Scale Cognition

---

## Abstract

Defining agency rigorously across biological, physical, social, and artificial substrates remains an unresolved challenge at the intersection of theoretical biology, cognitive science, statistical physics, and artificial intelligence. Existing frameworks tend to bifurcate into two incompatible camps: interaction- and utility-centric approaches that classify tool-augmented large language models (LLMs) and reinforcement learning systems as agents while failing to anchor normativity intrinsically, and metabolic-autopoietic approaches that ground intrinsic normativity in biological precariousness while struggling to accommodate non-metabolic substrates, cryptobiotic dormancy, or software checkpoints. This paper introduces the General Theory of Agency (GTA), a substrate-neutral, non-anthropomorphic foundational framework built on three cleanly separated architectural layers: (1) GTA Core (Level 1), formalizing algebraic constitutive organization as a Constraint-Closure Tuple $F_t = \langle P_t, C_t, G_t \rangle$ with strongly connected maintenance core $\operatorname{SCC}_C(G_t)$, dynamic intrinsic viability $\Omega_{\text{self}}(t)$, endogenous interventional sensitivity $\operatorname{do}(\hat{\mu}_t)$, dispositional viability gain $\Delta P_\Omega(\pi \mid E) > 0$ against free substrate dynamics $\pi_0$, and active–latent operational phases $\phi_t$; (2) Control & Domain Specializations (Level 2), modeling anticipatory planning $P$ and explicit cognitive valuation $V$ orthogonally across extrinsic (Regime 3B) and intrinsic (Regime 4B) deliberative systems; and (3) Applied GTA (Level 3). By decoupling the Ontological Axis (extrinsic vs. intrinsic normativity) from the Control Axis (reactive vs. deliberative policy sophistication), GTA resolves the taxonomic status of modern AI stacks (Regime 1 → 3B → 4B), distinguishes strict autonomous latency from universal-substrate hosted latency and viral organizational hijacking (Regime 1 ↪ Regime 4), and formalizes multi-scale composite agency under 100% somatic turnover. A formalization in pure Lean 4 (`lean/GTA/Core.lean`) states 12 structural theorems, but it does not build: the proof of Theorem 11 fails, and Theorem 12 depends on it. It is accompanied by baseline simulation results (`v1–v5`) that cannot be reproduced from the repository, since their scripts are not in it, and by an implemented extension suite (`v6–v10`).

---

## 1. Introduction

The term "agent" currently suffers from acute cross-disciplinary fragmentation. In artificial intelligence and software engineering, "agentic AI" routinely refers to large language models (LLMs) coupled to persistent context windows, memory stores, and external tool-calling harnesses. In statistical physics and theoretical neuroscience, the Free Energy Principle (FEP) interprets virtually any non-equilibrium steady-state system possessing a Markov blanket as performing active Bayesian inference. Conversely, in enactive cognitive science and relational biology, agency is strictly reserved for autonomous, precarious organizations that actively self-maintain their own boundary conditions—leading recent theoretical accounts to deny genuine agency not only to thermostats and hurricanes, but also to standalone LLMs and isolated viruses.

This disagreement is not merely semantic; it reflects four deeper structural tensions in formal theories of agency:

1. **The Conflation of Control Sophistication with Intrinsic Normativity:** Linear taxonomies frequently collapse complex anticipatory tools (such as LLM + harness systems) into the same category as simple reactive regulators (such as wall thermostats), or conversely grant them the same ontological status as self-sustaining living organisms.
2. **The Tension Between Normative Failure and Dispositional Agency:** Any genuine normativity implies the possibility of error, pathology, or deliberate self-sacrifice. Snapshot criteria that require positive survival gain at every instant erroneously revoke agential status from sick, trapped, or altruistic agents.
3. **The Dormancy Dilemma Across Substrates:** Frameworks anchored in uninterrupted metabolic exchange struggle to account for cryptobiotic tardigrades, bacterial endospores, and checkpointed autonomous software without inadvertently classifying inanimate rocks, saved neural weights, or extracellular virions as latent agents.
4. **The Observer-Dependence of Viability and Utility:** Causal and information-theoretic models often treat viability or utility functions as arbitrary variables chosen by the modeler, leaving the demarcation of agency vulnerable to frame-relativism.

This working draft (`v0.6`) addresses these four challenges by presenting the General Theory of Agency (GTA), with four primary contributions:

- **Hardened Algebraic and Interventional Demarcation (Level 1):** Formalizing constitutive organization as $F_t = \langle P_t, C_t, G_t \rangle$ and requiring intrinsic agents (Regime 4) to jointly satisfy $\operatorname{SCC}_C(G_t) \neq \emptyset$, endogenous interventional sensitivity $\operatorname{do}(\hat{\mu}_t)$ holding extrinsic targets fixed, and positive dispositional viability gain $\Delta P_\Omega(\pi \mid E) > 0$ over free substrate dynamics $\pi_0$ across a precarious, target-decoupled formative envelope $\mathcal{E}_A$.
- **An Orthogonal 2×2 Control Taxonomy (3A/3B/4A/4B):** Decoupling the source of normativity (Ontological Axis: Regime 3 vs. Regime 4) from policy sophistication (Control Axis: reactive vs. anticipatory/deliberative).
- **Substrate-Asymmetric Operational Phases and Inter-Regime Hijacking:** Separating ontological regime from instantaneous operational phase $\phi_t \in \{\text{ACTIVE}, \text{LATENT}, \text{EXTINCT}\}$, introducing an Organizational Asymmetry Criterion over reactivation media $E_{\text{wake}}$ distinguishing strict autonomous latency (`4A/4B-Latent`), universal-substrate hosted latency (`4B-Latent[hosted]`), latent instrumental competence (`Regime 1 → 3A/3B`), and obligate acellular parasitism / organizational hijacking (`Regime 1 ↪ Regime 4`).
- **Lean Formalization of Structure and Multi-Scale Turnover (incomplete):** Stating 12 structural theorems in pure Lean 4 (`lean/GTA/Core.lean`), whose build fails at Theorem 11, on which Theorem 12 depends, alongside proof-of-concept Monte Carlo benchmarks (`v1–v5` reported, not reproducible from the repository; `v6–v10` implemented in `benchmarks/gta_benchmarks_v6_v10.py`).

---

## 2. Related Work and Theoretical Positioning

Contemporary formalizations of agency span five traditions: enactive and relational biology ([Barandiaran, Di Paolo, & Rohde, 2009](https://doi.org/10.1080/13869790903084187); [Di Paolo, 2018](https://doi.org/10.1093/oxfordhb/9780190286484.013.2); [López-Díaz & Gershenson, 2026](https://arxiv.org/abs/2606.23122)), statistical physics and Markov blankets ([Friston, 2013](https://doi.org/10.1098/rsif.2013.0475); [Bruineberg et al., 2022](https://doi.org/10.1017/S0140525X2100095X); [Horibe & Suzuki, 2026](https://arxiv.org/abs/2512.06771)), information-theoretic and causal agent discovery ([Kolchinsky & Wolpert, 2018](https://doi.org/10.1098/rsfs.2018.0041); [Orseau, McGill, & Legg, 2018](https://arxiv.org/abs/1805.12387); [Kenton et al., 2022](https://arxiv.org/abs/2208.08345); [Hafez et al., 2026](https://arxiv.org/abs/2602.22519)), mathematical viability theory ([Aubin, 1991](https://doi.org/10.1007/978-1-4684-0558-3); [De Lara et al., 2009](https://arxiv.org/abs/0906.3506)), and formal artificial life / multi-scale basal cognition ([Biehl, 2017](https://arxiv.org/abs/1704.02716); [Levin, 2019](https://doi.org/10.3389/fpsyg.2019.02688)).

See `spec/Literature_Comparative_Matrix_v0.6.md` for the full 11-framework comparative synthesis and `paper/references.bib` for complete bibliographic entries.

---

## 3. Architectural Principles and Ontological Foundations

GTA is organized into three orthogonal architectural layers:
- **Level 1 — GTA Core:** Universal ontology, boundary delimitation, algebraic constitutive organization $F_t$, dynamic viability $\Omega_{\text{self}}(t)$, operational phases $\phi_t$, compensatory modulation $\pi$, organizational closure, and the orthogonal 2×2 taxonomy (3A/3B/4A/4B).
- **Level 2 — Control & Domain Specializations:** Anticipatory planning $P$, explicit cognitive valuation $V$, symbolic cognition, biological homeostasis, and collective governance—applicable orthogonally across all deliberative modulating systems in both Regime 3B and Regime 4B.
- **Level 3 — Applied GTA:** Empirical and engineering implementations across autonomous software, artificial intelligence, biology, economics, and institutions.

### 3.1. Seven Architectural Principles
1. **Ontological Independence:** An entity's existence does not depend on being perceived or labeled by an observer.
2. **Organizational Continuity:** Continuity is defined by the causal persistence of constitutive organization $F_t$ and its self-maintaining constraint core $\operatorname{SCC}_C(G_t)$, not static material invariance or uninterrupted execution.
3. **Active and Latent States:** Entities and agents may alternate between active execution (`ACTIVE`) and persisted dormant states (`LATENT`)—such as bacterial spores, cryptobiotic tardigrades, or checkpointed Regime 4 software—without losing ontological continuity or agential status, provided $F_t$ and $H_t$ remain intact for reactivation via an admissible non-agential medium $E_{\text{wake}} \in \mathcal{E}_A$. Isolated obligate parasites (e.g., extracellular virions or prions) cannot reactivate without hijacking a Regime 4 host and constitute passive entities (Regime 1) in isolation.
4. **Multi-Scale Composition:** Entities can compose higher-order composite entities while remaining entities at their local scale.
5. **Non-Universal Agency:** Every agent is an entity, but not every entity is an agent.
6. **Closure Without Sentience:** Agency requires causal organizational closure over $\Omega_{\text{self}}$, not sentience, subjective experience, or conscious intent.
7. **Separation of Ontology and Cognition:** Perception and nominal identity assignment belong to the cognitive layer of an observer, distinct from ontological persistence.

### 3.2. Algebraic Constitutive Organization (Constraint-Closure Tuple)
$$F_t = \langle P_t, C_t, G_t \rangle$$
- $P_t$: fast dynamic transitions transforming material, energetic, or informational flows at $\Delta t_{\text{fast}}$.
- $C_t$: enabling constraints channeling $P_t$ at $\Delta t_{\text{fast}}$ while undergoing spontaneous degradation at $\Delta t_{\text{maint}} \gg \Delta t_{\text{fast}}$.
- $G_t = (V_t, E_t)$: directed enablement/maintenance graph over $V_t = P_t \cup C_t$.
- $\operatorname{SCC}_C(G_t)$: non-trivial strongly connected maintenance core over $C_t$; irreversible rupture defines organizational collapse ($F_t = \emptyset$).

### 3.3. State Coordinates and the Limits of Markov Blankets
Global coupled state $S_t = (I_t, B_t, E_t) \in \mathcal{S}$, with $B_t = B^S_t \cup B^A_t$ and trajectory history $H_t = (S_0, \dots, S_{t-1})$.  
**Core Rule:** A Markov blanket models the statistical delimitation of an Entity, never Agency.

---

## 4. Formal Viability, Interventional Demarcation, and Operational Phases

### 4.1. The Intrinsic Viability Domain $\Omega_{\text{self}}(t)$
$$V_{A,\text{self}}(t) = \{ S \in \mathcal{S} \mid \forall k, \omega_{\text{self},k}(S; F_t) > 0 \;\land\; \exists \pi, E \in \mathcal{E}_A : P_\pi(\forall \tau \in [t, t+H], \operatorname{SCC}_C(G_\tau) \neq \emptyset \mid S_t = S, E) > 0 \}$$
$$\mu_\Omega(S_t) = \min_{k \in \{1,\dots,K\}} \omega_{\text{self},k}(S_t; F_t)$$

### 4.2. Organizational Invariance and Temporal Plasticity
$$\Omega_{\text{self}}(t) = \Omega(F_t)$$

### 4.3. Free Substrate Baseline ($\pi_0$) and Interventional Demarcation
$$\Delta P_\Omega(\pi \mid E) = P_\pi(\forall \tau \in [t+1, t+H], S_\tau \in V_{A,\text{self}}(\tau) \mid S_t \in V_{A,\text{self}}(t), E) - P_{\pi_0}(\forall \tau \in [t+1, t+H], S_\tau \in V_{A,\text{self}}(\tau) \mid S_t \in V_{A,\text{self}}(t), E)$$
1. **Endogenous Interventional Sensitivity (`do`-Criterion):** $\exists m_1, m_2 \in \operatorname{Dom}(\hat{\mu}), \; P(B^A_{t+1} \mid \operatorname{do}(\hat{\mu}_t = m_1), E_{\text{target}}) \neq P(B^A_{t+1} \mid \operatorname{do}(\hat{\mu}_t = m_2), E_{\text{target}})$.
2. **Non-Degenerate Formative Envelope ($\mathcal{E}_A$ Qualification):** Genuine precariousness ($P_{\pi_0} \le 1 - \delta$, $\delta > 0$) and target decoupling from $E_{\text{target}}$.

### 4.4. Operational Phases and Reactivation Asymmetry
Instantaneous operational phase $\phi_t \in \{\text{ACTIVE}, \text{LATENT}, \text{EXTINCT}\}$, separating:
1. **Strict Autonomous Latency (`4A/4B-Latent`)** via passive abiotic Regime 1/2 medium $E_{\text{wake}}$.
2. **Universal-Substrate Hosted Latency (`4B-Latent[hosted]`)** via neutral Regime 3 interpretative substrate $M_{\text{sub}}$.
3. **Passive Entities with Latent Instrumental Competence (`Regime 1 → 3A/3B`)** (saved LLM weights, unplugged thermostat).
4. **Host-Hijacking Obligate Parasites (`Regime 1` in isolation)** (extracellular virions, prions).

---

## 5. Ontological Regimes, Orthogonal 2×2 Taxonomy, and Decision Pipeline

| Ontological Axis | Reactive / Homeostatic Control | Anticipatory / Deliberative Control (Level 2: $P, V$) |
| :--- | :--- | :--- |
| **Regime 3 — Extrinsic Normativity** | **3A.** Reactive Extrinsic Regulator (wall thermostat) | **3B.** Instrumental / Delegated Agent (LLM + harness, task RL) |
| **Regime 4 — Intrinsic Normativity** | **4A.** Basal / Homeostatic Agent (bacterium, spore) | **4B.** Intrinsic Deliberative Agent (humans, self-sustaining AI daemon) |

**Principle of Viable Selection (Level 2):**
$$a^*(t) \in \arg\max_{a \in A_{\text{adm}}(S_t)} \mathbb{E}_{P(\cdot \mid S_t, a, H_t)}[V(S_{t+1})]$$
with $A_{\text{adm}}(S_t) = A^{\text{ext}}(S_t)$ (3B), $A^\Omega(S_t)$ (default 4B), or $A(S_t)$ (value-subordinated 4B, $V \succ \Omega_{\text{self}}$).

---

## 6. Composite Agency, Somatic Turnover, and Asymmetric Couplings

- **Composite Agency ($C$):** Collective viability envelope $\Omega_C$ + macro-level constraint core $\operatorname{SCC}_C(G_C) \neq \emptyset$, preserved across apoptosis and 100% somatic constituent turnover so long as functional roles remain instantiated.
- **Intra-Regime 4↔4 Couplings:** $\Delta P_\Omega(A \to B) = P_{\pi_A}(V_{B,\text{self}}) - P_{\pi_{0,A}}(V_{B,\text{self}})$ partitions Mutualism ($+/+$), Parasitism ($-/+$), and Commensalism ($\approx 0/+$).
- **Inter-Regime Organizational Hijacking (`Regime 1 ↪ Regime 4`):** $\Delta P_\Omega(X \to B) < 0 \;\land\; P(\text{replication of } F_X \mid X \oplus B) > P(\text{replication of } F_X \mid X)$.

---

## 7. Formal Verification and Proof-of-Concept Simulation Benchmarks

- **Lean 4 Formalization (`lean/GTA/Core.lean`, namespace `GTA_Core_v0_6`):** 12 structural theorems covering interventional exclusion, SCC collapse, precariousness, strict/hosted latency preservation, 3B/4B witnesses, asymmetric couplings, hijacking, apoptosis, and 100% somatic turnover. The file does not build: the proof of Theorem 11 (a composite agent is a macroscopic Regime 4 system) fails, and Theorem 12 (Regime 4 under 100% somatic turnover) and its witness `baselineCollective_survives_100pct_turnover` depend on it.
- **Simulation Benchmarks (`spec/Simulation_Benchmarks_v0.6.md`, `benchmarks/gta_benchmarks_v6_v10.py`):** Baseline suite (`v1–v5`, whose reported results cannot be reproduced from the repository: their scripts are not in it) and extension suite (`v6–v10` implemented and ready for full multi-seed runs ahead of `v1.0` publication).

---

## 8. Discussion, Implications for AI, and Roadmap to `v1.0`

GTA clarifies the AI progression `Regime 1 (weights) → 3B (LLM + harness) → 4B (self-sustaining autonomous daemon)` and makes alignment conflicts between $\Omega_{\text{self}}$ and $V$ structurally auditable. Full publication is gated on `v1.0`, following comprehensive multi-seed execution of `v6–v10`, extended AI/biological boundary experiments, and external peer review.

---

## References

Complete BibTeX entries for all 14 cited works (Aubin 1991; Barandiaran et al. 2009; Biehl 2017; Bruineberg et al. 2022; De Lara et al. 2009; Di Paolo 2018; Friston 2013; Hafez et al. 2026; Horibe & Suzuki 2026; Kenton et al. 2022; Kolchinsky & Wolpert 2018; Levin 2019; López-Díaz & Gershenson 2026; Orseau et al. 2018) are provided in `paper/references.bib`.
