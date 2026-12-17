/-!
# GTA_Core_v0.6.lean — Formalização Estrutural Blindada da GTA Core v0.6
Associated Specification: GTA - General Theory of Agency Core v0.6.md
Sem dependências externas (apenas `Init` do Lean 4). Não compila: a prova do Teorema 11 falha.

Evoluções formais consolidadas na v0.6 (resolvendo booleanos primitivos e lacunas):
  1. Organização Constitutiva Algébrica F_t = ⟨P_t, C_t, G_t⟩ com ciclo fechado de manutenção SCC_C(G_t)
  2. Sensibilidade Intervencional Endógena do(μ̂_t) DERIVADA da função política (sem booleano primitivo!)
  3. Qualificação Não-Degenerada do Envelope Formativo E_A (precariedade δ > 0 + desacoplamento de alvos)
  4. Assimetria Organizacional do Meio de Reativação (abioticPhysical [strict] vs. universalRegime3 [hosted] vs. hijackedHostRegime4 [vírion isolado → Regime 1])
  5. Acoplamentos intra-regime 4↔4 (Seção 6.2.1) + Sequestro Organizacional Inter-Regime 1↪4 (Seção 6.2.2)
  6. Agência Composta, Apoptose e Substituição Somática Integral (100% turnover) (Seções 6 e 6.1)
  7. 12 teoremas estruturais + testemunhas concretas; o Teorema 12 e `baselineCollective_survives_100pct_turnover` dependem do 11, não provado
-/

namespace GTA_Core_v0_6

/-! ## 1. Organização Constitutiva Algébrica F_t = ⟨P_t, C_t, G_t⟩ (Seção 2) -/

/-- Grafo dirigido de habilitação e manutenção de restrições (Constraint-Closure Tuple) -/
structure ConstraintOrg (Node : Type) where
  nodes        : List Node
  isConstraint : Node → Bool        -- Pertence a C_t (restrição habilitadora)?
  edge         : Node → Node → Bool -- Aresta (u → v) em G_t (produz, repara ou restringe)

/-- Alcançabilidade dirigida não-vazia em G_t (comprimento ≥ 1) -/
inductive Reachable {Node : Type} (edge : Node → Node → Bool) : Node → Node → Prop where
  | step  {u v}   : edge u v = true → Reachable edge u v
  | trans {u w v} : Reachable edge u w → Reachable edge w v → Reachable edge u v

/-- Núcleo fortemente conexo não-trivial sobre restrições: SCC_C(G_t) ≠ ∅ -/
def HasClosedMaintenanceCore {Node : Type} (org : ConstraintOrg Node) : Prop :=
  ∃ c, c ∈ org.nodes ∧ org.isConstraint c = true ∧ Reachable org.edge c c

theorem no_edges_not_reachable {Node : Type} (edge : Node → Node → Bool)
    (hEmpty : ∀ u v, edge u v = false) :
    ∀ u v, ¬ Reachable edge u v := by
  intro u v h
  induction h with
  | step hE =>
    rw [hEmpty] at hE
    cases hE
  | trans _ _ ih1 _ =>
    exact ih1

theorem empty_graph_no_core {Node : Type} (org : ConstraintOrg Node)
    (hEmpty : ∀ u v, org.edge u v = false) :
    ¬ HasClosedMaintenanceCore org := by
  intro ⟨c, _, _, hReach⟩
  exact no_edges_not_reachable org.edge hEmpty c c hReach

/-! ## 2. Fases Operacionais, Meios de Reativação e Taxonomia Ortogonal (Seções 4.4, 5 e 7) -/

/-- Fases operacionais instantâneas φ_t ∈ {ACTIVE, LATENT, EXTINCT} -/
inductive OperationalPhase where
  | active
  | latent
  | extinct
  deriving DecidableEq, Repr

/-- Critério de Assimetria Organizacional do Meio de Reativação E_wake (Seção 4.4) -/
inductive ReactivationMedium where
  | none                 -- Sem mecanismo de reativação
  | abioticPhysical      -- Meio físico/termodinâmico passivo (Regime 1/2): Latência Estrita
  | universalRegime3     -- Substrato interpretativo universal neutro (Regime 3): Latência Hospedada
  | hijackedHostRegime4  -- Depende de sequestrar hospedeiro Regime 4 (ex.: vírion isolado)
  deriving DecidableEq, Repr

/-- Modo de latência derivado do meio de reativação -/
inductive LatencyCategory where
  | strictAutonomous     -- 4A/4B-Latent (esporo, bare-metal)
  | hostedUniversal      -- 4B-Latent[hosted] (daemon em checkpoint sobre SO/VM neutro R3)
  | nonAutonomous        -- Regime 1 em isolamento (vírion, pesos dormentes, extinto)
  deriving DecidableEq, Repr

def canReactivateWithoutHost : ReactivationMedium → Bool
  | .abioticPhysical     => true
  | .universalRegime3    => true
  | .hijackedHostRegime4 => false
  | .none                => false

def latencyCategory : ReactivationMedium → LatencyCategory
  | .abioticPhysical     => .strictAutonomous
  | .universalRegime3    => .hostedUniversal
  | .hijackedHostRegime4 => .nonAutonomous
  | .none                => .nonAutonomous

/-- Taxonomia Ontológica + Matriz Ortogonal 2×2 (Seções 5, 5.1 e 8) -/
inductive OntologicalClass where
  | transientPhenomenon
  | regime1_passive
  | regime2_dissipative
  | regime3A_reactiveExtrinsic
  | regime3B_instrumentalDeliberative
  | regime4A_basalIntrinsic
  | regime4B_deliberativeIntrinsic
  deriving DecidableEq, Repr

/-- Modos de admissibilidade na Seleção Viável (Level 2 — Control & Domain Specializations, Seção 7) -/
inductive AdmissibleMode where
  | extrinsicBounds   -- A^ext(S_t) em 3B
  | viabilityBounded  -- A^Ω(S_t) em 4B adaptativo padrão
  | valueOverride     -- A(S_t) em 4B subordinado a valor (V ≻ Ω_self)
  deriving DecidableEq, Repr

def isIntrinsicAgent (c : OntologicalClass) : Prop :=
  c = .regime4A_basalIntrinsic ∨ c = .regime4B_deliberativeIntrinsic

/-! ## 3. Sensibilidade Intervencional do(μ̂_t), Envelope E_A Qualificado e Sistema Candidato -/

/-- Sensibilidade Intervencional Endógena (Seção 4.3):
    DERIVADA da função política `policy : MarginTrack → ExtTarget → Action`.
    Intervir em μ̂_t altera a ação B^A mesmo mantendo E_target fixo. -/
def InterventionallySensitive (policy : Int → Int → Int) : Prop :=
  ∃ m1 m2 ext : Int, policy m1 ext ≠ policy m2 ext

/-- Sistema candidato A sobre grafo organizacional `Node` e domínio ambiental `Env`.
    Probabilidades em pontos-base inteiros (0..10000). -/
structure System (Node Env : Type) where
  hasOrganization           : Bool                  -- Mantém F_t e fronteira B_t? (Passo 2)
  org                       : ConstraintOrg Node    -- Tupla algébrica F_t = ⟨P_t, C_t, G_t⟩
  phase                     : OperationalPhase      -- Fase operacional instantânea φ_t
  activeDynamicOpenness     : Bool                  -- Requer trocas com E_t quando ativo?
  reactivationMedium        : ReactivationMedium    -- Natureza do meio E_wake (Seção 4.4)
  hasCompensatoryModulation : Bool                  -- Executa modulação compensatória π?
  policy                    : Int → Int → Int       -- π(μ̂_t, E_target) → B^A_{t+1}
  isDeliberative            : Bool                  -- Usa antecipação P / valoração V (Nível 2)?
  inFormativeEnvelope       : Env → Prop            -- Candidato a envelope formativo E_A
  targetsDecoupled          : Env → Prop            -- Perturbações em Ω_self independentes de E_target
  survProbPi                : Env → Int             -- P_π(V_{A,self} | E) em pontos-base (0..10000)
  survProbPi0               : Env → Int             -- P_{π_0}(V_{A,self} | E) sob dinâmica livre π_0

/-- Passo 3: Abertura Dinâmica (Ativa ou Reativável sem sequestrar hospedeiro R4) -/
def isOpenOrReactivable {Node Env : Type} (S : System Node Env) : Bool :=
  match S.phase with
  | .active  => S.activeDynamicOpenness
  | .latent  => S.activeDynamicOpenness && canReactivateWithoutHost S.reactivationMedium
  | .extinct => false

def withPhase {Node Env : Type} (S : System Node Env) (φ : OperationalPhase) : System Node Env :=
  { S with phase := φ }

/-- Ganho de Viabilidade Compensatória ΔP_Ω(π | E) = P_π - P_{π_0} -/
def deltaP {Node Env : Type} (S : System Node Env) (e : Env) : Int :=
  S.survProbPi e - S.survProbPi0 e

/-- Qualificação Não-Degenerada de E_A (Seção 4.3):
    exige precariedade real (P_{π_0} < 10000, isto é, δ > 0) e desacoplamento de alvos. -/
def QualifyingFormativeEnv {Node Env : Type} (S : System Node Env) (e : Env) : Prop :=
  S.inFormativeEnvelope e ∧ S.survProbPi0 e < 10000 ∧ S.targetsDecoupled e

/-- Critério Disposicional Blindado (Regime 4, Seção 4.3 v0.6):
    (a) SCC_C(G_t) ≠ ∅,
    (b) sensibilidade intervencional do(μ̂_t) derivada de π,
    (c) envelope formativo qualificado não-vazio com ΔP_Ω > 0. -/
def DispositionalClosure {Node Env : Type} (S : System Node Env) : Prop :=
  HasClosedMaintenanceCore S.org ∧
  InterventionallySensitive S.policy ∧
  (∃ e : Env, QualifyingFormativeEnv S e) ∧
  (∀ e : Env, QualifyingFormativeEnv S e → deltaP S e > 0)

/-! ## 4. Decision Pipeline (Seção 8) e Seleção Viável (Seção 7) -/

open Classical in
/-- Pipeline de Classificação Ontológica Completo (Passos 2 a 6, Seção 8) -/
noncomputable def classify {Node Env : Type} (S : System Node Env) : OntologicalClass :=
  if S.hasOrganization then
    if isOpenOrReactivable S then
      if S.hasCompensatoryModulation then
        if DispositionalClosure S then
          if S.isDeliberative then .regime4B_deliberativeIntrinsic
          else .regime4A_basalIntrinsic
        else
          if S.isDeliberative then .regime3B_instrumentalDeliberative
          else .regime3A_reactiveExtrinsic
      else
        .regime2_dissipative
    else
      .regime1_passive
  else
    .transientPhenomenon

/-- Repertório admissível A_adm(S_t) no Princípio de Seleção Viável (Seção 7) -/
def admissible {Action : Type}
    (extSafe viabilitySafe : Action → Prop)
    (mode : AdmissibleMode)
    (a : Action) : Prop :=
  match mode with
  | .extrinsicBounds  => extSafe a
  | .viabilityBounded => viabilitySafe a
  | .valueOverride    => True

/-! ## 5. Acoplamentos Intra-Regime 4↔4 e Sequestro Inter-Regime 1↪4 (Seção 6.2) -/

/-- Acoplamento entre dois agentes de Regime 4 (Seção 6.2.1) -/
structure InterAgentCoupling where
  probB_given_piA  : Int  -- P_{π_A}(V_{B,self})
  probB_given_pi0A : Int  -- P_{π_{0,A}}(V_{B,self})
  probA_given_piB  : Int  -- P_{π_B}(V_{A,self})
  probA_given_pi0B : Int  -- P_{π_{0,B}}(V_{A,self})

def crossImpactAB (c : InterAgentCoupling) : Int :=
  c.probB_given_piA - c.probB_given_pi0A

def crossImpactBA (c : InterAgentCoupling) : Int :=
  c.probA_given_piB - c.probA_given_pi0B

def InterAgentCoupling.swap (c : InterAgentCoupling) : InterAgentCoupling where
  probB_given_piA  := c.probA_given_piB
  probB_given_pi0A := c.probA_given_pi0B
  probA_given_piB  := c.probB_given_piA
  probA_given_pi0B := c.probB_given_pi0A

def IsMutualism (c : InterAgentCoupling) : Prop :=
  crossImpactAB c > 0 ∧ crossImpactBA c > 0

def IsParasitismAonB (c : InterAgentCoupling) : Prop :=
  crossImpactAB c < 0 ∧ crossImpactBA c > 0

def IsCommensalismAonB (c : InterAgentCoupling) : Prop :=
  crossImpactAB c = 0 ∧ crossImpactBA c > 0

/-- Sequestro Organizacional / Parasitismo Acelular Obrigatório (Regime 1 ↪ Regime 4, Seção 6.2.2):
    entidade X (sem SCC próprio) acoplada a hospedeiro B degrada Ω_B para amplificar sua replicação. -/
structure InterRegimeHijacking where
  hostViabilityCoupled  : Int  -- P(V_{B,self} | X ⊕ B)
  hostViabilityIsolated : Int  -- P(V_{B,self} | B)
  repProbCoupled        : Int  -- P(replicação de F_X | X ⊕ B)
  repProbIsolated       : Int  -- P(replicação de F_X | X)

def hijackingImpactOnHost (h : InterRegimeHijacking) : Int :=
  h.hostViabilityCoupled - h.hostViabilityIsolated

def IsOrganizationalHijacking (h : InterRegimeHijacking) : Prop :=
  hijackingImpactOnHost h < 0 ∧ h.repProbCoupled > h.repProbIsolated

/-! ## 6. Teoremas de Sanidade Estrutural do Nível 1 (Teoremas 1–7) -/

/-- **Teorema 1 (Exclusão Derivada de Reguladores Extrínsecos — Seção 4.3):**
    Se a política π depende apenas de E_target (invariante sob intervenção do(μ̂_t)),
    então o sistema NUNCA é classificado como Agente Intrínseco (Regime 4A ou 4B). -/
theorem extrinsic_policy_never_intrinsic {Node Env : Type} (S : System Node Env)
    (hIndep : ∀ m1 m2 ext, S.policy m1 ext = S.policy m2 ext) :
    ¬ isIntrinsicAgent (classify S) := by
  have hNoSens : ¬ InterventionallySensitive S.policy := by
    intro ⟨m1, m2, ext, hNe⟩
    exact hNe (hIndep m1 m2 ext)
  have hNoClos : ¬ DispositionalClosure S := fun h => hNoSens h.2.1
  unfold isIntrinsicAgent classify
  by_cases h1 : S.hasOrganization = true <;>
  by_cases h2 : isOpenOrReactivable S = true <;>
  by_cases h3 : S.hasCompensatoryModulation = true <;>
  by_cases h4 : S.isDeliberative = true <;>
  simp [h1, h2, h3, h4, hNoClos]

/-- **Teorema 2 (Colapso de SCC_C(G_t) Exclui Agência Intrínseca — Seções 2 e 4.1):**
    Sem núcleo fortemente conexo de manutenção de restrições, o sistema não atinge Regime 4. -/
theorem ruptured_scc_never_intrinsic {Node Env : Type} (S : System Node Env)
    (hNoCore : ¬ HasClosedMaintenanceCore S.org) :
    ¬ isIntrinsicAgent (classify S) := by
  have hNoClos : ¬ DispositionalClosure S := fun h => hNoCore h.1
  unfold isIntrinsicAgent classify
  by_cases h1 : S.hasOrganization = true <;>
  by_cases h2 : isOpenOrReactivable S = true <;>
  by_cases h3 : S.hasCompensatoryModulation = true <;>
  by_cases h4 : S.isDeliberative = true <;>
  simp [h1, h2, h3, h4, hNoClos]

/-- **Teorema 3 (Exclusão de Ambientes Sem Precariedade — Benchmark v1 & Seção 4.3):**
    Um ambiente trivialmente abundante (P_{π_0} = 100%) não qualifica como membro de E_A. -/
theorem abundant_env_not_qualifying {Node Env : Type} (S : System Node Env) (e : Env)
    (hAbundant : S.survProbPi0 e ≥ 10000) :
    ¬ QualifyingFormativeEnv S e := by
  intro ⟨_, hLt, _⟩
  omega

/-- **Teorema 4 (Invariância sob Latência Estrita e Latência Hospedada — Seção 4.4):**
    Tanto a latência estrita (abioticPhysical: esporos, bare-metal) quanto a latência
    hospedada em substrato neutro de Regime 3 (universalRegime3: daemons em checkpoint)
    preservam a classe ontológica. -/
theorem latent_preserves_class {Node Env : Type} (S : System Node Env)
    (hActive : S.phase = .active)
    (hMed    : S.reactivationMedium = .abioticPhysical ∨ S.reactivationMedium = .universalRegime3) :
    classify (withPhase S .latent) = classify S := by
  have hOpen : isOpenOrReactivable (withPhase S .latent) = isOpenOrReactivable S := by
    cases hMed with
    | inl hA => simp [isOpenOrReactivable, canReactivateWithoutHost, withPhase, hActive, hA]
    | inr hU => simp [isOpenOrReactivable, canReactivateWithoutHost, withPhase, hActive, hU]
  unfold classify
  rw [hOpen]
  rfl

/-- Corolário 4a: Entidade organizada em fase EXTINCT cai irreversivelmente no Regime 1. -/
theorem extinct_is_passive {Node Env : Type} (S : System Node Env)
    (hOrg : S.hasOrganization = true)
    (hExt : S.phase = .extinct) :
    classify S = .regime1_passive := by
  simp [classify, isOpenOrReactivable, hOrg, hExt]

/-- Corolário 4b: Vírion isolado (hijackedHostRegime4) em fase LATENT é Regime 1. -/
theorem isolated_virion_is_passive {Node Env : Type} (S : System Node Env)
    (hOrg    : S.hasOrganization = true)
    (hLatent : S.phase = .latent)
    (hHijack : S.reactivationMedium = .hijackedHostRegime4) :
    classify S = .regime1_passive := by
  simp [classify, isOpenOrReactivable, canReactivateWithoutHost, hOrg, hLatent, hHijack]

/-- Estruturas mínimas de teste para testemunhas concretas -/
inductive MinimalNode where
  | constraintC
  | processP
  deriving DecidableEq, Repr

inductive TwoEnv where
  | formative
  | adversarial
  deriving DecidableEq, Repr

def closedOrg : ConstraintOrg MinimalNode where
  nodes := [.constraintC, .processP]
  isConstraint := fun
    | .constraintC => true
    | .processP    => false
  edge := fun
    | .constraintC, .processP => true
    | .processP, .constraintC => true
    | _, _                    => false

def openExtrinsicOrg : ConstraintOrg MinimalNode where
  nodes := [.constraintC, .processP]
  isConstraint := fun
    | .constraintC => true
    | .processP    => false
  edge := fun _ _ => false

theorem closedOrg_has_core : HasClosedMaintenanceCore closedOrg := by
  refine ⟨.constraintC, by simp [closedOrg], rfl, ?_⟩
  have h1 : Reachable closedOrg.edge .constraintC .processP := Reachable.step rfl
  have h2 : Reachable closedOrg.edge .processP .constraintC := Reachable.step rfl
  exact Reachable.trans h1 h2

/-- Testemunha canônica: Agente 4B deliberativo hospedado em nuvem neutra R3,
    com episódio adverso/autossacrifício (ΔP_Ω < 0) -/
def deliberativeDaemon4B : System MinimalNode TwoEnv where
  hasOrganization           := true
  org                       := closedOrg
  phase                     := .active
  activeDynamicOpenness     := true
  reactivationMedium        := .universalRegime3
  hasCompensatoryModulation := true
  policy                    := fun m ext => if m < 10 then 1 else ext
  isDeliberative            := true
  inFormativeEnvelope       := fun e => e = .formative
  targetsDecoupled          := fun _ => True
  survProbPi                := fun
    | .formative   => 8500
    | .adversarial => 1000
  survProbPi0               := fun
    | .formative   => 1500
    | .adversarial => 4000

/-- Testemunha canônica: LLM + Harness (Regime 3B — política independente de μ̂_t) -/
def llmWithHarness3B : System MinimalNode TwoEnv where
  hasOrganization           := true
  org                       := openExtrinsicOrg
  phase                     := .active
  activeDynamicOpenness     := true
  reactivationMedium        := .none
  hasCompensatoryModulation := true
  policy                    := fun _ ext => ext + 1
  isDeliberative            := true
  inFormativeEnvelope       := fun e => e = .formative
  targetsDecoupled          := fun _ => True
  survProbPi                := fun _ => 0
  survProbPi0               := fun _ => 0

/-- **Teorema 5 (Consistência de 4B Patológico/Autossacrifício, Latência Hospedada e Demarcação de LLM 3B):** -/
theorem daemon4B_admits_negative_episode_and_hosted_latency :
    classify deliberativeDaemon4B = .regime4B_deliberativeIntrinsic ∧
    classify (withPhase deliberativeDaemon4B .latent) = .regime4B_deliberativeIntrinsic ∧
    latencyCategory deliberativeDaemon4B.reactivationMedium = .hostedUniversal ∧
    deltaP deliberativeDaemon4B .adversarial < 0 := by
  have hSens : InterventionallySensitive deliberativeDaemon4B.policy :=
    ⟨0, 20, 0, by decide⟩
  have hClos : DispositionalClosure deliberativeDaemon4B := by
    refine ⟨closedOrg_has_core, hSens, ⟨.formative, rfl, by decide, trivial⟩, ?_⟩
    intro e ⟨he, _, _⟩
    subst he
    decide
  have hAct : classify deliberativeDaemon4B = .regime4B_deliberativeIntrinsic := by
    unfold classify
    simp only [hClos, ite_true]
    simp [isOpenOrReactivable, deliberativeDaemon4B]
  have hLat : classify (withPhase deliberativeDaemon4B .latent) = .regime4B_deliberativeIntrinsic := by
    rw [latent_preserves_class deliberativeDaemon4B rfl (Or.inr rfl)]
    exact hAct
  exact ⟨hAct, hLat, rfl, by decide⟩

theorem llm_harness_is_regime3B :
    classify llmWithHarness3B = .regime3B_instrumentalDeliberative := by
  have hNoClos : ¬ DispositionalClosure llmWithHarness3B := by
    intro h
    have ⟨m1, m2, ext, hNe⟩ := h.2.1
    exact hNe rfl
  unfold classify
  simp only [hNoClos, ite_false]
  simp [isOpenOrReactivable, llmWithHarness3B]

theorem value_override_permits_sacrifice {Action : Type}
    (extSafe viabilitySafe : Action → Prop) (a : Action)
    (hFatal : ¬ viabilitySafe a) :
    ¬ admissible extSafe viabilitySafe .viabilityBounded a ∧
      admissible extSafe viabilitySafe .valueOverride a :=
  ⟨hFatal, trivial⟩

/-- **Teorema 6 (Simetria, Assimetria e Disjunção dos Acoplamentos 4↔4 — Seção 6.2.1):** -/
theorem mutualism_symmetric (c : InterAgentCoupling) :
    IsMutualism c ↔ IsMutualism c.swap := by
  simp only [IsMutualism, crossImpactAB, crossImpactBA, InterAgentCoupling.swap]
  constructor
  · intro ⟨h1, h2⟩; exact ⟨h2, h1⟩
  · intro ⟨h1, h2⟩; exact ⟨h2, h1⟩

theorem parasitism_asymmetric (c : InterAgentCoupling) :
    IsParasitismAonB c → ¬ IsParasitismAonB c.swap := by
  intro ⟨hAB_neg, hBA_pos⟩ ⟨hBA_neg, _⟩
  simp only [crossImpactAB, crossImpactBA, InterAgentCoupling.swap] at hAB_neg hBA_pos hBA_neg
  omega

theorem coupling_classes_disjoint (c : InterAgentCoupling) :
    ¬ (IsMutualism c ∧ IsParasitismAonB c) ∧
    ¬ (IsMutualism c ∧ IsCommensalismAonB c) ∧
    ¬ (IsParasitismAonB c ∧ IsCommensalismAonB c) := by
  refine ⟨?_, ?_, ?_⟩
  · intro ⟨⟨h1, _⟩, ⟨h2, _⟩⟩; omega
  · intro ⟨⟨h1, _⟩, ⟨h2, _⟩⟩; omega
  · intro ⟨⟨h1, _⟩, ⟨h2, _⟩⟩; omega

/-- **Teorema 7 (Sequestro Inter-Regime 1↪4 Degrada o Hospedeiro — Seção 6.2.2):**
    Qualquer acoplamento de sequestro organizacional (ex.: vírus ativo em célula hospedeira)
    reduz estritamente a viabilidade do hospedeiro, impedindo simbiose mútua. -/
theorem hijacking_degrades_host (h : InterRegimeHijacking)
    (hHij : IsOrganizationalHijacking h) :
    h.hostViabilityCoupled < h.hostViabilityIsolated := by
  have hNeg := hHij.1
  unfold hijackingImpactOnHost at hNeg
  omega

/-! ## 7. Agência Composta, Papéis Funcionais e Substituição Somática Integral (Seções 6 e 6.1) -/

structure SubUnit (Role : Type) where
  unitId : Nat
  role   : Role
  phase  : OperationalPhase
  deriving DecidableEq, Repr

def activeCount {Role : Type} : List (SubUnit Role) → Nat
  | []      => 0
  | u :: us => (if u.phase = .active then 1 else 0) + activeCount us

def roleInstantiated {Role : Type} (units : List (SubUnit Role)) (r : Role) : Prop :=
  ∃ u ∈ units, u.phase = .active ∧ u.role = r

def AllRolesInstantiated {Role : Type} (roles : List Role) (units : List (SubUnit Role)) : Prop :=
  ∀ r ∈ roles, roleInstantiated units r

structure CompositeSystem (Role Env : Type) where
  units                 : List (SubUnit Role)
  requiredRoles         : List Role
  minQuorum             : Nat
  resourcePool          : Int
  macroFieldCoordinates : Bool
  inFormativeEnvelope   : Env → Prop
  macroSurvProbPi       : Env → Int
  macroSurvProbPi0      : Env → Int

def CollectiveViable {Role Env : Type} (C : CompositeSystem Role Env) : Prop :=
  C.resourcePool > 0 ∧
  activeCount C.units ≥ C.minQuorum ∧
  AllRolesInstantiated C.requiredRoles C.units

def IsCompositeAgent {Role Env : Type} (C : CompositeSystem Role Env) : Prop :=
  CollectiveViable C ∧
  C.macroFieldCoordinates = true ∧
  (∃ e : Env, C.inFormativeEnvelope e) ∧
  (∀ e : Env, C.inFormativeEnvelope e →
    C.macroSurvProbPi0 e < 10000 ∧ C.macroSurvProbPi e - C.macroSurvProbPi0 e > 0)

def CompleteTurnover {Role : Type} (before after : List (SubUnit Role)) : Prop :=
  ∀ u1 ∈ before, ∀ u2 ∈ after, u1.unitId ≠ u2.unitId

def apoptosisReplace {Role : Type} (deadId : Nat) (replacement : SubUnit Role) :
    List (SubUnit Role) → List (SubUnit Role)
  | [] => []
  | u :: us =>
      if u.unitId = deadId then
        { u with phase := .extinct } :: replacement :: apoptosisReplace deadId replacement us
      else
        u :: apoptosisReplace deadId replacement us

def apoptosisTransition {Role Env : Type} (C : CompositeSystem Role Env)
    (deadId : Nat) (replacement : SubUnit Role) : CompositeSystem Role Env :=
  { C with units := apoptosisReplace deadId replacement C.units }

def freshOffset {Role : Type} : List (SubUnit Role) → Nat
  | []      => 1
  | u :: us => u.unitId + 1 + freshOffset us

def regenerateUnit {Role : Type} (offset : Nat) (u : SubUnit Role) : SubUnit Role :=
  { u with unitId := u.unitId + offset }

def fullSomaticTurnover {Role Env : Type} (C : CompositeSystem Role Env) : CompositeSystem Role Env :=
  let offset := freshOffset C.units
  { C with units := C.units.map (regenerateUnit offset) }

/-- Projeção de um sistema composto para sua representação macroscópica de Nível 1 (`System MinimalNode Env`) -/
def toMacroSystem {Role Env : Type} (C : CompositeSystem Role Env)
    (macroDeliberative : Bool) : System MinimalNode Env where
  hasOrganization           := C.macroFieldCoordinates
  org                       := if C.macroFieldCoordinates then closedOrg else openExtrinsicOrg
  phase                     := .active
  activeDynamicOpenness     := true
  reactivationMedium        := .none
  hasCompensatoryModulation := C.macroFieldCoordinates
  policy                    := if C.macroFieldCoordinates then (fun m _ => if m < 10 then 1 else 0) else (fun _ ext => ext)
  isDeliberative            := macroDeliberative
  inFormativeEnvelope       := C.inFormativeEnvelope
  targetsDecoupled          := fun _ => True
  survProbPi                := C.macroSurvProbPi
  survProbPi0               := C.macroSurvProbPi0

/-! ### Lemas Auxiliares de Contagem, Papéis e Identidades Disjuntas -/

theorem activeCount_map {Role : Type} (f : SubUnit Role → SubUnit Role)
    (hPhase : ∀ u, (f u).phase = u.phase) :
    ∀ units : List (SubUnit Role), activeCount (units.map f) = activeCount units
  | [] => rfl
  | u :: us => by
      simp only [List.map_cons, activeCount, hPhase u]
      rw [activeCount_map f hPhase us]

theorem roleInstantiated_map {Role : Type} (f : SubUnit Role → SubUnit Role)
    (hPhase : ∀ u, (f u).phase = u.phase)
    (hRole  : ∀ u, (f u).role = u.role)
    (units : List (SubUnit Role)) (r : Role) :
    roleInstantiated units r → roleInstantiated (units.map f) r := by
  intro ⟨u, hu, hAct, hR⟩
  refine ⟨f u, List.mem_map.mpr ⟨u, hu, rfl⟩, ?_, ?_⟩
  · rw [hPhase u, hAct]
  · rw [hRole u, hR]

theorem activeCount_apoptosisReplace {Role : Type} (deadId : Nat) (replacement : SubUnit Role)
    (hRepActive : replacement.phase = .active) :
    ∀ units : List (SubUnit Role),
      activeCount (apoptosisReplace deadId replacement units) ≥ activeCount units
  | [] => by simp [apoptosisReplace, activeCount]
  | u :: us => by
      have ih := activeCount_apoptosisReplace deadId replacement hRepActive us
      by_cases hId : u.unitId = deadId
      · simp [apoptosisReplace, hId, activeCount, hRepActive]
        cases u.phase <;> simp <;> omega
      · simp [apoptosisReplace, hId, activeCount]
        omega

theorem roleInstantiated_apoptosisReplace {Role : Type} (deadId : Nat) (replacement : SubUnit Role)
    (r : Role) (hRepActive : replacement.phase = .active) :
    ∀ units : List (SubUnit Role),
      (∀ u ∈ units, u.unitId = deadId → replacement.role = u.role) →
      roleInstantiated units r →
      roleInstantiated (apoptosisReplace deadId replacement units) r
  | [], _, ⟨_, hu, _, _⟩ => by cases hu
  | hd :: tl, hMatch, ⟨u, hu, hAct, hRole⟩ => by
      cases List.mem_cons.mp hu with
      | inl heq =>
          subst heq
          by_cases hId : u.unitId = deadId
          · refine ⟨replacement, ?_, hRepActive, ?_⟩
            · simp [apoptosisReplace, hId]
            · rw [hMatch u (by simp) hId, hRole]
          · refine ⟨u, ?_, hAct, hRole⟩
            · simp [apoptosisReplace, hId]
      | inr hTail =>
          have hMatchTl : ∀ x ∈ tl, x.unitId = deadId → replacement.role = x.role :=
            fun x hx => hMatch x (by simp [hx])
          have ⟨w, hwMem, hwAct, hwRole⟩ :=
            roleInstantiated_apoptosisReplace deadId replacement r hRepActive tl hMatchTl
              ⟨u, hTail, hAct, hRole⟩
          refine ⟨w, ?_, hwAct, hwRole⟩
          by_cases hId : hd.unitId = deadId
          · simp [apoptosisReplace, hId, hwMem]
          · simp [apoptosisReplace, hId, hwMem]

theorem unitId_lt_freshOffset {Role : Type} :
    ∀ (units : List (SubUnit Role)) (u : SubUnit Role), u ∈ units → u.unitId < freshOffset units
  | [], _, hu => by cases hu
  | hd :: tl, u, hu => by
      simp only [freshOffset]
      cases List.mem_cons.mp hu with
      | inl heq => subst heq; omega
      | inr htl =>
          have ih := unitId_lt_freshOffset tl u htl
          omega

theorem fullSomaticTurnover_disjoint {Role Env : Type} (C : CompositeSystem Role Env) :
    CompleteTurnover C.units (fullSomaticTurnover C).units := by
  intro u1 hu1 u2 hu2
  simp only [fullSomaticTurnover] at hu2
  have ⟨u0, _, heq⟩ := List.mem_map.mp hu2
  subst heq
  simp only [regenerateUnit]
  have hlt := unitId_lt_freshOffset C.units u1 hu1
  omega

/-! ### Teoremas de Agência Composta, Apoptose e Substituição Integral (Teoremas 8–12) -/

/-- **Teorema 8 (Agregação Espacial ≠ Agência Composta — Seção 6 & Benchmark v5):** -/
theorem uncoordinated_aggregation_not_composite {Role Env : Type} (C : CompositeSystem Role Env)
    (hFail : C.resourcePool ≤ 0 ∨ C.macroFieldCoordinates = false) :
    ¬ IsCompositeAgent C := by
  intro ⟨⟨hPool, _, _⟩, hCoord, _, _⟩
  cases hFail with
  | inl hLe => omega
  | inr hFalse => rw [hFalse] at hCoord; cases hCoord

/-- **Teorema 9 (Apoptose Somática com Regeneração Preserva Agência Composta — Seção 6.1):** -/
theorem apoptosis_with_regeneration_preserves_composite {Role Env : Type}
    (C : CompositeSystem Role Env) (deadId : Nat) (replacement : SubUnit Role)
    (hComp      : IsCompositeAgent C)
    (hRepActive : replacement.phase = .active)
    (hRoleMatch : ∀ u ∈ C.units, u.unitId = deadId → replacement.role = u.role) :
    IsCompositeAgent (apoptosisTransition C deadId replacement) := by
  have ⟨⟨hPool, hQuorum, hRoles⟩, hCoord, hEnv, hGain⟩ := hComp
  refine ⟨⟨hPool, ?_, ?_⟩, hCoord, hEnv, hGain⟩
  · simp only [apoptosisTransition]
    have hGe := activeCount_apoptosisReplace deadId replacement hRepActive C.units
    omega
  · intro r hr
    simp only [apoptosisTransition]
    exact roleInstantiated_apoptosisReplace deadId replacement r hRepActive C.units hRoleMatch (hRoles r hr)

/-- **Teorema 10 (Substituição Integral de 100% dos Sub-Agentes Preserva o Fechamento Macroscópico):** -/
theorem complete_turnover_preserves_composite {Role Env : Type}
    (C : CompositeSystem Role Env) (hComp : IsCompositeAgent C) :
    IsCompositeAgent (fullSomaticTurnover C) ∧ CompleteTurnover C.units (fullSomaticTurnover C).units := by
  refine ⟨?_, fullSomaticTurnover_disjoint C⟩
  have ⟨⟨hPool, hQuorum, hRoles⟩, hCoord, hEnv, hGain⟩ := hComp
  refine ⟨⟨hPool, ?_, ?_⟩, hCoord, hEnv, hGain⟩
  · simp only [fullSomaticTurnover]
    rw [activeCount_map (regenerateUnit (freshOffset C.units)) (fun _ => rfl) C.units]
    exact hQuorum
  · intro r hr
    simp only [fullSomaticTurnover]
    exact roleInstantiated_map (regenerateUnit (freshOffset C.units)) (fun _ => rfl) (fun _ => rfl) C.units r (hRoles r hr)

/-- **Teorema 11 (Ponte Multi-Escala Blindada — Princípio 4 & Seção 6):**
    Todo Agente Composto C instancia um Agente Intrínseco de Regime 4 (satisfazendo SCC_C,
    sensibilidade intervencional e E_A qualificado) na escala macroscópica. -/
theorem composite_is_macro_intrinsic_agent {Role Env : Type}
    (C : CompositeSystem Role Env) (macroDelib : Bool) (hComp : IsCompositeAgent C) :
    isIntrinsicAgent (classify (toMacroSystem C macroDelib)) := by
  have ⟨_, hCoord, ⟨e0, he0⟩, hGain⟩ := hComp
  have hMacroCore : HasClosedMaintenanceCore (toMacroSystem C macroDelib).org := by
    simp only [toMacroSystem, hCoord, ite_true]
    exact closedOrg_has_core
  have hMacroSens : InterventionallySensitive (toMacroSystem C macroDelib).policy := by
    simp only [toMacroSystem, hCoord, ite_true]
    exact ⟨0, 20, 0, by decide⟩
  have hClos : DispositionalClosure (toMacroSystem C macroDelib) := by
    refine ⟨hMacroCore, hMacroSens, ?_, ?_⟩
    · exact ⟨e0, he0, (hGain e0 he0).1, trivial⟩
    · intro e ⟨he, _, _⟩
      exact (hGain e he).2
  unfold isIntrinsicAgent classify
  cases macroDelib <;> simp [toMacroSystem, isOpenOrReactivable, hCoord, hClos]

/-- **Teorema 12 (Invariância do Regime 4 Macroscópico sob 100% de Rotatividade Somática):** -/
theorem turnover_preserves_macro_regime4 {Role Env : Type}
    (C : CompositeSystem Role Env) (macroDelib : Bool) (hComp : IsCompositeAgent C) :
    isIntrinsicAgent (classify (toMacroSystem (fullSomaticTurnover C) macroDelib)) ∧
    CompleteTurnover C.units (fullSomaticTurnover C).units := by
  have ⟨hTurnComp, hDisj⟩ := complete_turnover_preserves_composite C hComp
  exact ⟨composite_is_macro_intrinsic_agent (fullSomaticTurnover C) macroDelib hTurnComp, hDisj⟩

/-! ### Testemunhas Concretas de Rotatividade Integral e Apoptose (Alinhadas ao Benchmark v10) -/

inductive TissueRole where
  | metabolic
  | boundary
  | signaling
  deriving DecidableEq, Repr

def baselineCollective : CompositeSystem TissueRole TwoEnv where
  units := [
    { unitId := 1, role := .metabolic, phase := .active },
    { unitId := 2, role := .boundary,  phase := .active },
    { unitId := 3, role := .signaling, phase := .active }
  ]
  requiredRoles         := [.metabolic, .boundary, .signaling]
  minQuorum             := 3
  resourcePool          := 100
  macroFieldCoordinates := true
  inFormativeEnvelope   := fun e => e = .formative
  macroSurvProbPi       := fun
    | .formative   => 9960
    | .adversarial => 7500
  macroSurvProbPi0      := fun
    | .formative   => 0
    | .adversarial => 0

theorem baselineCollective_is_composite : IsCompositeAgent baselineCollective := by
  refine ⟨⟨by decide, by decide, ?_⟩, rfl, ⟨.formative, rfl⟩, ?_⟩
  · intro r _
    cases r with
    | metabolic => exact ⟨{ unitId := 1, role := .metabolic, phase := .active }, by simp [baselineCollective], rfl, rfl⟩
    | boundary  => exact ⟨{ unitId := 2, role := .boundary,  phase := .active }, by simp [baselineCollective], rfl, rfl⟩
    | signaling => exact ⟨{ unitId := 3, role := .signaling, phase := .active }, by simp [baselineCollective], rfl, rfl⟩
  · intro e he
    subst he
    exact ⟨by decide, by decide⟩

theorem baselineCollective_survives_100pct_turnover :
    isIntrinsicAgent (classify (toMacroSystem (fullSomaticTurnover baselineCollective) false)) ∧
    CompleteTurnover baselineCollective.units (fullSomaticTurnover baselineCollective).units :=
  turnover_preserves_macro_regime4 baselineCollective false baselineCollective_is_composite

def apoptoticReplacement : SubUnit TissueRole :=
  { unitId := 42, role := .metabolic, phase := .active }

theorem baselineCollective_survives_apoptosis :
    IsCompositeAgent (apoptosisTransition baselineCollective 1 apoptoticReplacement) ∧
    ({ unitId := 1, role := .metabolic, phase := .extinct } ∈
      (apoptosisTransition baselineCollective 1 apoptoticReplacement).units) := by
  refine ⟨?_, by simp [apoptosisTransition, apoptosisReplace, baselineCollective]⟩
  apply apoptosis_with_regeneration_preserves_composite baselineCollective 1 apoptoticReplacement
    baselineCollective_is_composite rfl
  intro u hu hId
  simp only [baselineCollective, List.mem_cons] at hu
  cases hu with
  | inl h1 => subst h1; rfl
  | inr h2 =>
      cases h2 with
      | inl h3 => subst h3; cases hId
      | inr h4 =>
          cases h4 with
          | inl h5 => subst h5; cases hId
          | inr h6 => cases h6

end GTA_Core_v0_6
