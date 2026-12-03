import Usul.Cat.Factor
import Usul.Hukm

/-! IDA-01: finite identification, without Mathlib or a default ruling.
A cardinality certificate is a two-sided indexing by `Fin n`. These are
mathematical compatibility results only, not evidence or authority admission. -/
namespace Usul.Cat.FactorCount
open Usul.Schema Usul.Qiyas

variable {α F β : Type}

structure Bijection (X Y : Type) where
  forward : X → Y
  backward : Y → X
  left_inv : ∀ x, backward (forward x) = x
  right_inv : ∀ y, forward (backward y) = y

namespace Bijection

def symm {X Y : Type} (b : Bijection X Y) : Bijection Y X :=
  ⟨b.backward, b.forward, b.right_inv, b.left_inv⟩

def trans {X Y Z : Type} (b : Bijection X Y) (c : Bijection Y Z) : Bijection X Z :=
  ⟨fun x => c.forward (b.forward x), fun z => b.backward (c.backward z),
    fun x => by rw [c.left_inv, b.left_inv],
    fun z => by rw [b.right_inv, c.right_inv]⟩

def arrow {X Y V W : Type} (a : Bijection X Y) (b : Bijection V W) :
    Bijection (X → V) (Y → W) where
  forward f y := b.forward (f (a.backward y))
  backward g x := b.backward (g (a.forward x))
  left_inv f := by funext x; rw [a.left_inv, b.left_inv]
  right_inv g := by funext y; rw [a.right_inv, b.right_inv]

end Bijection

def Reachable (e : α → F) := {f : F // ∃ x, e x = f}

def reach (e : α → F) (x : α) : Reachable e := ⟨e x, ⟨x, rfl⟩⟩

def Attested {e : α → F} (known : Known α β) (r : Reachable e) : Prop :=
  ∃ p ∈ known, e p.1 = r.val

def Unattested (e : α → F) (known : Known α β) :=
  {r : Reachable e // ¬ Attested known r}

def Extensions (e : α → F) (known : Known α β) :=
  {H : α → β // Factors H e ∧ Agrees H known}

def ReachableExtensions (e : α → F) (known : Known α β) :=
  {g : Reachable e → β // ∀ p ∈ known, g (reach e p.1) = p.2}

/-- No off-image values are included in either side. -/
noncomputable def reachableBijection (e : α → F) (known : Known α β) :
    Bijection (Extensions e known) (ReachableExtensions e known) := by
  classical
  let toReach : Extensions e known → ReachableExtensions e known := fun H =>
    ⟨fun r => H.val r.property.choose, fun p hp =>
      (H.property.1 _ p.1 (reach e p.1).property.choose_spec).trans
        (H.property.2 p hp)⟩
  let toCase : ReachableExtensions e known → Extensions e known := fun g =>
    ⟨fun x => g.val (reach e x), ⟨fun x y h =>
      congrArg g.val (Subtype.ext h), g.property⟩⟩
  refine ⟨toReach, toCase, ?_, ?_⟩
  · intro H
    apply Subtype.ext
    funext x
    change H.val (reach e x).property.choose = H.val x
    exact H.property.1 _ _ (reach e x).property.choose_spec
  · intro g
    apply Subtype.ext
    funext r
    change g.val (reach e r.property.choose) = g.val r
    exact congrArg g.val (Subtype.ext r.property.choose_spec)

/-- All unattested classes are independent; the forced branch uses only a
known label, never a default. Also valid for an empty answer carrier. -/
noncomputable def freeBijection (e : α → F) (known : Known α β)
    (hf : FactorsOn e known) :
    Bijection (ReachableExtensions e known) (Unattested e known → β) := by
  classical
  let restrict : ReachableExtensions e known → (Unattested e known → β) :=
    fun g u => g.val u.val
  let extend : (Unattested e known → β) → ReachableExtensions e known := fun b =>
    ⟨fun r => if h : Attested known r then h.choose.2 else b ⟨r, h⟩, by
      intro p hp
      have h : Attested known (reach e p.1) := ⟨p, hp, rfl⟩
      rw [dif_pos h]
      exact hf _ h.choose_spec.1 p hp h.choose_spec.2⟩
  refine ⟨restrict, extend, ?_, ?_⟩
  · intro g
    apply Subtype.ext
    funext r
    change (if h : Attested known r then h.choose.2 else g.val r) = g.val r
    by_cases h : Attested known r
    · rw [dif_pos h]
      have he : reach e h.choose.1 = r := Subtype.ext h.choose_spec.2
      exact (g.property h.choose h.choose_spec.1).symm.trans (congrArg g.val he)
    · rw [dif_neg h]
  · intro b
    funext u
    change (if h : Attested known u.val then h.choose.2 else b ⟨u.val, h⟩) = b u
    rw [dif_neg u.property]

noncomputable def extensionBijection (e : α → F) (known : Known α β)
    (hf : FactorsOn e known) :
    Bijection (Extensions e known) (Unattested e known → β) :=
  (reachableBijection e known).trans (freeBijection e known hf)

/-- Inconsistent labels imply an empty extension type, without Inhabited β. -/
def inconsistentCount (e : α → F) (known : Known α β)
    (hn : ¬ FactorsOn e known) : Bijection (Extensions e known) (Fin 0) where
  forward H := False.elim (hn (fun p hp q hq h =>
    (H.property.2 p hp).symm.trans ((H.property.1 _ _ h).trans (H.property.2 q hq))))
  backward z := Fin.elim0 z
  left_inv H := False.elim (hn (fun p hp q hq h =>
    (H.property.2 p hp).symm.trans ((H.property.1 _ _ h).trans (H.property.2 q hq))))
  right_inv z := Fin.elim0 z

/-! ### Finite cardinal arithmetic, proved by explicit indexing. -/

private def finProductStep (m k : Nat)
    (prev : Bijection (Fin m × Fin k) (Fin (m * k))) :
    Bijection (Fin (m + 1) × Fin k) (Fin (k + m * k)) := by
  let tail (p : Fin (m + 1) × Fin k) (h : p.1.val ≠ 0) : Fin m × Fin k :=
    (⟨p.1.val - 1, by have := p.1.isLt; omega⟩, p.2)
  let lift (p : Fin m × Fin k) : Fin (m + 1) × Fin k :=
    (⟨p.1.val + 1, by have := p.1.isLt; omega⟩, p.2)
  let low (p : Fin k) : Fin (k + m * k) := ⟨p.val, by have := p.isLt; omega⟩
  let high (p : Fin (m * k)) : Fin (k + m * k) :=
    ⟨k + p.val, by have := p.isLt; omega⟩
  let drop (z : Fin (k + m * k)) (h : ¬ z.val < k) : Fin (m * k) :=
    ⟨z.val - k, by have := z.isLt; omega⟩
  let enc (p : Fin (m + 1) × Fin k) : Fin (k + m * k) :=
    if h : p.1.val = 0 then low p.2 else high (prev.forward (tail p h))
  let dec (z : Fin (k + m * k)) : Fin (m + 1) × Fin k :=
    if h : z.val < k then (⟨0, by omega⟩, ⟨z.val, h⟩)
    else lift (prev.backward (drop z h))
  refine ⟨enc, dec, ?_, ?_⟩
  · intro p
    by_cases h : p.1.val = 0
    · have hl : (low p.2).val < k := p.2.isLt
      change dec (enc p) = p
      simp only [enc, dif_pos h, dec, dif_pos hl]
      apply Prod.ext
      · apply Fin.ext; exact h.symm
      · rfl
    · let q := prev.forward (tail p h)
      have hh : ¬ (high q).val < k := by change ¬ k + q.val < k; omega
      have hd : drop (high q) hh = q := by apply Fin.ext; change k + q.val - k = q.val; omega
      change dec (enc p) = p
      simp only [enc, dif_neg h]
      change dec (high q) = p
      simp only [dec, dif_neg hh, hd, q, prev.left_inv]
      apply Prod.ext
      · apply Fin.ext; change p.1.val - 1 + 1 = p.1.val; omega
      · rfl
  · intro z
    by_cases h : z.val < k
    · change enc (dec z) = z
      simp only [dec, dif_pos h, enc, dif_pos rfl] <;> rfl
    · let p := prev.backward (drop z h)
      have hp : (lift p).1.val ≠ 0 := by change p.1.val + 1 ≠ 0; omega
      have ht : tail (lift p) hp = p := by
        apply Prod.ext
        · apply Fin.ext; change p.1.val + 1 - 1 = p.1.val; omega
        · rfl
      change enc (dec z) = z
      simp only [dec, dif_neg h]
      change enc (lift p) = z
      simp only [enc, dif_neg hp, ht, p, prev.right_inv]
      apply Fin.ext
      change k + (z.val - k) = z.val
      omega

private def finProduct (m k : Nat) : Bijection (Fin m × Fin k) (Fin (m * k)) := by
  induction m with
  | zero =>
    rw [Nat.zero_mul]
    exact ⟨fun p => Fin.elim0 p.1, Fin.elim0,
      fun p => Fin.elim0 p.1, fun z => Fin.elim0 z⟩
  | succ m ih =>
    rw [Nat.succ_mul, Nat.add_comm (m * k) k]
    exact finProductStep m k ih

private def splitFunction (n m : Nat) :
    Bijection (Fin (n + 1) → Fin m) (Fin m × (Fin n → Fin m)) where
  forward f := (f 0, fun i => f i.succ)
  backward p := Fin.cases p.1 p.2
  left_inv f := by
    funext i
    refine Fin.cases ?_ (fun j => ?_) i
    · simp
    · simp
  right_inv p := by
    apply Prod.ext
    · simp
    · funext i; simp

private def prodRight {X Y Z : Type} (b : Bijection Y Z) :
    Bijection (X × Y) (X × Z) where
  forward p := (p.1, b.forward p.2)
  backward p := (p.1, b.backward p.2)
  left_inv p := Prod.ext rfl (b.left_inv p.2)
  right_inv p := Prod.ext rfl (b.right_inv p.2)

/-- Index the entire finite function space, including 0^0 = 1. -/
def finFunctions (n m : Nat) : Bijection (Fin n → Fin m) (Fin (m ^ n)) := by
  induction n with
  | zero =>
    rw [Nat.pow_zero]
    refine ⟨fun _ => 0, fun _ i => Fin.elim0 i, ?_, ?_⟩
    · intro f; funext i; exact Fin.elim0 i
    · intro i; apply Fin.ext; have := i.isLt; omega
  | succ n ih =>
    rw [Nat.pow_succ, Nat.mul_comm (m ^ n) m]
    exact (splitFunction n m).trans ((prodRight ih).trans (finProduct m (m ^ n)))

/-- `freeIndex` is an exact finite inventory of R minus A, not its list length
with duplicates. `answerIndex` is an exact inventory of β. -/
noncomputable def extensionCount (e : α → F) (known : Known α β)
    (hf : FactorsOn e known) {n m : Nat}
    (freeIndex : Bijection (Unattested e known) (Fin n))
    (answerIndex : Bijection β (Fin m)) :
    Bijection (Extensions e known) (Fin (m ^ n)) :=
  (extensionBijection e known hf).trans
    ((Bijection.arrow freeIndex answerIndex).trans (finFunctions n m))

/-- Codes are for cardinal indexing only; no ordering or ruling arithmetic. -/
def hukmIndex : Bijection Hukm (Fin 5) where
  forward h := match h with
    | .haram => 0 | .makruh => 1 | .mubah => 2 | .mandub => 3 | .wajib => 4
  backward i := match i.val with
    | 0 => .haram | 1 => .makruh | 2 => .mubah | 3 => .mandub | _ => .wajib
  left_inv h := by cases h <;> rfl
  right_inv i := by
    apply Fin.ext
    have hi := i.isLt
    change (match (match i.val with
      | 0 => Hukm.haram | 1 => Hukm.makruh | 2 => Hukm.mubah | 3 => Hukm.mandub | _ => Hukm.wajib) with
      | .haram => 0 | .makruh => 1 | .mubah => 2 | .mandub => 3 | .wajib => 4) = i.val
    have h : i.val = 0 ∨ i.val = 1 ∨ i.val = 2 ∨ i.val = 3 ∨ i.val = 4 := by omega
    rcases h with h | h | h | h | h <;> simp [h]

noncomputable def hukmExtensionCount (e : α → F) (known : Known α Hukm)
    (hf : FactorsOn e known) {n : Nat}
    (freeIndex : Bijection (Unattested e known) (Fin n)) :
    Bijection (Extensions e known) (Fin (5 ^ n)) :=
  extensionCount e known hf freeIndex hukmIndex

end Usul.Cat.FactorCount
