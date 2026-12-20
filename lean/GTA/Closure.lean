/-!
# GTA.Closure — Closed sets and organizations in maintenance graphs

Formalizes `DESIGN.md` §2 ("Maintenance graph", "Organization") and §8
("Composition monotonicity"): closed constraint sets join along shared members,
survive added edges, and extend to maximal organizations.
-/

namespace GTA

/-- Kind of maintenance edge between constraints: production or protection. -/
inductive EdgeKind where
  | production
  | protection
  deriving DecidableEq

/-- Directed maintenance graph over constraint nodes of type `N` with typed edges. -/
structure Graph (N : Type) where
  edge : EdgeKind → N → N → Prop

variable {N : Type}

/-- Builds a graph whose edges are the tuples present in `edges`. -/
def Graph.ofList (edges : List (EdgeKind × N × N)) : Graph N :=
  ⟨fun kind a b => (kind, a, b) ∈ edges⟩

/-- Single directed step from `a` to `b` in `G` with both endpoints in `S`. -/
def Graph.StepIn (G : Graph N) (S : N → Prop) (a b : N) : Prop :=
  S a ∧ S b ∧ ∃ kind, G.edge kind a b

/-- Predicate that `S` is strongly connected inside `S` and each member has a producer in `S`. -/
structure Graph.Closed (G : Graph N) (S : N → Prop) : Prop where
  connected : ∀ a b, S a → S b → a ≠ b → Relation.TransGen (G.StepIn S) a b
  produced : ∀ b, S b → ∃ a, S a ∧ G.edge .production a b

/-- Maximal closed set with at least two distinct constraints. -/
structure Graph.Organization (G : Graph N) (S : N → Prop) : Prop where
  closed : G.Closed S
  two : ∃ a b, S a ∧ S b ∧ a ≠ b
  maximal : ∀ T, G.Closed T → (∀ a, S a → T a) → ∀ a, T a → S a

/-- Predicate that graph `H` contains every typed edge of graph `G`. -/
def Graph.Extends (H G : Graph N) : Prop :=
  ∀ kind a b, G.edge kind a b → H.edge kind a b

/-- Lifts a transitive path from `r₁` to `r₂` along a pointwise implication. -/
theorem transGen_mono {r₁ r₂ : N → N → Prop} (h : ∀ a b, r₁ a b → r₂ a b)
    {a b : N} (hab : Relation.TransGen r₁ a b) : Relation.TransGen r₂ a b := by
  induction hab with
  | single hstep => exact Relation.TransGen.single (h _ _ hstep)
  | tail _ hstep ih => exact Relation.TransGen.tail ih (h _ _ hstep)

/-- Preserves predicate `P` along a transitive path when each step preserves `P`. -/
theorem transGen_invariant {r : N → N → Prop} {P : N → Prop}
    (h : ∀ a b, r a b → P a → P b) {a b : N} (hab : Relation.TransGen r a b)
    (ha : P a) : P b := by
  induction hab with
  | single hstep => exact h _ _ hstep ha
  | tail _ hstep ih => exact h _ _ hstep ih

/-- Lifts a step inside `S` in `G` to a step inside a superset `T` in an extension `H`. -/
theorem Graph.StepIn.mono {G H : Graph N} (hGH : H.Extends G) {S T : N → Prop}
    (hST : ∀ a, S a → T a) {a b : N} (hab : G.StepIn S a b) : H.StepIn T a b :=
  ⟨hST _ hab.1, hST _ hab.2.1, hab.2.2.imp fun _ h => hGH _ _ _ h⟩

theorem Graph.Closed.union {G : Graph N} {S T : N → Prop} (hS : G.Closed S) (hT : G.Closed T)
    {x : N} (hxS : S x) (hxT : T x) : G.Closed (fun a => S a ∨ T a) := by
  have hRefl : G.Extends G := fun _ _ _ h => h
  have liftS : ∀ {a b}, Relation.TransGen (G.StepIn S) a b →
      Relation.TransGen (G.StepIn (fun z => S z ∨ T z)) a b :=
    transGen_mono fun _ _ => Graph.StepIn.mono hRefl fun _ => Or.inl
  have liftT : ∀ {a b}, Relation.TransGen (G.StepIn T) a b →
      Relation.TransGen (G.StepIn (fun z => S z ∨ T z)) a b :=
    transGen_mono fun _ _ => Graph.StepIn.mono hRefl fun _ => Or.inr
  refine ⟨?_, ?_⟩
  · intro a b ha hb hab
    rcases ha with haS | haT <;> rcases hb with hbS | hbT
    · exact liftS (hS.connected a b haS hbS hab)
    · by_cases hax : a = x
      · subst hax
        exact liftT (hT.connected a b hxT hbT hab)
      · have h1 := liftS (hS.connected a x haS hxS hax)
        by_cases hxb : x = b
        · subst hxb; exact h1
        · exact Relation.TransGen.trans h1 (liftT (hT.connected x b hxT hbT hxb))
    · by_cases hax : a = x
      · subst hax
        exact liftS (hS.connected a b hxS hbS hab)
      · have h1 := liftT (hT.connected a x haT hxT hax)
        by_cases hxb : x = b
        · subst hxb; exact h1
        · exact Relation.TransGen.trans h1 (liftS (hS.connected x b hxS hbS hxb))
    · exact liftT (hT.connected a b haT hbT hab)
  · intro b hb
    rcases hb with hbS | hbT
    · obtain ⟨a, haS, ha⟩ := hS.produced b hbS
      exact ⟨a, Or.inl haS, ha⟩
    · obtain ⟨a, haT, ha⟩ := hT.produced b hbT
      exact ⟨a, Or.inr haT, ha⟩

theorem Graph.Closed.of_extends {G H : Graph N} (h : H.Extends G) {S : N → Prop}
    (hS : G.Closed S) : H.Closed S := by
  refine ⟨?_, ?_⟩
  · intro a b ha hb hab
    exact transGen_mono (fun _ _ => Graph.StepIn.mono h fun _ hz => hz)
      (hS.connected a b ha hb hab)
  · intro b hb
    obtain ⟨a, haS, ha⟩ := hS.produced b hb
    exact ⟨a, haS, h .production a b ha⟩

theorem Graph.Closed.exists_organization {G : Graph N} {S : N → Prop} (hS : G.Closed S)
    (two : ∃ a b, S a ∧ S b ∧ a ≠ b) : ∃ O, G.Organization O ∧ ∀ a, S a → O a := by
  obtain ⟨x, y, hxS, hyS, hxy⟩ := two
  let O : N → Prop := fun a => ∃ T, G.Closed T ∧ T x ∧ T a
  have hSO : ∀ a, S a → O a := fun a ha => ⟨S, hS, hxS, ha⟩
  have hRefl : G.Extends G := fun _ _ _ h => h
  refine ⟨O, ⟨⟨?_, ?_⟩, ⟨x, y, hSO x hxS, hSO y hyS, hxy⟩, ?_⟩, hSO⟩
  · intro a b ⟨T₁, hT₁, hx₁, ha₁⟩ ⟨T₂, hT₂, hx₂, hb₂⟩ hab
    have hU := Graph.Closed.union hT₁ hT₂ hx₁ hx₂
    have hSub : ∀ z, T₁ z ∨ T₂ z → O z := fun z hz =>
      hz.elim (fun hz₁ => ⟨T₁, hT₁, hx₁, hz₁⟩) (fun hz₂ => ⟨T₂, hT₂, hx₂, hz₂⟩)
    exact transGen_mono (fun _ _ => Graph.StepIn.mono hRefl hSub)
      (hU.connected a b (Or.inl ha₁) (Or.inr hb₂) hab)
  · intro b ⟨T, hT, hx, hb⟩
    obtain ⟨a, ha, hprod⟩ := hT.produced b hb
    exact ⟨a, ⟨T, hT, hx, ha⟩, hprod⟩
  · intro T hT hOT a ha
    exact ⟨T, hT, hOT x (hSO x hxS), ha⟩

theorem Graph.Organization.exists_of_extends {G H : Graph N} (h : H.Extends G) {O : N → Prop}
    (hO : G.Organization O) : ∃ P, H.Organization P ∧ ∀ a, O a → P a :=
  (hO.closed.of_extends h).exists_organization hO.two

open EdgeKind

theorem mutual_production_organization :
    (Graph.ofList [(production, (0 : Fin 2), 1), (production, 1, 0)]).Organization (fun _ => True) := by
  refine ⟨⟨?_, ?_⟩, ⟨0, 1, trivial, trivial, by decide⟩, fun _ _ _ _ _ => trivial⟩
  · intro ⟨a, ha⟩ ⟨b, hb⟩ _ _ hab
    match a, b with
    | 0, 1 => exact Relation.TransGen.single ⟨trivial, trivial, production, by simp [Graph.ofList]⟩
    | 1, 0 => exact Relation.TransGen.single ⟨trivial, trivial, production, by simp [Graph.ofList]⟩
    | 0, 0 | 1, 1 => exact absurd rfl hab
    | n + 2, _ => omega
    | _, n + 2 => omega
  · intro ⟨b, hb⟩ _
    match b with
    | 0 => exact ⟨1, trivial, by simp [Graph.ofList]⟩
    | 1 => exact ⟨0, trivial, by simp [Graph.ofList]⟩
    | n + 2 => omega

theorem producer_with_protector_organization :
    (Graph.ofList [(production, (0 : Fin 2), 0), (production, 0, 1), (protection, 1, 0)]).Organization
      (fun _ => True) := by
  refine ⟨⟨?_, ?_⟩, ⟨0, 1, trivial, trivial, by decide⟩, fun _ _ _ _ _ => trivial⟩
  · intro ⟨a, ha⟩ ⟨b, hb⟩ _ _ hab
    match a, b with
    | 0, 1 => exact Relation.TransGen.single ⟨trivial, trivial, production, by simp [Graph.ofList]⟩
    | 1, 0 => exact Relation.TransGen.single ⟨trivial, trivial, protection, by simp [Graph.ofList]⟩
    | 0, 0 | 1, 1 => exact absurd rfl hab
    | n + 2, _ => omega
    | _, n + 2 => omega
  · intro ⟨b, hb⟩ _
    match b with
    | 0 => exact ⟨0, trivial, by simp [Graph.ofList]⟩
    | 1 => exact ⟨0, trivial, by simp [Graph.ofList]⟩
    | n + 2 => omega

theorem mutual_protection_not_closed :
    ¬ (Graph.ofList [(protection, (0 : Fin 2), 1), (protection, 1, 0)]).Closed (fun _ => True) := by
  intro hC
  obtain ⟨_, _, hprod⟩ := hC.produced 0 trivial
  simp [Graph.ofList] at hprod

theorem external_producer_not_closed :
    ¬ (Graph.ofList [(production, (0 : Fin 2), 1), (protection, 1, 0)]).Closed (fun _ => True) := by
  intro hC
  obtain ⟨a, _, hprod⟩ := hC.produced 0 trivial
  simp [Graph.ofList] at hprod

theorem self_producer_closed_not_organization :
    (Graph.ofList [(production, (0 : Fin 1), 0)]).Closed (fun _ => True) ∧
      ¬ (Graph.ofList [(production, (0 : Fin 1), 0)]).Organization (fun _ => True) := by
  refine ⟨⟨?_, ?_⟩, ?_⟩
  · intro ⟨a, ha⟩ ⟨b, hb⟩ _ _ hab
    have : (⟨a, ha⟩ : Fin 1) = ⟨b, hb⟩ := by ext; omega
    exact absurd this hab
  · intro ⟨b, hb⟩ _
    have : b = 0 := by omega
    subst this
    exact ⟨0, trivial, by simp [Graph.ofList]⟩
  · intro hO
    obtain ⟨⟨a, ha⟩, ⟨b, hb⟩, _, _, hab⟩ := hO.two
    have : (⟨a, ha⟩ : Fin 1) = ⟨b, hb⟩ := by ext; omega
    exact hab this

theorem disconnected_not_closed :
    ¬ (Graph.ofList [(production, (0 : Fin 2), 0), (production, 1, 1)]).Closed (fun _ => True) := by
  intro hC
  have hpath := hC.connected 0 1 trivial trivial (by decide)
  have hinv := transGen_invariant (P := fun x : Fin 2 => x = 0) ?_ hpath rfl
  · exact absurd hinv (by decide)
  · intro x y ⟨_, _, k, hk⟩ hx
    subst hx
    simp [Graph.ofList] at hk
    exact hk.2

theorem one_way_not_closed :
    ¬ (Graph.ofList [(production, (0 : Fin 2), 0), (production, 1, 1), (protection, 0, 1)]).Closed
      (fun _ => True) := by
  intro hC
  have hpath := hC.connected 1 0 trivial trivial (by decide)
  have hinv := transGen_invariant (P := fun x : Fin 2 => x = 1) ?_ hpath rfl
  · exact absurd hinv (by decide)
  · intro x y ⟨_, _, k, hk⟩ hx
    subst hx
    simp [Graph.ofList] at hk
    exact hk.2

theorem connected_outside_not_closed :
    ¬ (Graph.ofList [(production, (0 : Fin 3), 0), (production, 1, 1), (protection, 0, 2),
      (protection, 2, 1), (protection, 1, 2), (protection, 2, 0)]).Closed (fun a => a ≠ 2) := by
  intro hC
  have hpath := hC.connected 0 1 (by decide) (by decide) (by decide)
  have hinv := transGen_invariant (P := fun x : Fin 3 => x = 0) ?_ hpath rfl
  · exact absurd hinv (by decide)
  · intro x y ⟨_, hyS, k, hk⟩ hx
    subst hx
    simp [Graph.ofList] at hk
    rcases hk with ⟨_, rfl⟩ | ⟨_, rfl⟩
    · rfl
    · exact absurd rfl hyS

theorem closed_subset_not_organization :
    (Graph.ofList [(production, (0 : Fin 3), 1), (production, 1, 0), (production, 1, 2),
      (production, 2, 1)]).Closed (fun a => a ≠ 2) ∧
    ¬ (Graph.ofList [(production, (0 : Fin 3), 1), (production, 1, 0), (production, 1, 2),
      (production, 2, 1)]).Organization (fun a => a ≠ 2) := by
  let G := Graph.ofList [(production, (0 : Fin 3), 1), (production, 1, 0),
    (production, 1, 2), (production, 2, 1)]
  have hClosed : G.Closed (fun a => a ≠ 2) := by
    refine ⟨?_, ?_⟩
    · intro ⟨a, ha⟩ ⟨b, hb⟩ haS hbS hab
      match a, b with
      | 0, 1 => exact Relation.TransGen.single ⟨haS, hbS, production, by simp [G, Graph.ofList]⟩
      | 1, 0 => exact Relation.TransGen.single ⟨haS, hbS, production, by simp [G, Graph.ofList]⟩
      | 0, 0 | 1, 1 => exact absurd rfl hab
      | 2, _ => exact absurd rfl haS
      | _, 2 => exact absurd rfl hbS
      | n + 3, _ => omega
      | _, n + 3 => omega
    · intro ⟨b, hb⟩ hbS
      match b with
      | 0 => exact ⟨1, by decide, by simp [G, Graph.ofList]⟩
      | 1 => exact ⟨0, by decide, by simp [G, Graph.ofList]⟩
      | 2 => exact absurd rfl hbS
      | n + 3 => omega
  refine ⟨hClosed, ?_⟩
  intro hO
  have hAll : G.Closed (fun _ => True) := by
    refine ⟨?_, ?_⟩
    · intro ⟨a, ha⟩ ⟨b, hb⟩ _ _ hab
      have s01 : G.StepIn (fun _ => True) 0 1 := ⟨trivial, trivial, production, by simp [G, Graph.ofList]⟩
      have s10 : G.StepIn (fun _ => True) 1 0 := ⟨trivial, trivial, production, by simp [G, Graph.ofList]⟩
      have s12 : G.StepIn (fun _ => True) 1 2 := ⟨trivial, trivial, production, by simp [G, Graph.ofList]⟩
      have s21 : G.StepIn (fun _ => True) 2 1 := ⟨trivial, trivial, production, by simp [G, Graph.ofList]⟩
      match a, b with
      | 0, 1 => exact Relation.TransGen.single s01
      | 1, 0 => exact Relation.TransGen.single s10
      | 1, 2 => exact Relation.TransGen.single s12
      | 2, 1 => exact Relation.TransGen.single s21
      | 0, 2 => exact Relation.TransGen.tail (Relation.TransGen.single s01) s12
      | 2, 0 => exact Relation.TransGen.tail (Relation.TransGen.single s21) s10
      | 0, 0 | 1, 1 | 2, 2 => exact absurd rfl hab
      | n + 3, _ => omega
      | _, n + 3 => omega
    · intro ⟨b, hb⟩ _
      match b with
      | 0 => exact ⟨1, trivial, by simp [G, Graph.ofList]⟩
      | 1 => exact ⟨0, trivial, by simp [G, Graph.ofList]⟩
      | 2 => exact ⟨1, trivial, by simp [G, Graph.ofList]⟩
      | n + 3 => omega
  exact (hO.maximal (fun _ => True) hAll (fun _ _ => trivial) 2 trivial) rfl

end GTA
