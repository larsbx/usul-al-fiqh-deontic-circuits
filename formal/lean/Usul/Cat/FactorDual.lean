import Usul.Cat.FactorCount

/-! Conditional interpretation under a supplied orbit presentation.
No assertion that actual acts have this involution or that a ruling is admitted. -/
namespace Usul.Cat.FactorDual
open Usul.Schema Usul.Qiyas
open FactorCount
variable {P S : Type}

abbrev Point (P S : Type) := Sum (P × Bool) S

def flip : Point P S → Point P S
  | .inl (p, b) => .inl (p, !b)
  | .inr s => .inr s

theorem flip_flip (x : Point P S) : flip (flip x) = x := by
  cases x with
  | inl p => obtain ⟨p, b⟩ := p; cases b <;> rfl
  | inr s => rfl

def normalizeLabel (b : Bool) (h : Hukm) : Hukm :=
  if b then Hukm.σ h else h

theorem normalizeLabel_involutive (b : Bool) (h : Hukm) :
    normalizeLabel b (normalizeLabel b h) = h := by
  cases b <;> simp [normalizeLabel]

theorem normalizeLabel_eq_iff (b : Bool) (h k : Hukm) :
    normalizeLabel b h = k ↔ h = normalizeLabel b k := by
  constructor
  · intro he
    rw [← he, normalizeLabel_involutive]
  · intro he
    rw [he, normalizeLabel_involutive]

def normalized (known : Known (P × Bool) Hukm) : Known P Hukm :=
  known.map fun p => (p.1.1, normalizeLabel p.1.2 p.2)

def FixedOK (known : Known S Hukm) : Prop :=
  ∀ p ∈ known, p.2 = Hukm.mubah

def Equivariant (H : Point P S → Hukm) : Prop :=
  ∀ x, H (flip x) = Hukm.σ (H x)

def DualExtensions (paired : Known (P × Bool) Hukm) (fixed : Known S Hukm) :=
  {H : Point P S → Hukm // Equivariant H ∧
    (∀ p ∈ paired, H (.inl p.1) = p.2) ∧
    (∀ p ∈ fixed, H (.inr p.1) = p.2)}

def canonical (g : P → Hukm) : Point P S → Hukm
  | .inl (p, b) => normalizeLabel b (g p)
  | .inr _ => Hukm.mubah

theorem canonical_equivariant (g : P → Hukm) :
    Equivariant (S := S) (canonical g) := by
  intro x
  cases x with
  | inl p => obtain ⟨p, b⟩ := p; cases b <;> simp [flip, canonical, normalizeLabel]
  | inr s => rfl

theorem fixed_mubah {H : Point P S → Hukm} (h : Equivariant H) (s : S) :
    H (.inr s) = .mubah := by
  have e : H (.inr s) = Hukm.σ (H (.inr s)) := h (.inr s)
  exact (Hukm.σ_fixed_iff _).mp e.symm

theorem reconstruction {H : Point P S → Hukm} (h : Equivariant H) :
    canonical (fun p => H (.inl (p, false))) = H := by
  funext x
  cases x with
  | inl p =>
    obtain ⟨p, b⟩ := p
    cases b with
    | false => rfl
    | true => exact (h (.inl (p, false))).symm
  | inr s => exact (fixed_mubah h s).symm

theorem normalized_agreement (g : P → Hukm)
    (paired : Known (P × Bool) Hukm) :
    (∀ p ∈ paired, canonical (S := S) g (.inl p.1) = p.2) ↔
      Agrees g (normalized paired) := by
  constructor
  · intro h q hq
    obtain ⟨p, hp, he⟩ := List.mem_map.mp hq
    subst q
    exact (normalizeLabel_eq_iff p.1.2 (g p.1.1) p.2).mp (h p hp)
  · intro h p hp
    have hm : (p.1.1, normalizeLabel p.1.2 p.2) ∈ normalized paired :=
      List.mem_map.mpr ⟨p, hp, rfl⟩
    exact (normalizeLabel_eq_iff p.1.2 (g p.1.1) p.2).mpr (h _ hm)

theorem fixed_required {paired : Known (P × Bool) Hukm}
    {fixed : Known S Hukm} (H : DualExtensions paired fixed) : FixedOK fixed := by
  intro p hp
  exact (H.property.2.2 p hp).symm.trans (fixed_mubah H.property.1 p.1)

/-- Reduce to the core extension problem on orbit representatives. -/
def dualBijection (paired : Known (P × Bool) Hukm) (fixed : Known S Hukm)
    (hf : FixedOK fixed) :
    Bijection (DualExtensions paired fixed) (Extensions id (normalized paired)) where
  forward H := ⟨fun p => H.val (.inl (p, false)), by
    constructor
    · intro x y he
      exact congrArg (fun p => H.val (.inl (p, false))) he
    · apply (normalized_agreement (S := S) _ paired).mp
      rw [reconstruction H.property.1]
      exact H.property.2.1⟩
  backward g := ⟨canonical g.val, canonical_equivariant g.val,
    (normalized_agreement (S := S) _ paired).mpr g.property.2,
    fun p hp => (hf p hp).symm⟩
  left_inv H := by
    apply Subtype.ext
    exact reconstruction H.property.1
  right_inv g := by
    apply Subtype.ext
    rfl

theorem consistent_necessary {paired : Known (P × Bool) Hukm}
    {fixed : Known S Hukm} (H : DualExtensions paired fixed) :
    FactorsOn id (normalized paired) := by
  let g := (dualBijection paired fixed (fixed_required H)).forward H
  intro p hp q hq he
  exact (g.property.2 p hp).symm.trans
    ((g.property.1 _ _ he).trans (g.property.2 q hq))

noncomputable def dualCount (paired : Known (P × Bool) Hukm) (fixed : Known S Hukm)
    (hf : FixedOK fixed) (hc : FactorsOn id (normalized paired)) {n : Nat}
    (freeIndex : Bijection (Unattested id (normalized paired)) (Fin n)) :
    Bijection (DualExtensions paired fixed) (Fin (5 ^ n)) :=
  (dualBijection paired fixed hf).trans
    (hukmExtensionCount id (normalized paired) hc freeIndex)

def dualInconsistentCount (paired : Known (P × Bool) Hukm) (fixed : Known S Hukm)
    (hn : ¬ FixedOK fixed ∨ ¬ FactorsOn id (normalized paired)) :
    Bijection (DualExtensions paired fixed) (Fin 0) where
  forward H := False.elim (hn.elim (fun h => h (fixed_required H))
    (fun h => h (consistent_necessary H)))
  backward z := Fin.elim0 z
  left_inv H := False.elim (hn.elim (fun h => h (fixed_required H))
    (fun h => h (consistent_necessary H)))
  right_inv z := Fin.elim0 z

#print axioms reconstruction
#print axioms normalized_agreement
#print axioms dualBijection
#print axioms dualCount
#print axioms dualInconsistentCount
end Usul.Cat.FactorDual
