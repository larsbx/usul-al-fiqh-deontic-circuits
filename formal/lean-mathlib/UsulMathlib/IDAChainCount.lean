import Mathlib.Data.Sym.Card
import Mathlib.Data.Multiset.Sort
import Mathlib.Data.List.Sort
import Mathlib.SetTheory.Cardinal.Finite

/-! Single-gap cardinality via the unique sorted representative of a multiset.
Fin indices encode order positions only; they do not measure rulings. -/
namespace UsulMathlib.IDAChainCount

abbrev SortedWords (n m : Nat) :=
  {l : List (Fin (m+1)) // l.length = n ∧ l.Pairwise (· ≤ ·)}

abbrev WeakMaps (n m : Nat) :=
  {f : Fin n → Fin (m+1) // Monotone f}

/-- Every multiset of the prescribed size has exactly one sorted word. -/
def wordEquiv (n m : Nat) : SortedWords n m ≃ Sym (Fin (m+1)) n where
  toFun l := ⟨(l.val : Multiset (Fin (m+1))), by simpa using l.property.1⟩
  invFun s := ⟨s.val.sort (· ≤ ·), by
    constructor
    · rw [Multiset.length_sort]; exact s.property
    · exact Multiset.pairwise_sort _ _⟩
  left_inv l := by
    apply Subtype.ext
    change ((l.val : Multiset (Fin (m+1))).sort (· ≤ ·)) = l.val
    rw [Multiset.coe_sort]
    exact List.mergeSort_eq_self (· ≤ ·) l.property.2
  right_inv s := by
    apply Subtype.ext
    exact Multiset.sort_eq s.val (· ≤ ·)

/-- Relate sorted words to actual monotone functions on a finite chain. -/
noncomputable def mapEquiv (n m : Nat) : WeakMaps n m ≃ SortedWords n m :=
  Equiv.ofBijective
    (fun f => ⟨List.ofFn f.val, List.length_ofFn,
      (List.sortedLE_ofFn_iff.mpr f.property).pairwise⟩)
    (by
      constructor
      · intro f g h
        apply Subtype.ext
        exact List.ofFn_injective (congrArg Subtype.val h)
      · rintro ⟨l,hl,hs⟩
        subst n
        refine ⟨⟨l.get, ?_⟩, ?_⟩
        · exact (List.sortedLE_iff_pairwise.mpr hs)
        · apply Subtype.ext
          exact List.ofFn_get l)

theorem gap_card (n m : Nat) :
    Nat.card (WeakMaps n m) = Nat.choose (n+m) n := by
  rw [Nat.card_congr ((mapEquiv n m).trans (wordEquiv n m)),
      Nat.card_eq_fintype_card, Sym.card_sym_eq_choose, Fintype.card_fin]
  congr 1
  omega

/-- A gap with inclusive bounds a and b is translated to codes 0..b-a.
The representation itself excludes descending endpoints. -/
theorem inclusive_gap_card (n a b : Nat) (h : a ≤ b) :
    Nat.card (WeakMaps n (b-a)) = Nat.choose (n+b-a) n := by
  rw [gap_card]
  congr 1
  omega

/-- Product model for independent gaps with endpoints already fixed. -/
def GapFamily : List (Nat × Nat) → Type
  | [] => Unit
  | (n,m) :: rest => WeakMaps n m × GapFamily rest

def gapProduct : List (Nat × Nat) → Nat
  | [] => 1
  | (n,m) :: rest => Nat.choose (n+m) n * gapProduct rest

theorem gap_family_card (gaps : List (Nat × Nat)) :
    Nat.card (GapFamily gaps) = gapProduct gaps := by
  induction gaps with
  | nil => simp [GapFamily, gapProduct]
  | cons p rest ih =>
    rcases p with ⟨n,m⟩
    rw [GapFamily, gapProduct, Nat.card_prod, gap_card, ih]

theorem five_chain_card (n : Nat) :
    Nat.card (WeakMaps n 4) = Nat.choose (n+4) n := gap_card n 4

/-- Cardinality of the normalized lower-half domain in the reversal model.
The bridge from full reversal-equivariant chains to this domain is separate. -/
theorem reversal_half_card (n : Nat) :
    Nat.card (WeakMaps (n/2) 2) = Nat.choose (n/2+2) (n/2) :=
  gap_card (n/2) 2

#print axioms gap_card
#print axioms inclusive_gap_card
#print axioms gap_family_card
#print axioms reversal_half_card
end UsulMathlib.IDAChainCount
