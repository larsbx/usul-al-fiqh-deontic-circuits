# UsulMathlib.IDAIdentifiability in Plain English

Source: [`formal/lean-mathlib/UsulMathlib/IDAIdentifiability.lean`](../../../formal/lean-mathlib/UsulMathlib/IDAIdentifiability.lean)

This module counts, with Mathlib's cardinalities, the ways to extend some known rulings to every case when a ruling may depend only on a case's features. `Usul.Cat.FactorCount` proves the same count without Mathlib. Its status in the [open-problem register](../../research/ida-open-problems.md) is candidate.

## 1. Basic vocabulary

- **`Extension`**: a ruling on every actual case that depends only on the feature and agrees with the known rulings.
- **`FreeFeature`**: a feature some case has and no known case has. Features no case has are left out.
- **`readFree`**: the ruling an extension gives to each free feature.

## 2. The theorems

| Declaration | Plain English |
| --- | --- |
| `readFree_at` | Any case with the feature gives the same reading, so the choice of representative doesn't matter. |
| `readFree_injective` | Two extensions that agree on the free features are the same. |
| `readFree_surjective` | With consistent known rulings and at least one possible answer, every choice on the free features comes from an extension. |
| `extensionEquiv` | So extensions match choices on the free features one to one. |
| `extension_card` | Their number is (answers) to the power of (free features), both finite. |
| `extension_empty_of_inconsistent`, `extension_card_inconsistent` | Conflicting known rulings leave no extension: the count is zero. |
| `hukmEquiv`, `hukm_card` | There are five rulings. |
| `hukm_extension_card` | With the five rulings the count is 5 to the power of the number of free features. |

## 3. What it does not say

This is mathematical compatibility only. It gives no source or juristic authority to any extension. The Mathlib package stays downstream of the dependency-free kernel.

## In one line

Consistent known rulings leave one free choice for each reachable feature nobody has ruled on, and conflicting ones leave nothing.
