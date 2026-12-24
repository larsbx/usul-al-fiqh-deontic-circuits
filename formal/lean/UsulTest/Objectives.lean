import Usul.Objectives

/-!
Vectors for `Usul.Objectives`: rulings audited against al-Kawkab's order, the findings that uncertainty
must unsettle, controls that must fail, and a user's own declaration.

The annotations are illustrative inputs. They are not reviewed readings of the cases they name, and
the user objectives below are invented for the test and attributed to no source.
-/

namespace UsulTest.Objectives

open Usul Usul.Readings.Maqasid Usul.Objectives

def attested {Ω : Type} (o : Ω) : Interest Ω := { objective := o, shahada := .itibar }
def cancelled {Ω : Type} (o : Ω) : Interest Ω := { objective := o, shahada := .ilgha }
def unattested {Ω : Type} (o : Ω) (q k : Bool) : Interest Ω := ⟨o, .irsal, q, k⟩

/-- Every reading of dīn, on the Rawḍa's stance. -/
def specs : List (Spec Maqsad) := [kawkab .rawda .kawkab, kawkab .rawda .qila]

/-! ## Rulings and their context -/

-- Eating what has najāsa (al-Muwāfaqāt v02 p026): forbidden, and nothing is at stake but the complement.
#guard audit specs .haram [.effects [] [attested .mukammil]] == .coheres
-- To keep life: the same ruling, carried over without its exception, is in tension; the exception coheres.
#guard audit specs .haram [.effects [attested .nafs] [attested .mukammil]] == .tension
#guard audit specs .wajib [.effects [attested .nafs] [attested .mukammil]] == .coheres
-- al-Lajna qa09648, on the bank's candidate facts: ending a life to relieve hardship.
#guard audit specs .haram [.effects [attested .haji] [attested .nafs]] == .coheres

/-! ## Uncertainty -/

-- The relief's rank is open, and does not matter.
#guard audit specs .haram [.effects [attested .haji] [attested .nafs], .effects [attested .tahsini] [attested .nafs]] == .coheres
-- The harm's rank is open, and does.
#guard audit specs .haram [.effects [attested .haji] [attested .nafs], .effects [attested .haji] [attested .haji]] == .unsettled
-- Dīn against life is settled on each reading, oppositely, and so unsettled while the reading is open.
#guard specs.map (·.check .wajib (.effects [attested .din] [attested .nafs])) == [.coheres, .tension]
#guard audit specs .wajib [.effects [attested .din] [attested .nafs]] == .unsettled
-- Wealth and honour are level; an objective is never before itself (life against life, as in qiṣāṣ).
#guard audit specs .haram [.effects [attested .mal] [attested .ird]] == .unsettled
#guard audit specs .wajib [.effects [attested .nafs] [attested .nafs]] == .unsettled
-- Nothing to audit is not a pass.
#guard audit specs .haram [] == .unsettled
#guard audit ([] : List (Spec Maqsad)) .haram [.effects [] [attested .nafs]] == .unsettled

/-! ## What counts -/

-- The king's fast: a cancelled interest lends no support, on any stance.
#guard [Stance.rawda, .mustasfa, .malik].all fun st =>
  (kawkab st .kawkab).check .wajib (.effects [cancelled .din] []) == .unsettled
-- An unattested ḍarūrī counts by the stance; a ḥājī on none.
#guard [Stance.rawda, .mustasfa, .malik].map (fun st =>
  (kawkab st .kawkab).check .wajib (.effects [unattested .nafs true true] [])) == [.unsettled, .coheres, .coheres]
#guard [Stance.rawda, .mustasfa, .malik].map (fun st =>
  (kawkab st .kawkab).check .wajib (.effects [unattested .nafs true false] [])) == [.unsettled, .unsettled, .coheres]
#guard [Stance.rawda, .mustasfa, .malik].all fun st =>
  (kawkab st .kawkab).check .wajib (.effects [unattested .haji true true] []) == .unsettled

/-! ## Scope -/

#guard audit specs .wajib [.taabbudi] == .outOfScope
-- Whether the act has an accessible purpose is itself disputed.
#guard audit specs .wajib [.taabbudi, .effects [attested .din] []] == .unsettled

/-! ## The audit can fail: the contrary ruling is caught -/

/-- The ruling of the contrary demand. -/
def contrary : Finding → Finding
  | .coheres => .tension | .tension => .coheres | f => f

#guard specs.all fun s => Maqsad.all.all fun a => Maqsad.all.all fun b =>
  [Hukm.wajib, .mandub, .mubah, .makruh, .haram].all fun h =>
    s.check (Hukm.σ h) (.effects [attested a] [attested b]) == contrary (s.check h (.effects [attested a] [attested b]))
-- Not vacuous: for every maqṣad there is a ruling it convicts.
#guard specs.all fun s => Maqsad.all.all fun a => s.check .haram (.effects [attested a] []) == .tension

/-! ## A user's declaration -/

/-- Two invented objectives, the first put before the second. -/
def mine : Declaration where
  objectives := [⟨"example A", .haji, .stipulated "invented for this test"⟩,
                 ⟨"example B", .tahsini, .stipulated "invented for this test"⟩]
  order := [(0, 1, .stipulated "invented for this test")]

theorem mineLawful : mine.lawful = true := by decide

def user : Spec mine.Objective := mine.toSpec .rawda mineLawful
def both : Spec (Maqsad ⊕ mine.Objective) := (kawkab .rawda .kawkab).extend user

def a : mine.Objective := ⟨0, by decide⟩
def b : mine.Objective := ⟨1, by decide⟩

-- Alone, the user's order decides; and the finding is marked as resting on a stipulation.
#guard user.check .haram (.effects [attested a] [attested b]) == .tension
#guard user.restsOnStipulation (.effects [attested a] [attested b])
-- Beside the sourced objectives: silent there, the user's decide, marked.
#guard both.check .haram (.effects [attested (.inr a)] []) == .tension
#guard both.restsOnStipulation (.effects [attested (.inr a)] [])
-- Against even the lowest sourced interest they decide nothing; they can only unsettle.
#guard both.check .haram (.effects [attested (.inr a)] [attested (.inl .tahsini)]) == .unsettled
#guard both.check .haram (.effects [attested (.inl .haji)] [attested (.inl .nafs)]) == .coheres
#guard !both.restsOnStipulation (.effects [attested (.inl .haji)] [attested (.inl .nafs)])
#guard both.check .haram (.effects [attested (.inl .haji), attested (.inr a)] [attested (.inl .nafs)]) == .unsettled

/-! ## Declarations that are refused -/

def obj (n : String) : Declared := ⟨n, .haji, .stipulated "test"⟩
def pair (i j : Nat) : Nat × Nat × Basis := (i, j, .stipulated "test")

#guard Declaration.lawful ⟨[obj "x", obj "y", obj "z"], [pair 0 1, pair 1 2, pair 0 2]⟩
-- A cycle; an objective before itself; a transitive pair left unwritten.
#guard !Declaration.lawful ⟨[obj "x", obj "y"], [pair 0 1, pair 1 0]⟩
#guard !Declaration.lawful ⟨[obj "x"], [pair 0 0]⟩
#guard !Declaration.lawful ⟨[obj "x", obj "y", obj "z"], [pair 0 1, pair 1 2]⟩
-- A repeated name; a pair outside the list.
#guard !Declaration.lawful ⟨[obj "x", obj "x"], []⟩
#guard !Declaration.lawful ⟨[obj "x"], [pair 0 1]⟩
-- No basis: for an objective, cited or stipulated, or for a pair.
#guard !Declaration.lawful ⟨[⟨"x", .haji, .stipulated " "⟩], []⟩
#guard !Declaration.lawful ⟨[⟨"x", .haji, .sourced ""⟩], []⟩
#guard !Declaration.lawful ⟨[obj "x", obj "y"], [(0, 1, .sourced "")]⟩

end UsulTest.Objectives
