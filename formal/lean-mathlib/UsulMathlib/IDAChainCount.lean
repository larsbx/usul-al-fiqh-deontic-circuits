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
/-! Reversal-equivariant finite chains, represented by qualitative order codes.
The left half is bounded by code 2. The right half is its reflected dual. -/

def reversePoint {n : Nat} (i : Fin n) : Fin n :=
  ⟨n-1-i.val, by have hi := i.isLt; omega⟩

@[simp] theorem reversePoint_reverse {n : Nat} (i : Fin n) :
    reversePoint (reversePoint i) = i := by
  apply Fin.ext
  change n-1-(n-1-i.val) = i.val
  have hi := i.isLt
  omega

abbrev MirrorMaps (n : Nat) :=
  {f : Fin n → Fin 5 // Monotone f ∧
    ∀ i, (f (reversePoint i)).val = 4-(f i).val}

private def embedHalf {n : Nat} (i : Fin (n/2)) : Fin n :=
  ⟨i.val, by have hi := i.isLt; omega⟩

private theorem half_bound {n : Nat} (f : MirrorMaps n) (i : Fin (n/2)) :
    (f.val (embedHalf i)).val < 3 := by
  have hi := i.isLt
  have hle : embedHalf i ≤ reversePoint (embedHalf i) := by
    change i.val ≤ n-1-i.val
    omega
  have hm := f.property.1 hle
  have hd := f.property.2 (embedHalf i)
  have hb := (f.val (embedHalf i)).isLt
  change (f.val (embedHalf i)).val ≤ (f.val (reversePoint (embedHalf i))).val at hm
  omega

def restrictHalf {n : Nat} (f : MirrorMaps n) : WeakMaps (n/2) 2 :=
  ⟨fun i => ⟨(f.val (embedHalf i)).val, half_bound f i⟩, by
    intro i j h
    exact f.property.1 (show embedHalf i ≤ embedHalf j from h)⟩

private def halfValue {n : Nat} (g : WeakMaps (n/2) 2) (i : Fin n) : Nat :=
  if h : i.val < n/2 then (g.val ⟨i.val,h⟩).val
  else if h : (reversePoint i).val < n/2 then
    4-(g.val ⟨(reversePoint i).val,h⟩).val
  else 2

private theorem halfValue_left {n : Nat} (g : WeakMaps (n/2) 2)
    (i : Fin n) (h : i.val < n/2) :
    halfValue g i = (g.val ⟨i.val,h⟩).val := by
  simp only [halfValue, dif_pos h]

private theorem halfValue_right {n : Nat} (g : WeakMaps (n/2) 2)
    (i : Fin n) (h : (reversePoint i).val < n/2) :
    halfValue g i = 4-(g.val ⟨(reversePoint i).val,h⟩).val := by
  have hi : ¬ i.val < n/2 := by
    change n-1-i.val < n/2 at h
    have hb := i.isLt
    omega
  simp only [halfValue, dif_neg hi, dif_pos h]

private theorem halfValue_center {n : Nat} (g : WeakMaps (n/2) 2)
    (i : Fin n) (h : ¬ i.val < n/2) (hr : ¬ (reversePoint i).val < n/2) :
    halfValue g i = 2 := by
  simp only [halfValue, dif_neg h, dif_neg hr]

private theorem halfValue_bound {n : Nat} (g : WeakMaps (n/2) 2)
    (i : Fin n) : halfValue g i < 5 := by
  by_cases hi : i.val < n/2
  · rw [halfValue_left g i hi]
    have hb := (g.val ⟨i.val,hi⟩).isLt
    omega
  · by_cases hr : (reversePoint i).val < n/2
    · rw [halfValue_right g i hr]
      omega
    · rw [halfValue_center g i hi hr]
      decide

private theorem halfValue_dual {n : Nat} (g : WeakMaps (n/2) 2)
    (i : Fin n) : halfValue g (reversePoint i) = 4-halfValue g i := by
  by_cases hi : i.val < n/2
  · have hr : (reversePoint (reversePoint i)).val < n/2 := by simpa using hi
    rw [halfValue_right g (reversePoint i) hr, halfValue_left g i hi]
    simp only [reversePoint_reverse]
  · by_cases hr : (reversePoint i).val < n/2
    · rw [halfValue_left g (reversePoint i) hr, halfValue_right g i hr]
      have hb := (g.val ⟨(reversePoint i).val,hr⟩).isLt
      omega
    · have hrr : ¬ (reversePoint (reversePoint i)).val < n/2 := by simpa using hi
      rw [halfValue_center g (reversePoint i) hr hrr, halfValue_center g i hi hr]

private theorem halfValue_mono {n : Nat} (g : WeakMaps (n/2) 2)
    {i j : Fin n} (h : i ≤ j) : halfValue g i ≤ halfValue g j := by
  have hij : i.val ≤ j.val := h
  have hiBound := i.isLt
  have hjBound := j.isLt
  by_cases hi : i.val < n/2
  · by_cases hj : j.val < n/2
    · rw [halfValue_left g i hi, halfValue_left g j hj]
      exact g.property (show (⟨i.val,hi⟩ : Fin (n/2)) ≤ ⟨j.val,hj⟩ from h)
    · by_cases hjr : (reversePoint j).val < n/2
      · rw [halfValue_left g i hi, halfValue_right g j hjr]
        have a := (g.val ⟨i.val,hi⟩).isLt
        have b := (g.val ⟨(reversePoint j).val,hjr⟩).isLt
        omega
      · rw [halfValue_left g i hi, halfValue_center g j hj hjr]
        have a := (g.val ⟨i.val,hi⟩).isLt
        omega
  · have hj : ¬ j.val < n/2 := by omega
    by_cases hir : (reversePoint i).val < n/2
    · have hjr : (reversePoint j).val < n/2 := by
        change n-1-i.val < n/2 at hir
        change n-1-j.val < n/2
        omega
      rw [halfValue_right g i hir, halfValue_right g j hjr]
      have hrev : (⟨(reversePoint j).val,hjr⟩ : Fin (n/2)) ≤
          ⟨(reversePoint i).val,hir⟩ := by
        change n-1-j.val ≤ n-1-i.val
        omega
      have hm := g.property hrev
      change (g.val ⟨(reversePoint j).val,hjr⟩).val ≤
        (g.val ⟨(reversePoint i).val,hir⟩).val at hm
      omega
    · by_cases hjr : (reversePoint j).val < n/2
      · rw [halfValue_center g i hi hir, halfValue_right g j hjr]
        have b := (g.val ⟨(reversePoint j).val,hjr⟩).isLt
        omega
      · rw [halfValue_center g i hi hir, halfValue_center g j hj hjr]

def extendHalf {n : Nat} (g : WeakMaps (n/2) 2) : MirrorMaps n :=
  ⟨fun i => ⟨halfValue g i,halfValue_bound g i⟩,
    fun _ _ h => halfValue_mono g h, halfValue_dual g⟩

/-- On the center, reflection fixes the point. On each other point,
reconstruction uses either its lower-half value or its partner. -/
theorem extend_restrict {n : Nat} (f : MirrorMaps n) :
    extendHalf (restrictHalf f) = f := by
  apply Subtype.ext
  funext i
  apply Fin.ext
  change halfValue (restrictHalf f) i = (f.val i).val
  by_cases hi : i.val < n/2
  · rw [halfValue_left _ i hi] <;> rfl
  · by_cases hr : (reversePoint i).val < n/2
    · rw [halfValue_right _ i hr]
      change 4-(f.val (reversePoint i)).val = (f.val i).val
      have h := f.property.2 i
      have hb := (f.val i).isLt
      omega
    · rw [halfValue_center _ i hi hr]
      have he : reversePoint i = i := by
        apply Fin.ext
        change n-1-i.val = i.val
        change ¬ n-1-i.val < n/2 at hr
        have hb := i.isLt
        omega
      have h := f.property.2 i
      rw [he] at h
      have hb := (f.val i).isLt
      omega

theorem restrict_extend {n : Nat} (g : WeakMaps (n/2) 2) :
    restrictHalf (extendHalf g) = g := by
  apply Subtype.ext
  funext i
  apply Fin.ext
  change halfValue g (embedHalf i) = (g.val i).val
  rw [halfValue_left g (embedHalf i) (show (embedHalf i).val < n/2 from i.isLt)] <;> rfl

def mirrorEquiv (n : Nat) : MirrorMaps n ≃ WeakMaps (n/2) 2 where
  toFun := restrictHalf
  invFun := extendHalf
  left_inv := extend_restrict
  right_inv := restrict_extend

theorem mirror_card (n : Nat) :
    Nat.card (MirrorMaps n) = Nat.choose (n/2+2) (n/2) :=
  (Nat.card_congr (mirrorEquiv n)).trans (reversal_half_card n)

#print axioms mirror_card

end UsulMathlib.IDAChainCount
