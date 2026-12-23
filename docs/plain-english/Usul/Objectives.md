# Usul.Objectives in Plain English

Source: [`formal/lean/Usul/Objectives.lean`](../../../formal/lean/Usul/Objectives.lean)

A ruling derived from the texts can be checked against the purposes the law serves. This module states those purposes as a declared standard, a **spec**, and audits rulings against it. The audit never issues or changes a ruling: it says whether a ruling fits the spec, and a misfit goes to review.

## 1. Basic vocabulary

- **Objective**: something to be preserved, such as life or wealth, with its rank (ḍarūrī, ḥājī, taḥsīnī).
- **Basis**: why the spec says so, either a cited locus or the author's own stipulation.
- **Spec**: objectives, which is put before which, a stance on istiṣlāḥ, and a basis for each objective and each ordering. Two objectives may be left unordered.
- **Interest**: an objective at stake in an act, with the law's witness to it (attested, cancelled or neither), its certainty and its universality.
- **Annotation**: one reading of an act, either taʿabbudī (no accessible purpose) or a list of interests it secures and harms.
- **Finding**: `coheres`, `tension`, `unsettled` or `outOfScope`. None of these is a ruling. `unsettled` doesn't mean permitted, and `coheres` doesn't mean proved.

## 2. How a ruling is audited

1. Keep only the interests that count: those the spec's stance accepts as proofs under `Usul.Readings.Maqasid.hujja`.
2. The spec favours a side when one of its interests is put before every interest on the other side. Otherwise it favours neither.
3. A demand toward the favoured side coheres. A demand against it is in tension. A mubāḥ ruling is always unsettled, because al-Saʿdī's Q1 doesn't constrain it.

A tension has five possible causes: a wrong annotation, a wrong encoding of the ruling, a missing exception, a wrong spec, or a real conflict. Telling them apart is the reviewer's work.

The taʿabbud scope follows al-Shāṭibī: the default in acts of worship is devotion without regard to purposes, and in customary acts regard to purposes (al-Muwāfaqāt, `src:openiti-muwafaqat-shamela11435/v02:p513`).

## 3. Fuzzy readings

What an act serves is a judgement of meaning, and it stays outside the proofs. Doubt is stated as a list of admissible annotations, with no scores. A disputed point of doctrine is a list of specs. A finding stands only if every combination gives it.

## 4. The theorems

| Theorem | Plain English |
| --- | --- |
| `ilgha_never_counts` | An interest the law has cancelled never counts, whatever the spec. |
| `itibar_counts` | An attested interest always counts. |
| `outweighs_iff` | One side outweighs the other when one of its interests is put before all of the other's. |
| `outweighs_asymm` | The two sides can't outweigh each other. |
| `favours_fil`, `favours_tark`, `favours_ne_takhyir` | When the spec favours doing, when leaving; it never "favours" free choice. |
| `favours_swap` | Leaving an act secures what doing it harms, so the favoured side swaps. |
| `check_omission` | Auditing the omission of an act gives the same finding as auditing the act. |
| `mubah_unconstrained` | A mubāḥ ruling is never in tension, and never confirmed. |
| `tension_refutes_q01` | **Link to Q1.** A ruling in tension breaks al-Saʿdī's Q1 under any weights that agree with the spec. |
| `common_eq_iff` | The common finding is a given one exactly when there are findings and all are that one. |
| `audit_eq_iff` | A finding stands ⟺ there is something to audit and every spec and annotation gives it. |
| `audit_antitone` | Adding doubt never swaps one finding for another. What stood under more doubt stands under less. |
| `sourced_rests_on_sources` | If everything in a spec is cited, no finding is marked as resting on a stipulation. |
| `kawkab_sourced` | Everything in the al-Kawkab spec is cited. |
| `kawkab_is_taqdim` | On one attested interest against another, that spec is exactly the existing order `taqdim`. |
| `extend_counts_inl` | An interest of the original spec counts in the extended one exactly as before. |
| `extend_direction` | **Main guarantee.** User objectives decide a case only when none of the original spec's interests counts in it. |
| `extend_never_flips` | Adding user objectives keeps a settled finding or unsettles it. It never turns fit into misfit, or back. |
| `extend_conservative` | With no user interest in the case, nothing changes. |

## 5. Defining your own objectives

1. Write a `Declaration`: each objective's name, rank and basis, then each pair "this before that" with its own basis.
2. Prove it `lawful`, normally `by decide`. Lean refuses a blank or repeated name, a missing basis, a pair outside the list, an objective before itself, a cycle, or a transitive pair left unwritten.
3. Turn it into a spec with `toSpec`. Use it alone, or add it to a sourced spec with `extend`.

In an extended spec your objectives stand in no order to the original ones, and there is no way here to put them first. `restsOnStipulation` marks a case where a stipulated objective or ordering is in play. It can mark a case that didn't need it, but doesn't miss one that did.

A `sourced` basis is only text to Lean. `pipeline/tests/test_objectives.py` checks that the witness is registered and pinned. Whether the page supports the claim is for review.

## 6. What is a modelling choice

- al-Kawkab orders interests two at a time. Extending this to several (one must be put before all on the other side) is this module's choice, and a cautious one.
- His order among life, mind, lineage and wealth is read from «ف» in his list, not stated as a rule of weighing (roadmap M14, question 3).
- An objective isn't ordered against itself, so a life against a life is unsettled.

## In one line

A ruling is compared with declared, cited purposes; the answer is fit, misfit or undecided, never a new ruling, and a user's own objectives can speak only where the sourced ones are silent, or cast doubt.
