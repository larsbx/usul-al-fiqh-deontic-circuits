# UsulTest.FactorCount in Plain English

Source: [`formal/lean/UsulTest/FactorCount.lean`](../../../formal/lean/UsulTest/FactorCount.lean)

Small worked cases for the count in `Usul.Cat.FactorCount`, chosen at the edges where a count usually goes wrong. The rulings are arbitrary test labels.

| Case | Expected count |
| --- | --- |
| `single`: one of two features has a known ruling | 5: one free feature. Feature values no case has don't add to it. |
| `duplicate`: the same known case listed twice | 5: repetition changes nothing. |
| `conflict`: two cases with one feature, ruled differently | 0 |
| `sameCaseConflict`: one case ruled two ways | 0 |
| `emptyKnown`: no cases at all | 1: the empty ruling. |
| `unitKnown`: nothing known, but only one possible answer | 1 |
| `fullyKnown`: every feature has a known ruling | 1: nothing is left free. |
| `finFunctions 0 0`, `2 0`, `3 5` | 1, 0 and 125. |

The module ends by printing the axioms behind each main declaration.

## In one line

The count ignores repeats and unreachable features, is zero on conflict, and is one when nothing is left to choose.
