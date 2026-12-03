import UsulMathlib.IDAIdentifiability
import Usul.Cat.FactorOrder

/-! Exact cardinal recurrence for a supplied finite inventory and an exact
feasibility predicate. The model predicate can express order, equivariance
or other independently specified constraints. No normative admission follows. -/
namespace UsulMathlib.IDAConstrainedCount

open Usul Usul.Qiyas Usul.Cat.FactorCount Usul.Cat.FactorOrder
open UsulMathlib.IDAIdentifiability (toEquiv hukmEquiv)
open scoped BigOperators

variable {X : Type}

local noncomputable instance : Fintype Hukm :=
  Fintype.ofEquiv (Fin 5) hukmEquiv.symm

abbrev Models (C : (X → Hukm) → Prop) (D : Known X Hukm) :=
  {H : X → Hukm // C H ∧ Agrees H D}

/-- The branch tag is the actual value of the model, not a guessed label.
Forgetting the added label is its inverse. -/
def branch (C : (X → Hukm) → Prop) (D : Known X Hukm) (x : X) :
    Bijection (Models C D) (Σ k : Hukm, Models C ((x,k) :: D)) where
  forward H := ⟨H.val x, ⟨H.val, H.property.1, by
    intro p hp
    rcases List.mem_cons.mp hp with he | hm
    · subst p; rfl
    · exact H.property.2 p hm⟩⟩
  backward s := ⟨s.2.val, s.2.property.1,
    fun p hp => s.2.property.2 p (List.mem_cons_of_mem _ hp)⟩
  left_inv H := by apply Subtype.ext; rfl
  right_inv s := by
    rcases s with ⟨k, ⟨H, hc, ha⟩⟩
    have hk : H x = k := ha (x,k) (List.mem_cons_self ..)
    subst k
    rfl

/-- The exact disjoint-branch sum. Finite X is essential: Nat.card is zero
for infinite types and cannot otherwise serve as a finite model count. -/
theorem branch_card [Finite X] (C : (X → Hukm) → Prop)
    (D : Known X Hukm) (x : X) :
    Nat.card (Models C D) = ∑ k : Hukm, Nat.card (Models C ((x,k) :: D)) := by
  classical
  letI : Fintype X := Fintype.ofFinite X
  exact (Nat.card_congr (toEquiv (branch C D x))).trans Nat.card_sigma

/-- Every point is either still to be assigned or already attested.
Duplicates are allowed; a repeated point has only one compatible branch. -/
def Covers (remaining : List X) (D : Known X Hukm) : Prop :=
  ∀ x, x ∈ remaining ∨ ∃ k, (x,k) ∈ D

theorem covers_step {x : X} {xs : List X} {D : Known X Hukm}
    (h : Covers (x :: xs) D) (k : Hukm) : Covers xs ((x,k) :: D) := by
  intro y
  rcases h y with hm | ⟨v,hv⟩
  · rcases List.mem_cons.mp hm with he | ht
    · subst y
      exact Or.inr ⟨k, List.mem_cons_self ..⟩
    · exact Or.inl ht
  · exact Or.inr ⟨v, List.mem_cons_of_mem _ hv⟩

theorem leaf_unique (C : (X → Hukm) → Prop) (D : Known X Hukm)
    (cover : Covers [] D) (H J : Models C D) : H = J := by
  apply Subtype.ext
  funext x
  rcases cover x with hm | ⟨k,hk⟩
  · cases hm
  · exact (H.property.2 (x,k) hk).trans (J.property.2 (x,k) hk).symm

/-- Prune only using a separately justified feasibility test. An uncovered
inventory is not accepted by the soundness theorem. -/
noncomputable def searchCount (ok : Known X Hukm → Bool) :
    List X → Known X Hukm → Nat
  | [], D => if ok D = true then 1 else 0
  | x :: xs, D => if ok D = true then
      ∑ k : Hukm, searchCount ok xs ((x,k) :: D)
    else 0

private theorem empty_card {C : (X → Hukm) → Prop} {D : Known X Hukm}
    (h : ¬ Nonempty (Models C D)) : Nat.card (Models C D) = 0 := by
  letI : IsEmpty (Models C D) := ⟨fun H => h ⟨H⟩⟩
  exact Nat.card_of_isEmpty

/-- Full exact recurrence, including pruned branches and fully covered leaves.
This certifies the mathematical counter, not execution time or a live source. -/
theorem searchCount_exact [Finite X] (C : (X → Hukm) → Prop)
    (ok : Known X Hukm → Bool)
    (ok_exact : ∀ D, ok D = true ↔ Nonempty (Models C D))
    (remaining : List X) (D : Known X Hukm) (cover : Covers remaining D) :
    searchCount ok remaining D = Nat.card (Models C D) := by
  induction remaining generalizing D with
  | nil =>
    by_cases h : ok D = true
    · rw [searchCount, if_pos h]
      obtain ⟨H⟩ := (ok_exact D).mp h
      exact (Nat.card_eq_one_iff_exists.mpr ⟨H, fun J =>
        leaf_unique C D cover J H⟩).symm
    · rw [searchCount, if_neg h]
      exact (empty_card (fun ne => h ((ok_exact D).mpr ne))).symm
  | cons x xs ih =>
    by_cases h : ok D = true
    · rw [searchCount, if_pos h, branch_card C D x]
      apply Finset.sum_congr rfl
      intro k _
      exact ih ((x,k) :: D) (covers_step cover k)
    · rw [searchCount, if_neg h]
      exact (empty_card (fun ne => h ((ok_exact D).mpr ne))).symm

/-- The finite pair check is executable with a supplied decidable relation. -/
def compatibleB (r : X → X → Prop) [DecidableRel r] (D : Known X Hukm) : Bool :=
  D.all fun p => D.all fun q => if r p.1 q.1 then decide (p.2 ≤ q.2) else true

theorem compatibleB_iff (r : X → X → Prop) [DecidableRel r]
    (D : Known X Hukm) : compatibleB r D = true ↔ Compatible r D := by
  constructor
  · intro h p hp q hq hr
    have h' := (List.all_eq_true.mp ((List.all_eq_true.mp h) p hp)) q hq
    simp only [if_pos hr, decide_eq_true_eq] at h'
    exact h'
  · intro h
    apply List.all_eq_true.mpr
    intro p hp
    apply List.all_eq_true.mpr
    intro q hq
    by_cases hr : r p.1 q.1
    · simp only [if_pos hr, decide_eq_true_eq]
      exact h p hp q hq hr
    · simp only [if_neg hr]

theorem order_ok (r : X → X → Prop) [DecidableRel r]
    (refl : ∀ x, r x x) (trans : ∀ x y z, r x y → r y z → r x z)
    (D : Known X Hukm) :
    compatibleB r D = true ↔ Nonempty (Models (MonotoneFor r) D) := by
  rw [compatibleB_iff, ← extension_iff r refl trans D]
  constructor
  · rintro ⟨H,hm,ha⟩; exact ⟨⟨H,hm,ha⟩⟩
  · rintro ⟨H⟩; exact ⟨H.val,H.property.1,H.property.2⟩

def dualOK (r : X → X → Prop) [DecidableRel r] (tau : X → X)
    (D : Known X Hukm) : Bool := compatibleB r (saturated tau D)

theorem dual_ok (r : X → X → Prop) [DecidableRel r]
    (refl : ∀ x, r x x) (trans : ∀ x y z, r x y → r y z → r x z)
    (tau : X → X) (inv : ∀ x, tau (tau x) = x)
    (anti : ∀ x y, r x y → r (tau y) (tau x)) (D : Known X Hukm) :
    dualOK r tau D = true ↔
      Nonempty (Models (fun H => MonotoneFor r H ∧ Equivariant tau H) D) := by
  rw [dualOK, compatibleB_iff, ← dual_extension_iff r refl trans tau inv anti D]
  constructor
  · rintro ⟨H,hm,he,ha⟩; exact ⟨⟨H,⟨hm,he⟩,ha⟩⟩
  · rintro ⟨H⟩; exact ⟨H.val,H.property.1.1,H.property.1.2,H.property.2⟩

theorem order_count_exact [Finite X] (r : X → X → Prop) [DecidableRel r]
    (refl : ∀ x, r x x) (trans : ∀ x y z, r x y → r y z → r x z)
    (remaining : List X) (D : Known X Hukm) (cover : Covers remaining D) :
    searchCount (compatibleB r) remaining D = Nat.card (Models (MonotoneFor r) D) :=
  searchCount_exact _ _ (order_ok r refl trans) remaining D cover

theorem dual_count_exact [Finite X] (r : X → X → Prop) [DecidableRel r]
    (refl : ∀ x, r x x) (trans : ∀ x y z, r x y → r y z → r x z)
    (tau : X → X) (inv : ∀ x, tau (tau x) = x)
    (anti : ∀ x y, r x y → r (tau y) (tau x))
    (remaining : List X) (D : Known X Hukm) (cover : Covers remaining D) :
    searchCount (dualOK r tau) remaining D =
      Nat.card (Models (fun H => MonotoneFor r H ∧ Equivariant tau H) D) :=
  searchCount_exact _ _ (dual_ok r refl trans tau inv anti) remaining D cover

#print axioms branch_card
#print axioms searchCount_exact
#print axioms order_count_exact
#print axioms dual_count_exact
end UsulMathlib.IDAConstrainedCount
