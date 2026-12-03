import Usul.Cat.FactorCount

namespace UsulTest.FactorCount
open Usul Usul.Cat Usul.Cat.FactorCount Usul.Qiyas

private def oneIndex {X : Type} (x : X) (h : ∀ y : X, y = x) :
    Bijection X (Fin 1) where
  forward _ := 0
  backward _ := x
  left_inv y := (h y).symm
  right_inv i := by apply Fin.ext; have := i.isLt; omega

private def zeroIndex {X : Type} (h : X → False) : Bijection X (Fin 0) :=
  ⟨fun x => False.elim (h x), Fin.elim0,
    fun x => False.elim (h x), fun i => Fin.elim0 i⟩

private def feature (b : Bool) : Nat := if b then 1 else 0
private def duplicate : Known Bool Hukm := [(false, .wajib), (false, .wajib)]
private def single : Known Bool Hukm := [(false, .wajib)]

private theorem duplicate_consistent : FactorsOn feature duplicate := by
  intro p hp q hq _
  simp [duplicate] at hp hq
  rw [hp, hq]

private theorem single_consistent : FactorsOn feature single := by
  intro p hp q hq _
  simp [single] at hp hq
  rw [hp, hq]

private def freeDuplicate : Unattested feature duplicate :=
  ⟨reach feature true, by simp [Attested, duplicate, reach, feature]⟩
private def freeSingle : Unattested feature single :=
  ⟨reach feature true, by simp [Attested, single, reach, feature]⟩

private theorem duplicate_only_free (u : Unattested feature duplicate) : u = freeDuplicate := by
  obtain ⟨x, hx⟩ := u.val.property
  cases x with
  | false => exact False.elim (u.property ⟨(false, .wajib), by simp [duplicate], hx⟩)
  | true =>
    apply Subtype.ext
    apply Subtype.ext
    exact hx.symm

private theorem single_only_free (u : Unattested feature single) : u = freeSingle := by
  obtain ⟨x, hx⟩ := u.val.property
  cases x with
  | false => exact False.elim (u.property ⟨(false, .wajib), by simp [single], hx⟩)
  | true =>
    apply Subtype.ext
    apply Subtype.ext
    exact hx.symm

-- Duplicate attestations do not multiply the count; infinitely many Nat
-- feature values are unreachable. Both inventories have one free class.
noncomputable example : Bijection (Extensions feature duplicate) (Fin 5) :=
  hukmExtensionCount feature duplicate duplicate_consistent (oneIndex freeDuplicate duplicate_only_free)
noncomputable example : Bijection (Extensions feature single) (Fin 5) :=
  hukmExtensionCount feature single single_consistent (oneIndex freeSingle single_only_free)

private def constantFeature (_ : Bool) : Unit := ()
private def conflict : Known Bool Hukm := [(false, .haram), (true, .wajib)]
private theorem conflict_inconsistent : ¬ FactorsOn constantFeature conflict := by
  intro h
  have he := h (false, .haram) (by simp [conflict]) (true, .wajib)
    (by simp [conflict]) rfl
  cases he

example : Bijection (Extensions constantFeature conflict) (Fin 0) :=
  inconsistentCount constantFeature conflict conflict_inconsistent

private def emptyFeature (x : Fin 0) : Nat := Fin.elim0 x
private def emptyKnown : Known (Fin 0) Hukm := []
private theorem empty_consistent : FactorsOn emptyFeature emptyKnown := by
  intro p; exact Fin.elim0 p.1
private def emptyIndex : Bijection (Unattested emptyFeature emptyKnown) (Fin 0) :=
  zeroIndex fun u => by obtain ⟨x, _⟩ := u.val.property; exact Fin.elim0 x

noncomputable example : Bijection (Extensions emptyFeature emptyKnown) (Fin 1) :=
  hukmExtensionCount emptyFeature emptyKnown empty_consistent emptyIndex

private def unitFeature (_ : Unit) : Nat := 0
private def unitKnown : Known Unit Unit := []
private def unitFree : Unattested unitFeature unitKnown :=
  ⟨reach unitFeature (), by simp [Attested, unitKnown]⟩
private theorem unit_only_free (u : Unattested unitFeature unitKnown) : u = unitFree := by
  obtain ⟨x, hx⟩ := u.val.property
  apply Subtype.ext
  apply Subtype.ext
  exact hx.symm
private theorem unit_consistent : FactorsOn unitFeature unitKnown := by
  intro p hp; simp [unitKnown] at hp

-- A singleton carrier has one interpretation even without attestation.
noncomputable example : Bijection (Extensions unitFeature unitKnown) (Fin 1) :=
  extensionCount unitFeature unitKnown unit_consistent
    (oneIndex unitFree unit_only_free) (oneIndex () (fun x => by cases x; rfl))

private def sameCaseConflict : Known Bool Hukm := [(false, .haram), (false, .wajib)]
private theorem same_case_inconsistent : ¬ FactorsOn feature sameCaseConflict := by
  intro h
  have he := h (false, .haram) (by simp [sameCaseConflict]) (false, .wajib)
    (by simp [sameCaseConflict]) rfl
  cases he

example : Bijection (Extensions feature sameCaseConflict) (Fin 0) :=
  inconsistentCount feature sameCaseConflict same_case_inconsistent

private def fullyKnown : Known Unit Hukm := [((), .mandub)]
private theorem fully_consistent : FactorsOn unitFeature fullyKnown := by
  intro p hp q hq _
  simp [fullyKnown] at hp hq
  rw [hp, hq]
private def fullyIndex : Bijection (Unattested unitFeature fullyKnown) (Fin 0) :=
  zeroIndex fun u => by
    obtain ⟨x, hx⟩ := u.val.property
    cases x
    exact u.property ⟨((), .mandub), by simp [fullyKnown], hx⟩

noncomputable example : Bijection (Extensions unitFeature fullyKnown) (Fin 1) :=
  hukmExtensionCount unitFeature fullyKnown fully_consistent fullyIndex

-- Boundary arithmetic: no free coordinates gives one function even if
-- the answer type is empty; a nonempty free domain into Fin 0 gives none.
example : Bijection (Fin 0 → Fin 0) (Fin 1) := finFunctions 0 0
example : Bijection (Fin 2 → Fin 0) (Fin 0) := finFunctions 2 0
example : Bijection (Fin 3 → Fin 5) (Fin 125) := finFunctions 3 5

#print axioms reachableBijection
#print axioms freeBijection
#print axioms extensionBijection
#print axioms inconsistentCount
#print axioms finFunctions
#print axioms extensionCount
#print axioms hukmIndex
#print axioms hukmExtensionCount

end UsulTest.FactorCount
