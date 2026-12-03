import Mathlib.SetTheory.Cardinal.Finite
import Mathlib.Tactic.FinCases
import Usul.Cat.Factor
import Usul.Hukm

/-! The cardinality bridge counts actual functions on the case domain,
not arbitrary extensions on unreachable feature values. Consistency and
inhabited answer carrier are explicit; no source or ruling authority follows. -/

namespace UsulMathlib.IDAIdentifiability

open Usul Usul.Cat Usul.Schema Usul.Qiyas

variable {α F β : Type}

/-- Reachable features not attested by any supplied case. -/
abbrev FreeFeature (e : α → F) (known : Known α β) :=
  { f : F // (∃ x, e x = f) ∧ ¬ (∃ p ∈ known, e p.1 = f) }

/-- Factorizing interpretations on the actual case domain. -/
abbrev Extension (e : α → F) (known : Known α β) :=
  { H : α → β // Factors H e ∧ Agrees H known }

/-- Read one value per free reachable feature. The choice of representative
cannot affect the answer because every extension factors through e. -/
noncomputable def readFree {e : α → F} {known : Known α β}
    (H : Extension e known) (f : FreeFeature e known) : β :=
  H.val (Classical.choose f.property.1)

theorem readFree_at {e : α → F} {known : Known α β}
    (H : Extension e known) (f : FreeFeature e known) (x : α)
    (hx : e x = f.val) : readFree H f = H.val x :=
  H.property.1 _ _ ((Classical.choose_spec f.property.1).trans hx.symm)

/-- Agreement on free features and on known cases forces agreement everywhere. -/
theorem readFree_injective {e : α → F} {known : Known α β} :
    Function.Injective (readFree (e := e) (known := known)) := by
  classical
  intro H J equal
  apply Subtype.ext
  funext x
  by_cases h : ∃ p ∈ known, e p.1 = e x
  · obtain ⟨p, hp, he⟩ := h
    exact (qiyas_determined H.property.1 H.property.2 hp he.symm).trans
      (qiyas_determined J.property.1 J.property.2 hp he.symm).symm
  · let f : FreeFeature e known := ⟨e x, ⟨⟨x, rfl⟩, h⟩⟩
    exact (readFree_at H f x rfl).symm.trans
      ((congrFun equal f).trans (readFree_at J f x rfl))

/-- Every free-feature assignment extends under consistency. Unreachable
features receive an arbitrary default only in the auxiliary function. -/
theorem readFree_surjective [Inhabited β] {e : α → F} {known : Known α β}
    (hf : FactorsOn e known) :
    Function.Surjective (readFree (e := e) (known := known)) := by
  classical
  intro a
  let b : F → β := fun f =>
    if h : (∃ x, e x = f) ∧ ¬ (∃ p ∈ known, e p.1 = f) then
      a ⟨f, h⟩ else default
  obtain ⟨H, hH, ha, hv⟩ := unattested_assignment hf b
  refine ⟨⟨H, hH, ha⟩, ?_⟩
  funext f
  let x := Classical.choose f.property.1
  have hx : e x = f.val := Classical.choose_spec f.property.1
  have missing : ∀ p ∈ known, e p.1 ≠ e x := by
    intro p hp he
    exact f.property.2 ⟨p, hp, he.trans hx⟩
  calc
    readFree (⟨H, hH, ha⟩ : Extension e known) f = H x := rfl
    _ = b (e x) := hv x missing
    _ = b f.val := congrArg b hx
    _ = a f := by
      change (if h : (∃ x, e x = f.val) ∧ ¬ (∃ p ∈ known, e p.1 = f.val)
        then a ⟨f.val, h⟩ else default) = a f
      rw [dif_pos f.property]

/-- Restriction to the free reachable feature classes is a bijection. -/
noncomputable def extensionEquiv [Inhabited β] {e : α → F} {known : Known α β}
    (hf : FactorsOn e known) : Extension e known ≃ (FreeFeature e known → β) :=
  Equiv.ofBijective readFree ⟨readFree_injective, readFree_surjective hf⟩

/-- The exact count; only the FREE reachable feature type must be finite.
Finite answer carrier makes Nat.card an actual finite count. -/
theorem extension_card [Inhabited β] [Finite β] {e : α → F} {known : Known α β}
    [Finite (FreeFeature e known)] (hf : FactorsOn e known) :
    Nat.card (Extension e known) =
      Nat.card β ^ Nat.card (FreeFeature e known) :=
  (Nat.card_congr (extensionEquiv hf)).trans Nat.card_fun

/-- Conflicting labels make the extension type empty, not just small. -/
theorem extension_empty_of_inconsistent [Inhabited β] {e : α → F}
    {known : Known α β} (hf : ¬ FactorsOn e known) : IsEmpty (Extension e known) :=
  ⟨fun H => hf (factorsOn_iff_extension.mpr ⟨H.val, H.property.1, H.property.2⟩)⟩

theorem extension_card_inconsistent [Inhabited β] {e : α → F}
    {known : Known α β} (hf : ¬ FactorsOn e known) :
    Nat.card (Extension e known) = 0 := by
  letI := extension_empty_of_inconsistent hf
  exact Nat.card_of_isEmpty

/-- The actual five-constructor ruling type, without new normative operations. -/
def hukmEquiv : Hukm ≃ Fin 5 where
  toFun h := match h with
    | .haram => 0
    | .makruh => 1
    | .mubah => 2
    | .mandub => 3
    | .wajib => 4
  invFun i := match i.val with
    | 0 => .haram
    | 1 => .makruh
    | 2 => .mubah
    | 3 => .mandub
    | _ => .wajib
  left_inv h := by cases h <;> rfl
  right_inv i := by fin_cases i <;> rfl

theorem hukm_card : Nat.card Hukm = 5 := Nat.card_eq_of_equiv_fin hukmEquiv

theorem hukm_extension_card {e : α → F} {known : Known α Hukm}
    [Finite (FreeFeature e known)] (hf : FactorsOn e known) :
    Nat.card (Extension e known) = 5 ^ Nat.card (FreeFeature e known) := by
  letI : Finite Hukm := Finite.of_injective hukmEquiv hukmEquiv.injective
  rw [extension_card hf, hukm_card]

#print axioms readFree_at
#print axioms readFree_injective
#print axioms readFree_surjective
#print axioms extension_card
#print axioms extension_card_inconsistent
#print axioms hukm_extension_card

end UsulMathlib.IDAIdentifiability
