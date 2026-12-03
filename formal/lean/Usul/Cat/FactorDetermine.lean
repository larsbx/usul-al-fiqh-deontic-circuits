import Usul.Cat.FactorOrder

/-! Determining sets are relative to a stipulated preorder and target
interpretation. Extremal witnesses are not source or authority evidence. -/
namespace Usul.Cat.FactorDetermine

open Usul.Qiyas Usul.Cat.FactorOrder
variable {X : Type}

def Determines (r : X → X → Prop) (D : Known X Hukm) (H : X → Hukm) : Prop :=
  ∀ J : X → Hukm, MonotoneFor r J → Agrees J D → J = H

def Witnesses (r : X → X → Prop) (D : Known X Hukm) (H : X → Hukm) : Prop :=
  ∀ x, (H x = .haram ∨ ∃ p ∈ D, r p.1 x ∧ p.2 = H x) ∧
       (H x = .wajib ∨ ∃ p ∈ D, r x p.1 ∧ p.2 = H x)

/-- Neighbor functions are only order witnesses, not normative operations. -/
def prev : Hukm → Hukm
  | .haram => .haram | .makruh => .haram | .mubah => .makruh
  | .mandub => .mubah | .wajib => .mandub

def next : Hukm → Hukm
  | .haram => .makruh | .makruh => .mubah | .mubah => .mandub
  | .mandub => .wajib | .wajib => .wajib

theorem prev_le (h : Hukm) : prev h ≤ h := by cases h <;> decide
theorem le_next (h : Hukm) : h ≤ next h := by cases h <;> decide
theorem prev_ne {h : Hukm} (hn : h ≠ .haram) : prev h ≠ h := by
  cases h <;> simp_all [prev]
theorem next_ne {h : Hukm} (hn : h ≠ .wajib) : next h ≠ h := by
  cases h <;> simp_all [next]

theorem le_prev {a b : Hukm} (h : a ≤ b) (ne : a ≠ b) : a ≤ prev b := by
  cases a <;> cases b <;> revert h ne <;> decide

theorem next_le {a b : Hukm} (h : a ≤ b) (ne : a ≠ b) : next a ≤ b := by
  cases a <;> cases b <;> revert h ne <;> decide

/-- Exact witness characterization, even for a non-antisymmetric or infinite
preorder, with finite supplied labels. -/
theorem determines_iff_witnesses (r : X → X → Prop)
    (refl : ∀ x, r x x) (trans : ∀ x y z, r x y → r y z → r x z)
    (D : Known X Hukm) (H : X → Hukm)
    (hm : MonotoneFor r H) (ha : Agrees H D) :
    Determines r D H ↔ Witnesses r D H := by
  classical
  have hc := compatible_of_extension hm ha
  constructor
  · intro hd x
    constructor
    · by_cases hb : H x = .haram
      · exact Or.inl hb
      · apply Or.inr
        by_cases hw : ∃ p ∈ D, r p.1 x ∧ p.2 = H x
        · exact hw
        · have hlo : ∀ p ∈ D, r p.1 x → p.2 ≤ prev (H x) := by
            intro p hp hr
            have h : p.2 ≤ H x := by rw [← ha p hp]; exact hm _ _ hr
            exact le_prev h (fun eq => hw ⟨p,hp,hr,eq⟩)
          have hhi : ∀ p ∈ D, r x p.1 → prev (H x) ≤ p.2 := by
            intro p hp hr
            rw [← ha p hp]
            exact Hukm.le_trans (prev_le _) (hm _ _ hr)
          obtain ⟨J,hj,hja,hx⟩ :=
            (attainable_iff r refl trans D x (prev (H x))).mpr ⟨hc,hlo,hhi⟩
          have eq := hd J hj hja
          rw [eq] at hx
          exact False.elim (prev_ne hb hx.symm)
    · by_cases ht : H x = .wajib
      · exact Or.inl ht
      · apply Or.inr
        by_cases hw : ∃ p ∈ D, r x p.1 ∧ p.2 = H x
        · exact hw
        · have hlo : ∀ p ∈ D, r p.1 x → p.2 ≤ next (H x) := by
            intro p hp hr
            rw [← ha p hp]
            exact Hukm.le_trans (hm _ _ hr) (le_next _)
          have hhi : ∀ p ∈ D, r x p.1 → next (H x) ≤ p.2 := by
            intro p hp hr
            have h : H x ≤ p.2 := by rw [← ha p hp]; exact hm _ _ hr
            exact next_le h (fun eq => hw ⟨p,hp,hr,eq.symm⟩)
          obtain ⟨J,hj,hja,hx⟩ :=
            (attainable_iff r refl trans D x (next (H x))).mpr ⟨hc,hlo,hhi⟩
          have eq := hd J hj hja
          rw [eq] at hx
          exact False.elim (next_ne ht hx.symm)
  · intro hw J hj hja
    funext x
    obtain ⟨lo,hi⟩ := hw x
    apply Hukm.le_antisymm
    · rcases hi with ht | ⟨p,hp,hr,eq⟩
      · rw [ht]; exact Hukm.le_wajib _
      · rw [← eq, ← hja p hp]; exact hj _ _ hr
    · rcases lo with hb | ⟨p,hp,hr,eq⟩
      · rw [hb]; exact Hukm.haram_le _
      · rw [← eq, ← hja p hp]; exact hj _ _ hr

/-- Points indistinguishable by the supplied preorder must share a ruling. -/
theorem equivalent_agree {r : X → X → Prop} {H : X → Hukm}
    (hm : MonotoneFor r H) {x y : X} (hxy : r x y) (hyx : r y x) :
    H x = H y := Hukm.le_antisymm (hm _ _ hxy) (hm _ _ hyx)

def LowerCritical (r : X → X → Prop) (H : X → Hukm) (x : X) : Prop :=
  H x ≠ .haram ∧ ∀ y, r y x → H y = H x → y = x

def UpperCritical (r : X → X → Prop) (H : X → Hukm) (x : X) : Prop :=
  H x ≠ .wajib ∧ ∀ y, r x y → H y = H x → y = x

def Critical (r : X → X → Prop) (H : X → Hukm) (x : X) : Prop :=
  LowerCritical r H x ∨ UpperCritical r H x

/-- Every critical point must be attested by every determining set. -/
theorem critical_required {r : X → X → Prop} {D : Known X Hukm} {H : X → Hukm}
    (ha : Agrees H D) (hw : Witnesses r D H) {x : X}
    (hc : Critical r H x) : (x,H x) ∈ D := by
  obtain ⟨lo,hi⟩ := hw x
  rcases hc with ⟨hne,hmin⟩ | ⟨hne,hmax⟩
  · rcases lo with hb | ⟨p,hp,hr,eq⟩
    · exact False.elim (hne hb)
    · have hx := hmin p.1 hr ((ha p hp).trans eq)
      have ep : p = (x,H x) := Prod.ext hx eq
      exact ep ▸ hp
  · rcases hi with ht | ⟨p,hp,hr,eq⟩
    · exact False.elim (hne ht)
    · have hx := hmax p.1 hr ((ha p hp).trans eq)
      have ep : p = (x,H x) := Prod.ext hx eq
      exact ep ▸ hp

/-- Explicit extremal coverage condition. It holds for finite posets
by descent/ascent inside each level; that finiteness argument is separate. -/
def ExtremalCoverage (r : X → X → Prop) (H : X → Hukm) : Prop :=
  ∀ x, (H x ≠ .haram → ∃ y, LowerCritical r H y ∧ r y x ∧ H y = H x) ∧
       (H x ≠ .wajib → ∃ y, UpperCritical r H y ∧ r x y ∧ H y = H x)

theorem critical_suffices {r : X → X → Prop} {D : Known X Hukm} {H : X → Hukm}
    (cover : ExtremalCoverage r H)
    (attest : ∀ x, Critical r H x → (x,H x) ∈ D) :
    Witnesses r D H := by
  classical
  intro x
  obtain ⟨lo,hi⟩ := cover x
  constructor
  · by_cases hb : H x = .haram
    · exact Or.inl hb
    · obtain ⟨y,hy,hr,eq⟩ := lo hb
      exact Or.inr ⟨(y,H y),attest y (Or.inl hy),hr,eq⟩
  · by_cases ht : H x = .wajib
    · exact Or.inl ht
    · obtain ⟨y,hy,hr,eq⟩ := hi ht
      exact Or.inr ⟨(y,H y),attest y (Or.inr hy),hr,eq⟩

theorem determines_iff_critical (r : X → X → Prop)
    (refl : ∀ x, r x x) (trans : ∀ x y z, r x y → r y z → r x z)
    (D : Known X Hukm) (H : X → Hukm)
    (hm : MonotoneFor r H) (ha : Agrees H D) (cover : ExtremalCoverage r H) :
    Determines r D H ↔ ∀ x, Critical r H x → (x,H x) ∈ D := by
  rw [determines_iff_witnesses r refl trans D H hm ha]
  exact ⟨fun hw _ hx => critical_required ha hw hx, critical_suffices cover⟩

/-- Dual-constrained uniqueness reduces to refusal of every alternative label. -/
theorem dual_determines_iff (r : X → X → Prop)
    (refl : ∀ x, r x x) (trans : ∀ x y z, r x y → r y z → r x z)
    (tau : X → X) (inv : ∀ x, tau (tau x) = x)
    (anti : ∀ x y, r x y → r (tau y) (tau x))
    (D : Known X Hukm) (H : X → Hukm) :
    (∀ J, MonotoneFor r J → Equivariant tau J → Agrees J D → J = H) ↔
    (∀ x k, k ≠ H x → ¬ Compatible r (saturated tau ((x,k) :: D))) := by
  constructor
  · intro hd x k ne hc
    obtain ⟨J,hm,he,ha,hx⟩ :=
      (dual_attainable_iff r refl trans tau inv anti D x k).mpr hc
    rw [hd J hm he ha] at hx
    exact ne hx.symm
  · intro hn J hm he ha
    funext x
    by_cases eq : J x = H x
    · exact eq
    · exact False.elim (hn x (J x) eq
        ((dual_attainable_iff r refl trans tau inv anti D x (J x)).mp
          ⟨J,hm,he,ha,rfl⟩))

#print axioms determines_iff_witnesses
#print axioms determines_iff_critical
#print axioms dual_determines_iff
end Usul.Cat.FactorDetermine
