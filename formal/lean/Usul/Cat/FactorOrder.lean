import Usul.IDA
import Usul.Qiyas

/-! IDA-01: order-constrained interpretations on a supplied preorder.
The preorder and any order-reversing involution are hypotheses, not
assertions about actual acts. The constructive choice of an extension is
mathematical compatibility, never admission of a ruling. -/
namespace Usul.Cat.FactorOrder

open Usul.Qiyas Usul.IDA

variable {X : Type}

def MonotoneFor (r : X → X → Prop) (H : X → Hukm) : Prop :=
  ∀ x y, r x y → H x ≤ H y

def Compatible (r : X → X → Prop) (known : Known X Hukm) : Prop :=
  ∀ p ∈ known, ∀ q ∈ known, r p.1 q.1 → p.2 ≤ q.2

/-- Least lower envelope, using only qualitative lattice joins. -/
def lower (r : X → X → Prop) [DecidableRel r] (known : Known X Hukm)
    (x : X) : Hukm :=
  match known with
  | [] => .haram
  | p :: rest => if r p.1 x then join p.2 (lower r rest x) else lower r rest x

theorem lower_le_iff (r : X → X → Prop) [DecidableRel r]
    (known : Known X Hukm) (x : X) (k : Hukm) :
    lower r known x ≤ k ↔ ∀ p ∈ known, r p.1 x → p.2 ≤ k := by
  induction known with
  | nil => simp [lower, Hukm.haram_le]
  | cons p rest ih =>
    by_cases h : r p.1 x
    · rw [lower, if_pos h, join_le_iff, ih]
      constructor
      · rintro ⟨hp, ht⟩ q hq hr
        rcases List.mem_cons.mp hq with he | hm
        · subst q; exact hp
        · exact ht q hm hr
      · intro all
        exact ⟨all p (List.mem_cons_self ..) h,
          fun q hq hr => all q (List.mem_cons_of_mem p hq) hr⟩
    · rw [lower, if_neg h, ih]
      constructor
      · intro all q hq hr
        rcases List.mem_cons.mp hq with he | hm
        · subst q; exact False.elim (h hr)
        · exact all q hm hr
      · intro all q hq hr
        exact all q (List.mem_cons_of_mem p hq) hr

theorem label_le_lower (r : X → X → Prop) [DecidableRel r]
    (known : Known X Hukm) {p : X × Hukm} (hp : p ∈ known)
    {x : X} (hr : r p.1 x) : p.2 ≤ lower r known x :=
  (lower_le_iff r known x _).mp (Hukm.le_refl _) p hp hr

theorem lower_monotone (r : X → X → Prop) [DecidableRel r]
    (trans : ∀ x y z, r x y → r y z → r x z)
    (known : Known X Hukm) : MonotoneFor r (lower r known) := by
  intro x y hxy
  apply (lower_le_iff r known x _).mpr
  intro p hp hpx
  exact label_le_lower r known hp (trans _ _ _ hpx hxy)

theorem lower_agrees (r : X → X → Prop) [DecidableRel r]
    (refl : ∀ x, r x x) (known : Known X Hukm)
    (hc : Compatible r known) : Agrees (lower r known) known := by
  intro p hp
  apply Hukm.le_antisymm
  · apply (lower_le_iff r known p.1 p.2).mpr
    intro q hq hqp
    exact hc q hq p hp hqp
  · exact label_le_lower r known hp (refl p.1)

theorem lower_le_extension (r : X → X → Prop) [DecidableRel r]
    (known : Known X Hukm) {H : X → Hukm}
    (hm : MonotoneFor r H) (ha : Agrees H known) (x : X) :
    lower r known x ≤ H x := by
  apply (lower_le_iff r known x _).mpr
  intro p hp hpx
  rw [← ha p hp]
  exact hm _ _ hpx

theorem compatible_of_extension {r : X → X → Prop} {known : Known X Hukm}
    {H : X → Hukm} (hm : MonotoneFor r H) (ha : Agrees H known) :
    Compatible r known := by
  intro p hp q hq hpq
  rw [← ha p hp, ← ha q hq]
  exact hm _ _ hpq

/-- Necessary and sufficient finite-label compatibility, even on an
infinite preorder. No default ruling is inferred from the bottom envelope. -/
theorem extension_iff (r : X → X → Prop)
    (refl : ∀ x, r x x)
    (trans : ∀ x y z, r x y → r y z → r x z)
    (known : Known X Hukm) :
    (∃ H, MonotoneFor r H ∧ Agrees H known) ↔ Compatible r known := by
  classical
  constructor
  · rintro ⟨H, hm, ha⟩
    exact compatible_of_extension hm ha
  · intro hc
    exact ⟨lower r known, lower_monotone r trans known, lower_agrees r refl known hc⟩

/-- Exact attainable answers at a specified point; both directions use
the same finite-label consistency theorem. -/
theorem attainable_iff (r : X → X → Prop)
    (refl : ∀ x, r x x)
    (trans : ∀ x y z, r x y → r y z → r x z)
    (known : Known X Hukm) (x : X) (k : Hukm) :
    (∃ H, MonotoneFor r H ∧ Agrees H known ∧ H x = k) ↔
      Compatible r known ∧
      (∀ p ∈ known, r p.1 x → p.2 ≤ k) ∧
      (∀ p ∈ known, r x p.1 → k ≤ p.2) := by
  constructor
  · rintro ⟨H, hm, ha, hx⟩
    refine ⟨compatible_of_extension hm ha, ?_, ?_⟩
    · intro p hp h
      rw [← ha p hp, ← hx]
      exact hm _ _ h
    · intro p hp h
      rw [← ha p hp, ← hx]
      exact hm _ _ h
  · rintro ⟨hc, hlo, hhi⟩
    have added : Compatible r ((x, k) :: known) := by
      intro p hp q hq h
      rcases List.mem_cons.mp hp with he | hp
      · subst p
        rcases List.mem_cons.mp hq with he | hq
        · subst q; exact Hukm.le_refl k
        · exact hhi q hq h
      · rcases List.mem_cons.mp hq with he | hq
        · subst q; exact hlo p hp h
        · exact hc p hp q hq h
    obtain ⟨H, hm, ha⟩ := (extension_iff r refl trans _).mpr added
    exact ⟨H, hm, fun p hp => ha p (List.mem_cons_of_mem _ hp),
      ha (x, k) (List.mem_cons_self ..)⟩

/-- Dual closure of the supplied labels. -/
def saturated (tau : X → X) (known : Known X Hukm) : Known X Hukm :=
  known ++ known.map (fun p => (tau p.1, Hukm.σ p.2))

def Equivariant (tau : X → X) (H : X → Hukm) : Prop :=
  ∀ x, H (tau x) = Hukm.σ (H x)

/-- Qualitative median of a, b and the fixed ruling mubah.
This is a mathematical selection, not a ruling default. -/
def balance (a b : Hukm) : Hukm :=
  join (meet a b) (meet (join a b) .mubah)

theorem balance_same (a : Hukm) : balance a a = a := by cases a <;> decide

theorem balance_dual (a b : Hukm) :
    balance (Hukm.σ b) (Hukm.σ a) = Hukm.σ (balance a b) := by
  cases a <;> cases b <;> decide

private theorem join_mono {a b c d : Hukm} (h : a ≤ c) (k : b ≤ d) :
    join a b ≤ join c d :=
  (join_le_iff _ _ _).mpr ⟨Hukm.le_trans h (left_le_join _ _),
    Hukm.le_trans k (right_le_join _ _)⟩

private theorem meet_mono {a b c d : Hukm} (h : a ≤ c) (k : b ≤ d) :
    meet a b ≤ meet c d :=
  (le_meet_iff _ _ _).mpr ⟨Hukm.le_trans (meet_le_left _ _) h,
    Hukm.le_trans (meet_le_right _ _) k⟩

theorem balance_mono {a b c d : Hukm} (h : a ≤ c) (k : b ≤ d) :
    balance a b ≤ balance c d :=
  join_mono (meet_mono h k) (meet_mono (join_mono h k) (Hukm.le_refl _))

def symmetrize (tau : X → X) (H : X → Hukm) (x : X) : Hukm :=
  balance (H x) (Hukm.σ (H (tau x)))

theorem symmetrize_equivariant (tau : X → X)
    (inv : ∀ x, tau (tau x) = x) (H : X → Hukm) :
    Equivariant tau (symmetrize tau H) := by
  intro x
  unfold symmetrize
  rw [inv x]
  have h := balance_dual (H x) (Hukm.σ (H (tau x)))
  rw [Hukm.σ_σ] at h
  exact h

theorem symmetrize_monotone (r : X → X → Prop) (tau : X → X)
    (anti : ∀ x y, r x y → r (tau y) (tau x))
    {H : X → Hukm} (hm : MonotoneFor r H) :
    MonotoneFor r (symmetrize tau H) := by
  intro x y h
  exact balance_mono (hm x y h) (Hukm.σ_antitone (hm _ _ (anti x y h)))

theorem symmetrize_agrees (tau : X → X) (known : Known X Hukm)
    {H : X → Hukm} (ha : Agrees H (saturated tau known)) :
    Agrees (symmetrize tau H) known := by
  intro p hp
  have h₁ : H p.1 = p.2 := ha p (List.mem_append.mpr (Or.inl hp))
  have h₂ : H (tau p.1) = Hukm.σ p.2 :=
    ha (tau p.1, Hukm.σ p.2)
      (List.mem_append.mpr (Or.inr (List.mem_map.mpr ⟨p, hp, rfl⟩)))
  unfold symmetrize
  rw [h₁, h₂, Hukm.σ_σ, balance_same]

theorem equivariant_agrees_saturated (tau : X → X) (known : Known X Hukm)
    {H : X → Hukm} (he : Equivariant tau H) (ha : Agrees H known) :
    Agrees H (saturated tau known) := by
  intro q hq
  rcases List.mem_append.mp hq with hq | hq
  · exact ha q hq
  · obtain ⟨p, hp, eq⟩ := List.mem_map.mp hq
    subst q
    exact (he p.1).trans (congrArg Hukm.σ (ha p hp))

/-- Joint order/duality extension criterion. Saturation is essential:
ordinary order compatibility alone need not imply equivariant existence. -/
theorem dual_extension_iff (r : X → X → Prop)
    (refl : ∀ x, r x x)
    (trans : ∀ x y z, r x y → r y z → r x z)
    (tau : X → X) (inv : ∀ x, tau (tau x) = x)
    (anti : ∀ x y, r x y → r (tau y) (tau x))
    (known : Known X Hukm) :
    (∃ H, MonotoneFor r H ∧ Equivariant tau H ∧ Agrees H known) ↔
      Compatible r (saturated tau known) := by
  constructor
  · rintro ⟨H, hm, he, ha⟩
    exact compatible_of_extension hm (equivariant_agrees_saturated tau known he ha)
  · intro hc
    obtain ⟨H, hm, ha⟩ := (extension_iff r refl trans _).mpr hc
    exact ⟨symmetrize tau H, symmetrize_monotone r tau anti hm,
      symmetrize_equivariant tau inv H, symmetrize_agrees tau known ha⟩

/-- Exact attainable values in the joint constrained space, checked by
saturating the augmented evidence. -/
theorem dual_attainable_iff (r : X → X → Prop)
    (refl : ∀ x, r x x)
    (trans : ∀ x y z, r x y → r y z → r x z)
    (tau : X → X) (inv : ∀ x, tau (tau x) = x)
    (anti : ∀ x y, r x y → r (tau y) (tau x))
    (known : Known X Hukm) (x : X) (k : Hukm) :
    (∃ H, MonotoneFor r H ∧ Equivariant tau H ∧ Agrees H known ∧ H x = k) ↔
      Compatible r (saturated tau ((x, k) :: known)) := by
  constructor
  · rintro ⟨H, hm, he, ha, hx⟩
    apply (dual_extension_iff r refl trans tau inv anti _).mp
    refine ⟨H, hm, he, ?_⟩
    intro p hp
    rcases List.mem_cons.mp hp with eq | hp
    · subst p; exact hx
    · exact ha p hp
  · intro hc
    obtain ⟨H, hm, he, ha⟩ := (dual_extension_iff r refl trans tau inv anti _).mpr hc
    exact ⟨H, hm, he, fun p hp => ha p (List.mem_cons_of_mem _ hp),
      ha (x, k) (List.mem_cons_self ..)⟩

#print axioms extension_iff
#print axioms attainable_iff
#print axioms dual_extension_iff
#print axioms dual_attainable_iff
end Usul.Cat.FactorOrder
