import Mathlib.SetTheory.Cardinal.Finite
import Usul.Cat.FactorCount

/-! The core constructs the actual bijection, including empty answer carriers.
Mathlib interprets it as an equivalence and numerical cardinality. -/
namespace UsulMathlib.IDAIdentifiability

open Usul Usul.Cat Usul.Schema Usul.Qiyas
open Usul.Cat.FactorCount (Bijection)
variable {α F β : Type}

abbrev FreeFeature (e : α → F) (known : Known α β) :=
  FactorCount.Unattested e known

abbrev Extension (e : α → F) (known : Known α β) :=
  FactorCount.Extensions e known

def toEquiv {X Y : Type} (b : Bijection X Y) : X ≃ Y where
  toFun := b.forward
  invFun := b.backward
  left_inv := b.left_inv
  right_inv := b.right_inv

noncomputable def readFree {e : α → F} {known : Known α β}
    (H : Extension e known) (f : FreeFeature e known) : β :=
  ((FactorCount.reachableBijection e known).forward H).val f.val

theorem readFree_at {e : α → F} {known : Known α β}
    (H : Extension e known) (f : FreeFeature e known) (x : α)
    (hx : e x = f.val.val) : readFree H f = H.val x :=
  H.property.1 _ _ (f.val.property.choose_spec.trans hx.symm)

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
  · let f : FreeFeature e known := ⟨FactorCount.reach e x, h⟩
    exact (readFree_at H f x rfl).symm.trans
      ((congrFun equal f).trans (readFree_at J f x rfl))

noncomputable def extensionEquiv {e : α → F} {known : Known α β}
    (hf : FactorsOn e known) : Extension e known ≃ (FreeFeature e known → β) :=
  toEquiv (FactorCount.extensionBijection e known hf)

theorem extensionEquiv_forward {e : α → F} {known : Known α β}
    (hf : FactorsOn e known) (H : Extension e known) :
    extensionEquiv hf H = readFree H := rfl

theorem readFree_surjective {e : α → F} {known : Known α β}
    (hf : FactorsOn e known) :
    Function.Surjective (readFree (e := e) (known := known)) := by
  intro a
  exact ⟨(extensionEquiv hf).symm a, (extensionEquiv hf).apply_symm_apply a⟩

theorem extension_card [Finite β] {e : α → F} {known : Known α β}
    [Finite (FreeFeature e known)] (hf : FactorsOn e known) :
    Nat.card (Extension e known) =
      Nat.card β ^ Nat.card (FreeFeature e known) :=
  (Nat.card_congr (extensionEquiv hf)).trans Nat.card_fun

theorem extension_empty_of_inconsistent {e : α → F}
    {known : Known α β} (hf : ¬ FactorsOn e known) : IsEmpty (Extension e known) :=
  ⟨fun H => Fin.elim0 ((FactorCount.inconsistentCount e known hf).forward H)⟩

theorem extension_card_inconsistent {e : α → F}
    {known : Known α β} (hf : ¬ FactorsOn e known) :
    Nat.card (Extension e known) = 0 := by
  letI := extension_empty_of_inconsistent hf
  exact Nat.card_of_isEmpty

def hukmEquiv : Hukm ≃ Fin 5 := toEquiv FactorCount.hukmIndex

theorem hukm_card : Nat.card Hukm = 5 :=
  (Nat.card_congr hukmEquiv).trans (by simp)

theorem hukm_extension_card {e : α → F} {known : Known α Hukm}
    [Finite (FreeFeature e known)] (hf : FactorsOn e known) :
    Nat.card (Extension e known) = 5 ^ Nat.card (FreeFeature e known) := by
  letI : Finite Hukm := Finite.of_injective hukmEquiv hukmEquiv.injective
  rw [extension_card hf, hukm_card]

theorem indexed_card {e : α → F} {known : Known α β}
    (hf : FactorsOn e known) {n m : Nat}
    (freeIndex : Bijection (FreeFeature e known) (Fin n))
    (answerIndex : Bijection β (Fin m)) :
    Nat.card (Extension e known) = m ^ n :=
  (Nat.card_congr (toEquiv
    (FactorCount.extensionCount e known hf freeIndex answerIndex))).trans (by simp)

#print axioms extensionEquiv_forward
#print axioms indexed_card
#print axioms extension_card
#print axioms extension_card_inconsistent
#print axioms hukm_extension_card
end UsulMathlib.IDAIdentifiability
