import GTA.Closure

/-!
# GTA.CoarseGraining — Quotient graphs and contraction of closed blocks

Formalizes `DESIGN.md` §8 ("Coarse-graining"): contracting closed blocks
creates no new organization and preserves those that keep at least two nodes
in the quotient, whereas contracting non-closed blocks can create organizations.
-/

namespace GTA

variable {N Q : Type}

/-- Directed quotient graph obtained by mapping nodes along `p`. -/
def Graph.quotient (G : Graph N) (p : N → Q) : Graph Q :=
  ⟨fun kind q r => ∃ a b, p a = q ∧ p b = r ∧ G.edge kind a b⟩

/-- Surjective map `p` whose fibres are singletons or closed sets in `G`. -/
structure Graph.Contraction (G : Graph N) (p : N → Q) : Prop where
  surjective : ∀ q, ∃ a, p a = q
  fibre : ∀ q, (∃ a, ∀ b, p b = q ↔ b = a) ∨ G.Closed (fun a => p a = q)

/-- Lifts a path inside `S` in `G` to a path inside the image of `S` in `G.quotient p`. -/
theorem transGen_stepIn_quotient {G : Graph N} (p : N → Q) {S : N → Prop} {a b : N}
    (hab : Relation.TransGen (G.StepIn S) a b) :
    Relation.TransGen ((G.quotient p).StepIn (fun q => ∃ x, p x = q ∧ S x)) (p a) (p b) := by
  have step : ∀ {x y : N}, G.StepIn S x y →
      (G.quotient p).StepIn (fun q => ∃ z, p z = q ∧ S z) (p x) (p y) := by
    intro x y ⟨hx, hy, kind, hedge⟩
    exact ⟨⟨x, rfl, hx⟩, ⟨y, rfl, hy⟩, kind, x, y, rfl, rfl, hedge⟩
  induction hab with
  | single h => exact Relation.TransGen.single (step h)
  | tail _ h ih => exact Relation.TransGen.tail ih (step h)

/-- Projects a closed set `S` in `G` to a closed set in `G.quotient p`. -/
theorem Graph.Closed.quotient {G : Graph N} (p : N → Q) {S : N → Prop} (hS : G.Closed S) :
    (G.quotient p).Closed (fun q => ∃ x, p x = q ∧ S x) := by
  refine ⟨?_, ?_⟩
  · intro q r ⟨a, hpa, ha⟩ ⟨b, hpb, hb⟩ hqr
    have hab : a ≠ b := fun h => hqr (hpa.symm.trans (h ▸ hpb))
    subst hpa hpb
    exact transGen_stepIn_quotient p (hS.connected a b ha hb hab)
  · intro q ⟨b, hpb, hb⟩
    obtain ⟨a, ha, hedge⟩ := hS.produced b hb
    exact ⟨p a, ⟨a, rfl, ha⟩, a, b, rfl, hpb, hedge⟩

/-- Connects distinct nodes of the same fibre inside a preimage set under a contraction. -/
theorem Graph.Contraction.transGen_fibre {G : Graph N} {p : N → Q} (hp : G.Contraction p)
    {T : Q → Prop} {a b : N} (ha : T (p a)) (hab : p a = p b) (hne : a ≠ b) :
    Relation.TransGen (G.StepIn (fun x => T (p x))) a b := by
  rcases hp.fibre (p a) with ⟨c, hc⟩ | hClosed
  · exact absurd (((hc a).mp rfl).trans ((hc b).mp hab.symm).symm) hne
  · have hRefl : G.Extends G := fun _ _ _ h => h
    have hSub : ∀ x, p x = p a → T (p x) := fun x hx => hx ▸ ha
    exact transGen_mono (fun _ _ => Graph.StepIn.mono hRefl hSub)
      (hClosed.connected a b rfl hab.symm hne)

/-- Lifts a single step in `G.quotient p` inside `T` to a path between arbitrary fibre elements. -/
theorem Graph.Contraction.stepIn_preimage {G : Graph N} {p : N → Q} (hp : G.Contraction p)
    {T : Q → Prop} {q r : Q} (hqr : (G.quotient p).StepIn T q r) {a b : N}
    (ha : p a = q) (hb : p b = r) :
    Relation.TransGen (G.StepIn (fun x => T (p x))) a b := by
  obtain ⟨hTq, hTr, kind, a', b', ha', hb', hedge⟩ := hqr
  have hTa' : T (p a') := ha' ▸ hTq
  have hTb' : T (p b') := hb' ▸ hTr
  have mid : G.StepIn (fun x => T (p x)) a' b' := ⟨hTa', hTb', kind, hedge⟩
  have h1 : Relation.TransGen (G.StepIn (fun x => T (p x))) a b' := by
    by_cases haa' : a = a'
    · subst haa'; exact Relation.TransGen.single mid
    · exact Relation.TransGen.tail
        (hp.transGen_fibre (ha ▸ hTq) (ha.trans ha'.symm) haa') mid
  by_cases hb'b : b' = b
  · subst hb'b; exact h1
  · exact Relation.TransGen.trans h1
      (hp.transGen_fibre hTb' (hb'.trans hb.symm) hb'b)

/-- Lifts a path in `G.quotient p` inside `T` to a path between arbitrary fibre elements. -/
theorem Graph.Contraction.transGen_preimage {G : Graph N} {p : N → Q} (hp : G.Contraction p)
    {T : Q → Prop} {q r : Q} (hqr : Relation.TransGen ((G.quotient p).StepIn T) q r)
    {a b : N} (ha : p a = q) (hb : p b = r) :
    Relation.TransGen (G.StepIn (fun x => T (p x))) a b := by
  induction hqr generalizing b with
  | single hstep => exact hp.stepIn_preimage hstep ha hb
  | @tail m r _ hstep ih =>
    obtain ⟨c, hc⟩ := hp.surjective m
    exact Relation.TransGen.trans (ih hc) (hp.stepIn_preimage hstep hc hb)

/-- Lifts a closed set `T` in `G.quotient p` to its preimage in `G` under a contraction. -/
theorem Graph.Contraction.closed_preimage {G : Graph N} {p : N → Q} (hp : G.Contraction p)
    {T : Q → Prop} (hT : (G.quotient p).Closed T) : G.Closed (fun a => T (p a)) := by
  refine ⟨?_, ?_⟩
  · intro a b ha hb hab
    by_cases hpab : p a = p b
    · exact hp.transGen_fibre ha hpab hab
    · exact hp.transGen_preimage (hT.connected (p a) (p b) ha hb hpab) rfl rfl
  · intro b hb
    rcases hp.fibre (p b) with ⟨c, hc⟩ | hClosed
    · obtain ⟨q, hTq, x, y, hpx, hpy, hedge⟩ := hT.produced (p b) hb
      have hbc : b = c := (hc b).mp rfl
      have hyc : y = c := (hc y).mp hpy
      have hyb : y = b := hyc.trans hbc.symm
      exact ⟨x, hpx ▸ hTq, hyb ▸ hedge⟩
    · obtain ⟨x, hpx, hedge⟩ := hClosed.produced b rfl
      exact ⟨x, hpx ▸ hb, hedge⟩

/-- Characterizes organizations of `G.quotient p` as non-collapsed preimage organizations in `G`. -/
theorem Graph.Contraction.organization_iff {G : Graph N} {p : N → Q} (hp : G.Contraction p)
    (T : Q → Prop) : (G.quotient p).Organization T ↔
      (∃ q r, T q ∧ T r ∧ q ≠ r) ∧ G.Organization (fun a => T (p a)) := by
  constructor
  · intro hOrg
    refine ⟨hOrg.two, ⟨hp.closed_preimage hOrg.closed, ?_, ?_⟩⟩
    · obtain ⟨q, r, hTq, hTr, hqr⟩ := hOrg.two
      obtain ⟨a, rfl⟩ := hp.surjective q
      obtain ⟨b, rfl⟩ := hp.surjective r
      exact ⟨a, b, hTq, hTr, fun h => hqr (congrArg p h)⟩
    · intro U hU hSub a haU
      have hSubQ : ∀ q, T q → ∃ x, p x = q ∧ U x := by
        intro q hTq
        obtain ⟨x, rfl⟩ := hp.surjective q
        exact ⟨x, rfl, hSub x hTq⟩
      exact hOrg.maximal (fun q => ∃ x, p x = q ∧ U x) (hU.quotient p) hSubQ (p a) ⟨a, rfl, haU⟩
  · intro ⟨hTwo, hOrg⟩
    have hClosedQ : (G.quotient p).Closed T := by
      have hImg := hOrg.closed.quotient p
      have hEq : (fun q => ∃ x, p x = q ∧ T (p x)) = T := by
        funext q
        exact propext ⟨fun ⟨_, hx, hTx⟩ => hx ▸ hTx, fun hTq =>
          let ⟨x, hx⟩ := hp.surjective q
          ⟨x, hx, hx ▸ hTq⟩⟩
      exact hEq ▸ hImg
    refine ⟨hClosedQ, hTwo, ?_⟩
    intro U hU hSub q hUq
    obtain ⟨a, rfl⟩ := hp.surjective q
    exact hOrg.maximal (fun x => U (p x)) (hp.closed_preimage hU) (fun x hx => hSub (p x) hx) a hUq

/-- Shows that an organization of `G` is a union of fibres of a contraction `p`. -/
theorem Graph.Contraction.organization_union_of_fibres {G : Graph N} {p : N → Q}
    (hp : G.Contraction p) {O : N → Prop} (hO : G.Organization O) {a b : N} (hab : p a = p b)
    (ha : O a) : O b := by
  rcases hp.fibre (p a) with ⟨c, hc⟩ | hClosed
  · have hac : a = c := (hc a).mp rfl
    have hbc : b = c := (hc b).mp hab.symm
    exact (hbc.trans hac.symm) ▸ ha
  · have hUnion := Graph.Closed.union hO.closed hClosed ha rfl
    exact hO.maximal (fun x => O x ∨ p x = p a) hUnion (fun _ => Or.inl) b (Or.inr hab.symm)

/-- Characterizes when an organization `O` of `G` survives as an organization in `G.quotient p`. -/
theorem Graph.Contraction.organization_survives_iff {G : Graph N} {p : N → Q}
    (hp : G.Contraction p) {O : N → Prop} (hO : G.Organization O) :
    (G.quotient p).Organization (fun q => ∃ a, p a = q ∧ O a) ↔
      ∃ a b, O a ∧ O b ∧ p a ≠ p b := by
  let T : Q → Prop := fun q => ∃ a, p a = q ∧ O a
  have hPre : (fun x => T (p x)) = O := by
    funext x
    exact propext ⟨fun ⟨a, hpa, ha⟩ => hp.organization_union_of_fibres hO hpa ha,
      fun hx => ⟨x, rfl, hx⟩⟩
  rw [hp.organization_iff T, hPre]
  constructor
  · rintro ⟨⟨q, r, ⟨a, rfl, ha⟩, ⟨b, rfl, hb⟩, hqr⟩, _⟩
    exact ⟨a, b, ha, hb, hqr⟩
  · intro ⟨a, b, ha, hb, hab⟩
    exact ⟨⟨p a, p b, ⟨a, rfl, ha⟩, ⟨b, rfl, hb⟩, hab⟩, hO⟩

open EdgeKind

/-- Quotient by `id` preserves the graph unchanged. -/
theorem quotient_id (G : Graph N) : G.quotient id = G := by
  cases G
  dsimp [Graph.quotient]
  congr
  funext kind q r
  exact propext ⟨fun ⟨_, _, ha, hb, h⟩ => ha ▸ hb ▸ h, fun h => ⟨q, r, rfl, rfl, h⟩⟩

/-- Identity map is a contraction on any graph. -/
theorem contraction_id (G : Graph N) : G.Contraction id :=
  ⟨fun q => ⟨q, rfl⟩, fun q => Or.inl ⟨q, fun _ => Iff.rfl⟩⟩

/-- Contracting a non-closed connected block can create an organization. -/
theorem contraction_without_producer_creates_organization :
    let G := Graph.ofList [(production, (0 : Fin 3), 0), (production, 2, 2), (protection, 0, 1),
      (protection, 1, 0), (protection, 1, 2), (protection, 2, 1)]
    (∀ O, ¬ G.Organization O) ∧
      (G.quotient (fun n => if n = 2 then (1 : Fin 2) else 0)).Organization (fun _ => True) := by
  intro G
  refine ⟨?_, ?_⟩
  · intro O hO
    have hno1 : ¬ O 1 := by
      intro h1
      obtain ⟨a, _, hprod⟩ := hO.closed.produced 1 h1
      simp [G, Graph.ofList] at hprod
    obtain ⟨⟨a, ha⟩, ⟨b, hb⟩, haO, hbO, hab⟩ := hO.two
    have h02 : O 0 ∧ O 2 := by
      match a, b with
      | 0, 2 => exact ⟨haO, hbO⟩
      | 2, 0 => exact ⟨hbO, haO⟩
      | 1, _ => exact absurd haO hno1
      | _, 1 => exact absurd hbO hno1
      | 0, 0 | 2, 2 => exact absurd rfl hab
      | n + 3, _ => omega
      | _, n + 3 => omega
    have hpath := hO.closed.connected 0 2 h02.1 h02.2 (by decide)
    have hinv := transGen_invariant (P := fun x : Fin 3 => x = 0) ?_ hpath rfl
    · exact absurd hinv (by decide)
    · intro x y ⟨_, hyO, k, hk⟩ hx
      subst hx
      simp [G, Graph.ofList] at hk
      rcases hk with ⟨_, rfl⟩ | ⟨_, rfl⟩
      · rfl
      · exact absurd hyO hno1
  · refine ⟨⟨?_, ?_⟩, ⟨0, 1, trivial, trivial, by decide⟩, fun _ _ _ _ _ => trivial⟩
    · intro ⟨a, ha⟩ ⟨b, hb⟩ _ _ hab
      match a, b with
      | 0, 1 =>
        exact Relation.TransGen.single
          ⟨trivial, trivial, protection, 1, 2, rfl, rfl, by simp [G, Graph.ofList]⟩
      | 1, 0 =>
        exact Relation.TransGen.single
          ⟨trivial, trivial, protection, 2, 1, rfl, rfl, by simp [G, Graph.ofList]⟩
      | 0, 0 | 1, 1 => exact absurd rfl hab
      | n + 2, _ => omega
      | _, n + 2 => omega
    · intro ⟨b, hb⟩ _
      match b with
      | 0 => exact ⟨0, trivial, 0, 0, rfl, rfl, by simp [G, Graph.ofList]⟩
      | 1 => exact ⟨1, trivial, 2, 2, rfl, rfl, by simp [G, Graph.ofList]⟩
      | n + 2 => omega

/-- Contracting a disconnected block can create an organization. -/
theorem contraction_of_disconnected_creates_organization :
    let G := Graph.ofList [(production, (0 : Fin 3), 1), (production, 1, 2)]
    (∀ O, ¬ G.Organization O) ∧
      (G.quotient (fun n => if n = 1 then (1 : Fin 2) else 0)).Organization (fun _ => True) := by
  intro G
  refine ⟨?_, ?_⟩
  · intro O hO
    have hno0 : ¬ O 0 := by
      intro h0
      obtain ⟨a, _, hprod⟩ := hO.closed.produced 0 h0
      simp [G, Graph.ofList] at hprod
    have hno1 : ¬ O 1 := by
      intro h1
      obtain ⟨a, ha, hprod⟩ := hO.closed.produced 1 h1
      simp [G, Graph.ofList] at hprod
      exact hno0 (hprod ▸ ha)
    have hno2 : ¬ O 2 := by
      intro h2
      obtain ⟨a, ha, hprod⟩ := hO.closed.produced 2 h2
      simp [G, Graph.ofList] at hprod
      exact hno1 (hprod ▸ ha)
    obtain ⟨⟨a, ha⟩, _, haO, _⟩ := hO.two
    match a with
    | 0 => exact hno0 haO
    | 1 => exact hno1 haO
    | 2 => exact hno2 haO
    | n + 3 => omega
  · refine ⟨⟨?_, ?_⟩, ⟨0, 1, trivial, trivial, by decide⟩, fun _ _ _ _ _ => trivial⟩
    · intro ⟨a, ha⟩ ⟨b, hb⟩ _ _ hab
      match a, b with
      | 0, 1 =>
        exact Relation.TransGen.single
          ⟨trivial, trivial, production, 0, 1, rfl, rfl, by simp [G, Graph.ofList]⟩
      | 1, 0 =>
        exact Relation.TransGen.single
          ⟨trivial, trivial, production, 1, 2, rfl, rfl, by simp [G, Graph.ofList]⟩
      | 0, 0 | 1, 1 => exact absurd rfl hab
      | n + 2, _ => omega
      | _, n + 2 => omega
    · intro ⟨b, hb⟩ _
      match b with
      | 0 => exact ⟨1, trivial, 1, 2, rfl, rfl, by simp [G, Graph.ofList]⟩
      | 1 => exact ⟨0, trivial, 0, 1, rfl, rfl, by simp [G, Graph.ofList]⟩
      | n + 2 => omega

end GTA
