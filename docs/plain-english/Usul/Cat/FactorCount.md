# Usul.Cat.FactorCount in Plain English

Source: [`formal/lean/Usul/Cat/FactorCount.lean`](../../../../formal/lean/Usul/Cat/FactorCount.lean)

Some cases have known rulings, and rulings may depend only on chosen features of a case. How many ways are there to rule on every case? If the known rulings are consistent, the answer is exactly *(number of rulings)* to the power of *(number of feature classes with no known ruling)*. If they conflict, it is zero. The module proves this without Mathlib and without assuming a default ruling (IDA-01 in the [open-problem register](../../../research/ida-open-problems.md)).

## 1. Basic vocabulary

- **`e`**: sends each case to its feature. Cases with the same feature must be ruled alike.
- **Known**: a list of cases with their rulings.
- **`Bijection`**: a two-way matching between two types that loses nothing. Matching a type with `Fin n` is how "it has exactly n members" is stated.
- **`Reachable`**: a feature some case actually has. **`Attested`**: a feature some known case has. **`Unattested`**: reachable but not attested.
- **`Extensions`**: rulings on all cases that depend only on the feature and agree with the known list.
- **`ReachableExtensions`**: the same, stated as rulings on reachable features.

## 2. The results

Most are constructions of a matching, not bare statements, so each can be used to translate back and forth.

| Declaration | Plain English |
| --- | --- |
| `symm`, `trans`, `arrow` | Matchings can be reversed, chained, and lifted to functions. |
| `reachableBijection` | Ruling on cases is the same as ruling on reachable features. Features no case has are not counted. |
| `freeBijection` | With consistent known rulings, an extension is the same as a free choice of ruling for each unattested feature. |
| `extensionBijection` | The two above, chained. |
| `inconsistentCount` | If the known rulings conflict, there are no extensions. |
| `finFunctions` | There are mⁿ functions from n things to m things, including 0⁰ = 1. |
| `extensionCount` | **Main result.** With n unattested features and m possible answers there are exactly mⁿ extensions. |
| `hukmIndex` | The five rulings, numbered 0 to 4 for counting only. |
| `hukmExtensionCount` | With the five rulings the count is 5ⁿ. |

## 3. What it does not say

The count is about consistency with the listed rulings. It doesn't say which extension is right, that the features are the relevant ones, or that any source supports them. The numbers in `hukmIndex` carry no order or weight.

## In one line

Every unattested feature class is an independent free choice, so n of them leave exactly 5ⁿ consistent ways to rule, and conflicting known rulings leave none.
