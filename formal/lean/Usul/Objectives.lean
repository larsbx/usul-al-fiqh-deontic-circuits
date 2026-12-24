import Usul.Sadi
import Usul.Readings.Maqasid

/-!
# Objectives: a declared standard that rulings are audited against

A `Spec` states objectives, the order between them, and the basis of each. `audit` compares a ruling
that was derived elsewhere with what the spec's objectives favour. It returns a `Finding`, never a
`Hukm`: a `tension` sends the case to review (a wrong annotation, a wrong encoding, a missing
exception, a wrong spec, or a real taʿāruḍ) and settles nothing by itself.

* **The constraint** is al-Saʿdī's Q1 (`Usul.Sadi.Q01`): what is commanded has the greater benefit, what
  is forbidden the greater harm. Q1 weighs in `Nat`; here the comparison is an order, so nothing is
  measured. `tension_refutes_q01` links the two. Q1 says nothing of the mubāḥ, so neither does this.
* **What counts.** An interest counts only when the spec's stance accepts it as a proof
  (`Usul.Readings.Maqasid.hujja`). One the law has cancelled never counts (`ilgha_never_counts`).
* **Taʿabbud.** «الأصل في العبادات بالنسبة إلى المكلف التعبد دون الالتفات إلى المعاني، وأصل العادات
  الالتفات إلى المعاني» (al-Muwāfaqāt, `src:openiti-muwafaqat-shamela11435/v02:p513`). An act annotated
  `taabbudi` is out of scope; no purpose is supplied for it.
* **Uncertain annotation** is a list of admissible annotations, and an open policy point a list of
  specs. A finding stands only when all of them give it (`audit_eq_iff`).
* **User-defined objectives** are written as a `Declaration`, checked by `Declaration.lawful`, and added
  to a spec by `Spec.extend`. They stand in no order to the spec's own objectives, so they can decide a
  case only when no interest of the spec counts in it (`extend_direction`, `extend_never_flips`).

What an act serves or harms is a semantic judgement. It enters as data, is not checked here, and is
a candidate until reviewed. Lifting al-Kawkab's order from two interests to several (`outweighs`) is a
modelling choice, not a statement of his. Status: candidate.
-/

namespace Usul.Objectives

open Usul Usul.Readings.Maqasid

/-! ## Specs -/

/-- Why a spec says what it says: a locus in a registered witness, or its author's own choice. -/
inductive Basis where
  | sourced (locus : String)
  | stipulated (rationale : String)
  deriving DecidableEq, Repr

def Basis.isStipulated : Basis → Bool
  | .stipulated _ => true
  | .sourced _ => false

/-- The text a basis must carry. -/
def Basis.text : Basis → String
  | .sourced s | .stipulated s => s

/-- Objectives `Ω` with their ranks, a strict partial order (`before a b`: `a` is put first), the
stance on istiṣlāḥ, and the basis of each objective and of each ordered pair. Two objectives neither of
which is before the other are left unordered, and a conflict between them unsettled. -/
structure Spec (Ω : Type) where
  rutba : Ω → Rutba
  before : Ω → Ω → Bool
  stance : Stance
  basis : Ω → Basis
  orderBasis : Ω → Ω → Basis
  irrefl : ∀ a, before a a = false
  trans : ∀ a b c, before a b = true → before b c = true → before a c = true

/-- An interest at stake in an act: its objective and, as `Maslaha` has them, the law's witness to it,
its certainty and its universality. -/
structure Interest (Ω : Type) where
  objective : Ω
  shahada : Shahada
  qatiyya : Bool := false
  kulliyya : Bool := false
  deriving DecidableEq, Repr

/-- One admissible annotation of an act: taʿabbudī, or the interests doing it secures and harms. -/
inductive Annotation (Ω : Type) where
  | taabbudi
  | effects (secures harms : List (Interest Ω))
  deriving DecidableEq, Repr

variable {Ω Υ : Type}

/-- The interest counts when the spec's stance accepts it as a proof. -/
def Spec.counts (s : Spec Ω) (i : Interest Ω) : Bool :=
  hujja s.stance ⟨i.shahada, s.rutba i.objective, i.qatiyya, i.kulliyya⟩

/-- A cancelled interest never counts, whatever the spec: «لا خلاف في بطلانه» (`hujja`). -/
theorem ilgha_never_counts (s : Spec Ω) (i : Interest Ω) (h : i.shahada = .ilgha) :
    s.counts i = false := by
  simp [Spec.counts, hujja, h]

/-- An attested interest always counts. -/
theorem itibar_counts (s : Spec Ω) (i : Interest Ω) (h : i.shahada = .itibar) : s.counts i = true := by
  simp [Spec.counts, hujja, h]

/-! ## What the objectives favour -/

/-- Some interest of `xs` is put before every interest of `ys`. -/
def Spec.outweighs (s : Spec Ω) (xs ys : List (Interest Ω)) : Bool :=
  xs.any fun x => ys.all fun y => s.before x.objective y.objective

theorem Spec.outweighs_iff (s : Spec Ω) (xs ys : List (Interest Ω)) :
    s.outweighs xs ys = true ↔ ∃ x ∈ xs, ∀ y ∈ ys, s.before x.objective y.objective = true := by
  simp [Spec.outweighs]

/-- The two sides cannot outweigh each other. -/
theorem Spec.outweighs_asymm (s : Spec Ω) (xs ys : List (Interest Ω)) (h : s.outweighs xs ys = true) :
    s.outweighs ys xs = false := by
  refine Bool.eq_false_iff.mpr fun h' => ?_
  obtain ⟨x, hx, hxy⟩ := (s.outweighs_iff _ _).mp h
  obtain ⟨y, hy, hyx⟩ := (s.outweighs_iff _ _).mp h'
  have := s.trans _ _ _ (hxy y hy) (hyx x hx)
  simp [s.irrefl] at this

/-- What the spec favours: doing, leaving, or neither. -/
def Spec.favours (s : Spec Ω) (secures harms : List (Interest Ω)) : Option Hukm.Mode :=
  if s.outweighs (secures.filter s.counts) (harms.filter s.counts) then some .talabFil
  else if s.outweighs (harms.filter s.counts) (secures.filter s.counts) then some .talabTark
  else none

theorem Spec.favours_ne_takhyir (s : Spec Ω) (g l : List (Interest Ω)) : s.favours g l ≠ some .takhyir := by
  unfold Spec.favours; split
  · simp
  · split <;> simp

theorem Spec.favours_fil (s : Spec Ω) (g l : List (Interest Ω)) :
    s.favours g l = some .talabFil ↔ s.outweighs (g.filter s.counts) (l.filter s.counts) = true := by
  unfold Spec.favours; split <;> simp_all

theorem Spec.favours_tark (s : Spec Ω) (g l : List (Interest Ω)) :
    s.favours g l = some .talabTark ↔ s.outweighs (l.filter s.counts) (g.filter s.counts) = true := by
  unfold Spec.favours
  split
  · next h => simp [s.outweighs_asymm _ _ h]
  · simp

/-- Leaving the act secures what doing it harms, and harms what doing it secures. -/
theorem Spec.favours_swap (s : Spec Ω) (g l : List (Interest Ω)) :
    (s.favours g l = some .talabFil ↔ s.favours l g = some .talabTark) := by
  rw [s.favours_fil, s.favours_tark]

/-! ## The audit -/

/-- `unsettled` is not permission, and `coheres` is not proof: neither is a ruling. -/
inductive Finding where
  | coheres | tension | unsettled | outOfScope
  deriving DecidableEq, Repr

/-- A ruling against what the objectives favour. The mubāḥ is unconstrained, as in Q1. -/
def compare : Option Hukm.Mode → Hukm.Mode → Finding
  | some .talabFil, .talabFil | some .talabTark, .talabTark => .coheres
  | some .talabFil, .talabTark | some .talabTark, .talabFil => .tension
  | _, _ => .unsettled

/-- The finding of one spec on one annotation. -/
def Spec.check (s : Spec Ω) (h : Hukm) : Annotation Ω → Finding
  | .taabbudi => .outOfScope
  | .effects g l => compare (s.favours g l) h.mode

/-- The omission of an act is audited exactly as the act: `σ` with the two sides exchanged. -/
theorem check_omission (s : Spec Ω) (h : Hukm) (g l : List (Interest Ω)) :
    s.check (Hukm.σ h) (.effects l g) = s.check h (.effects g l) := by
  have h₁ := s.favours_swap g l
  have h₂ := s.favours_swap l g
  have hg := s.favours_ne_takhyir g l
  have hl := s.favours_ne_takhyir l g
  simp only [Spec.check, Hukm.σ_swaps_mode]
  rcases e : s.favours g l with _ | m <;> rcases e' : s.favours l g with _ | m' <;>
    cases h <;> (try cases m) <;> (try cases m') <;> simp_all [compare, Hukm.mode]

/-- A mubāḥ ruling is never in tension, nor confirmed. -/
theorem mubah_unconstrained (s : Spec Ω) (g l : List (Interest Ω)) :
    s.check .mubah (.effects g l) = .unsettled := by
  simp only [Spec.check, Hukm.mode]
  cases s.favours g l with
  | none => rfl
  | some m => cases m <;> rfl

/-- Weights agree with a spec on an act when the side it favours is the heavier. -/
def Spec.Agrees (s : Spec Ω) (g l : List (Interest Ω)) (w : Sadi.Weighing) : Prop :=
  (s.favours g l = some .talabFil → w.harm < w.benefit) ∧
    (s.favours g l = some .talabTark → w.benefit < w.harm)

/-- **Tension is a breach of Q1**: no ruling in tension satisfies it, under any weights that agree with
the spec. -/
theorem tension_refutes_q01 {Act : Type} (s : Spec Ω) (ruling : Act → Hukm) (w : Act → Sadi.Weighing)
    (a : Act) (g l : List (Interest Ω)) (hw : s.Agrees g l (w a))
    (ht : s.check (ruling a) (.effects g l) = .tension) : ¬ Sadi.Q01 ruling w := by
  intro hq
  obtain ⟨hf, hl⟩ := hq a
  obtain ⟨wf, wl⟩ := hw
  simp only [Spec.check] at ht
  rcases e : s.favours g l with _ | m
  · simp [e, compare] at ht
  · cases m <;> cases hm : (ruling a).mode <;> simp_all [compare] <;> omega

/-! ### Several annotations, several specs -/

/-- The common finding, or `unsettled` when there is none. -/
def common : List Finding → Finding
  | [] => .unsettled
  | f :: fs => if fs.all (· == f) then f else .unsettled

theorem common_eq_iff {fs : List Finding} {f : Finding} (hf : f ≠ .unsettled) :
    common fs = f ↔ fs ≠ [] ∧ ∀ x ∈ fs, x = f := by
  cases fs with
  | nil => simp [common, hf.symm]
  | cons a t =>
    simp only [common]
    split
    · next h => simp at h ⊢; exact fun e x hx => (h x hx).trans e
    · next h =>
      simp at h
      obtain ⟨x, hx, hne⟩ := h
      simp only [ne_eq, reduceCtorEq, not_false_eq_true, List.mem_cons, forall_eq_or_imp, true_and]
      exact ⟨fun e => absurd e.symm hf, fun ⟨e, ht⟩ => absurd ((ht x hx).trans e.symm) hne⟩

/-- Audit a ruling under every spec left open and every admissible annotation. -/
def audit (specs : List (Spec Ω)) (h : Hukm) (annotations : List (Annotation Ω)) : Finding :=
  common (specs.flatMap fun s => annotations.map (s.check h))

/-- A finding stands exactly when there is something to audit and every combination gives it. -/
theorem audit_eq_iff {specs : List (Spec Ω)} {h : Hukm} {as : List (Annotation Ω)} {f : Finding}
    (hf : f ≠ .unsettled) :
    audit specs h as = f ↔ specs ≠ [] ∧ as ≠ [] ∧ ∀ s ∈ specs, ∀ a ∈ as, s.check h a = f := by
  rw [audit, common_eq_iff hf]
  simp only [List.mem_flatMap, List.mem_map, forall_exists_index, and_imp]
  constructor
  · rintro ⟨hne, hall⟩
    refine ⟨?_, ?_, fun s hs a ha => hall _ s hs a ha rfl⟩
    · rintro rfl; simp at hne
    · rintro rfl; simp at hne
  · rintro ⟨hs, ha, hall⟩
    refine ⟨?_, fun x s hs' a ha' e => e ▸ hall s hs' a ha'⟩
    obtain ⟨s, ss, rfl⟩ := List.exists_cons_of_ne_nil hs
    obtain ⟨a, as', rfl⟩ := List.exists_cons_of_ne_nil ha
    simp

/-- More uncertainty never changes one finding to another: what stands for the larger lists stands
for the smaller. -/
theorem audit_antitone {ss ss' : List (Spec Ω)} {h : Hukm} {as as' : List (Annotation Ω)} {f : Finding}
    (hf : f ≠ .unsettled) (hs : ∀ s ∈ ss, s ∈ ss') (ha : ∀ a ∈ as, a ∈ as') (hs0 : ss ≠ []) (ha0 : as ≠ [])
    (h' : audit ss' h as' = f) : audit ss h as = f :=
  (audit_eq_iff hf).mpr
    ⟨hs0, ha0, fun s m a m' => ((audit_eq_iff hf).mp h').2.2 s (hs s m) a (ha a m')⟩

/-! ## What a finding rests on -/

/-- Whether anything stipulated is in play: a counted interest whose objective is stipulated, or a
stipulated order between two counted interests. It may flag a stipulation the finding did not need. -/
def Spec.restsOnStipulation (s : Spec Ω) : Annotation Ω → Bool
  | .taabbudi => false
  | .effects g l =>
    let c := (g ++ l).filter s.counts
    c.any (fun i => (s.basis i.objective).isStipulated) ||
      c.any fun i => c.any fun j =>
        s.before i.objective j.objective && (s.orderBasis i.objective j.objective).isStipulated

/-- A spec with a source for every objective and every ordered pair. -/
def Spec.Sourced (s : Spec Ω) : Prop :=
  (∀ a, (s.basis a).isStipulated = false) ∧
    ∀ a b, s.before a b = true → (s.orderBasis a b).isStipulated = false

theorem sourced_rests_on_sources (s : Spec Ω) (hs : s.Sourced) (a : Annotation Ω) :
    s.restsOnStipulation a = false := by
  cases a with
  | taabbudi => rfl
  | effects g l =>
    simp only [Spec.restsOnStipulation, Bool.or_eq_false_iff, List.any_eq_false, Bool.and_eq_true,
      not_and, Bool.not_eq_true]
    exact ⟨fun i _ => hs.1 _, fun i _ j _ => hs.2 _ _⟩

/-! ## The sourced spec: al-Kawkab's order -/

/-- al-Kawkab's maqāṣid under a stance and a reading of dīn, both given by the user of the spec: they are
policy points, and to leave one open is to audit under each of its values. The order among the
kulliyyāt other than dīn is read from his «ف», not stated as a rule of tarjīḥ (roadmap M14, question 3). -/
def kawkab (st : Stance) (r : DinReading) : Spec Maqsad where
  rutba := Maqsad.rutba
  before a b := taqdim r a b == .first
  stance := st
  basis
    | .mukammil => .sourced "src:openiti-kawkab-shamela12019/v04:p163"
    | .haji | .tahsini => .sourced "src:openiti-kawkab-shamela12019/v04:p727"
    | _ => .sourced "src:openiti-kawkab-shamela12019/v04:p160"
  orderBasis a b :=
    if a.kulli.isSome && b.kulli.isSome then
      if a = .din ∨ b = .din then
        match r with
        | .kawkab => .sourced "src:openiti-kawkab-shamela12019/v04:p727"
        | .qila => .sourced "src:openiti-kawkab-shamela12019/v04:p728"
      else .sourced "src:openiti-kawkab-shamela12019/v04:p160"
    else .sourced "src:openiti-kawkab-shamela12019/v04:p727"
  irrefl a := by cases r <;> cases a <;> rfl
  trans a b c hab hbc := by
    simp only [beq_iff_eq] at hab hbc ⊢
    exact taqdim_trans r a b c hab hbc

theorem kawkab_sourced (st : Stance) (r : DinReading) : (kawkab st r).Sourced := by
  constructor
  · intro a; cases a <;> rfl
  · intro a b _; cases r <;> cases a <;> cases b <;> rfl

/-- On one attested interest against another the spec is `taqdim`, no more and no less. -/
theorem kawkab_is_taqdim (st : Stance) (r : DinReading) (a b : Maqsad) :
    (kawkab st r).favours [⟨a, .itibar, false, false⟩] [⟨b, .itibar, false, false⟩] =
      match taqdim r a b with
      | .first => some .talabFil | .second => some .talabTark | .tawaqquf => none := by
  cases r <;> cases a <;> cases b <;> rfl

/-! ## User-defined objectives -/

/-- An objective as its author declares it. -/
structure Declared where
  name : String
  rutba : Rutba
  basis : Basis
  deriving DecidableEq, Repr

/-- A user's objectives, with the pairs `(i, j)` of positions in the list where `i` is put before `j`, each
with its own basis. Every pair is written out; none is inferred. -/
structure Declaration where
  objectives : List Declared
  order : List (Nat × Nat × Basis)
  deriving Repr

namespace Declaration

variable (d : Declaration)

abbrev Objective := Fin d.objectives.length

def before (i j : d.Objective) : Bool := d.order.any fun (a, b, _) => a == i.val && b == j.val

/-- Every name and basis is written; names are distinct; pairs name declared objectives. -/
def wellFormed : Bool :=
  let blank (s : String) : Bool := s.toList.all Char.isWhitespace
  d.objectives.all (fun o => !blank o.name && !blank o.basis.text) &&
    decide (d.objectives.map (·.name)).Nodup &&
    d.order.all fun (a, b, r) =>
      decide (a < d.objectives.length) && decide (b < d.objectives.length) && !blank r.text

/-- The declaration is accepted: well-formed, and its order strict and transitive as written. -/
def lawful : Bool :=
  d.wellFormed && decide (∀ i, d.before i i = false) &&
    decide (∀ i j k, d.before i j = true → d.before j k = true → d.before i k = true)

/-- A lawful declaration as a spec; the proof of `lawful` is required. -/
def toSpec (st : Stance) (h : d.lawful = true) : Spec d.Objective where
  rutba i := d.objectives[i].rutba
  before := d.before
  stance := st
  basis i := d.objectives[i].basis
  orderBasis i j :=
    ((d.order.find? fun (a, b, _) => a == i.val && b == j.val).map (·.2.2)).getD (.stipulated "")
  irrefl := by simp only [lawful, Bool.and_eq_true, decide_eq_true_eq] at h; exact h.1.2
  trans := by simp only [lawful, Bool.and_eq_true, decide_eq_true_eq] at h; exact h.2

end Declaration

/-! ### Adding them to a spec -/

/-- The spec with the user's objectives beside its own. No order holds between the two, and the spec's
stance governs both. To put a user's objective before a sourced one is not expressible here. -/
def Spec.extend (s : Spec Ω) (u : Spec Υ) : Spec (Ω ⊕ Υ) where
  rutba := Sum.elim s.rutba u.rutba
  before
    | .inl a, .inl b => s.before a b
    | .inr a, .inr b => u.before a b
    | _, _ => false
  stance := s.stance
  basis := Sum.elim s.basis u.basis
  orderBasis
    | .inl a, .inl b => s.orderBasis a b
    | .inr a, .inr b => u.orderBasis a b
    | _, _ => .stipulated "unordered"
  irrefl := by rintro (a | a) <;> simp [s.irrefl, u.irrefl]
  trans := by
    rintro (a | a) (b | b) (c | c) <;> simp
    · exact s.trans a b c
    · exact u.trans a b c

/-- An interest of the spec, or of the user, read in the extended spec. -/
def Interest.map {A B : Type} (f : A → B) (i : Interest A) : Interest B :=
  ⟨f i.objective, i.shahada, i.qatiyya, i.kulliyya⟩

/-- The interests of one side: the spec's, then the user's. -/
def join (xs : List (Interest Ω)) (us : List (Interest Υ)) : List (Interest (Ω ⊕ Υ)) :=
  xs.map (·.map .inl) ++ us.map (·.map .inr)

theorem extend_counts_inl (s : Spec Ω) (u : Spec Υ) (i : Interest Ω) :
    (s.extend u).counts (i.map .inl) = s.counts i := rfl

private theorem mem_counted_inl {s : Spec Ω} {u : Spec Υ} {xs : List (Interest Ω)} {us : List (Interest Υ)}
    {i : Interest Ω} (h : i ∈ xs.filter s.counts) :
    i.map .inl ∈ (join xs us).filter (s.extend u).counts := by
  simp only [List.mem_filter] at h ⊢
  exact ⟨List.mem_append_left _ (List.mem_map_of_mem h.1), h.2⟩

/-- If the extended spec has one side outweigh the other, so did the spec alone, unless no interest of
the spec counts on either side. -/
private theorem extend_outweighs (s : Spec Ω) (u : Spec Υ) (xs ys : List (Interest Ω))
    (us vs : List (Interest Υ))
    (h : (s.extend u).outweighs ((join xs us).filter (s.extend u).counts)
      ((join ys vs).filter (s.extend u).counts) = true) :
    s.outweighs (xs.filter s.counts) (ys.filter s.counts) = true ∨ ys.filter s.counts = [] := by
  obtain ⟨x, hx, hall⟩ := (Spec.outweighs_iff _ _ _).mp h
  simp only [join, List.filter_append, List.mem_append, List.mem_filter, List.mem_map] at hx
  rcases hx with ⟨⟨i, hi, rfl⟩, hc⟩ | ⟨⟨i, _, rfl⟩, _⟩
  · exact .inl ((s.outweighs_iff _ _).mpr
      ⟨i, List.mem_filter.mpr ⟨hi, hc⟩, fun y hy => hall _ (mem_counted_inl hy)⟩)
  · refine .inr (List.eq_nil_iff_forall_not_mem.mpr fun y hy => ?_)
    exact absurd (hall _ (mem_counted_inl hy)) (by simp [Spec.extend, Interest.map])

/-- An empty side is outweighed by any interest. -/
private theorem outweighs_nil (s : Spec Ω) {xs : List (Interest Ω)} (h : xs ≠ []) :
    s.outweighs xs [] = true := by
  obtain ⟨x, t, rfl⟩ := List.exists_cons_of_ne_nil h
  simp [Spec.outweighs]

/-- **User objectives never override sourced ones.** Where the extended spec favours a side, the spec
alone already favoured it, or no interest of the spec counts in the case at all. -/
theorem extend_direction (s : Spec Ω) (u : Spec Υ) (g l : List (Interest Ω)) (g' l' : List (Interest Υ))
    (m : Hukm.Mode) (h : (s.extend u).favours (join g g') (join l l') = some m) :
    s.favours g l = some m ∨ (g.filter s.counts = [] ∧ l.filter s.counts = []) := by
  cases m with
  | takhyir => exact absurd h (Spec.favours_ne_takhyir _ _ _)
  | talabFil =>
    rw [Spec.favours_fil] at h ⊢
    rcases extend_outweighs s u g l g' l' h with h | h
    · exact .inl h
    · by_cases hg : g.filter s.counts = []
      · exact .inr ⟨hg, h⟩
      · rw [h]; exact .inl (outweighs_nil s hg)
  | talabTark =>
    rw [Spec.favours_tark] at h ⊢
    rcases extend_outweighs s u l g l' g' h with h | h
    · exact .inl h
    · by_cases hl : l.filter s.counts = []
      · exact .inr ⟨h, hl⟩
      · rw [h]; exact .inl (outweighs_nil s hl)

/-- Adding user objectives leaves a settled finding as it was, or unsettles it. It never turns
`coheres` into `tension` or back. -/
theorem extend_never_flips (s : Spec Ω) (u : Spec Υ) (h : Hukm) (g l : List (Interest Ω))
    (g' l' : List (Interest Υ)) (hb : s.check h (.effects g l) ≠ .unsettled) :
    (s.extend u).check h (.effects (join g g') (join l l')) = s.check h (.effects g l) ∨
      (s.extend u).check h (.effects (join g g') (join l l')) = .unsettled := by
  simp only [Spec.check] at hb ⊢
  rcases e : (s.extend u).favours (join g g') (join l l') with _ | m
  · exact .inr rfl
  · rcases extend_direction s u g l g' l' m e with h' | ⟨hg, hl⟩
    · exact .inl (by rw [h'])
    · exact absurd (by simp [Spec.favours, hg, hl, Spec.outweighs, compare]) hb

/-- Without user interests in the case, the extended spec is the spec. -/
theorem extend_conservative (s : Spec Ω) (u : Spec Υ) (h : Hukm) (g l : List (Interest Ω)) :
    (s.extend u).check h (.effects (join g []) (join l [])) = s.check h (.effects g l) := by
  have hf : ∀ xs : List (Interest Ω), (join xs ([] : List (Interest Υ))).filter (s.extend u).counts =
      (xs.filter s.counts).map (·.map .inl) := by
    intro xs
    simp only [join, List.map_nil, List.append_nil, List.filter_map]
    rfl
  have ho : ∀ xs ys : List (Interest Ω),
      (s.extend u).outweighs (xs.map (·.map .inl)) (ys.map (·.map .inl)) = s.outweighs xs ys := by
    intro xs ys
    simp only [Spec.outweighs, List.any_map, List.all_map]
    rfl
  simp only [Spec.check, Spec.favours, hf, ho]

end Usul.Objectives
