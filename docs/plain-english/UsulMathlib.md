# UsulMathlib in Plain English

Source: [`formal/lean-mathlib/UsulMathlib.lean`](../../formal/lean-mathlib/UsulMathlib.lean)

The entry point of the Mathlib package. It lives beside the kernel, not inside it, so the kernel and its CI stay free of Mathlib.

## What it imports

- **`UsulMathlib.Hukm`**: the ruling scale and its spans, read as Mathlib orders and intervals.

- **`UsulMathlib.IDAIdentifiability`**: numerical cardinality bridge consuming the core indexing certificates.

- **`UsulMathlib.IDAConstrainedCount`**: exact finite constrained-model branching recurrence, conditional on an exact feasibility predicate and covering inventory.

- **`UsulMathlib.IDAChainCount`**: sorted-word/multiset gap counts and reversal-half bijection candidates.

## In one line

One import that shows the kernel connects to Mathlib at the pinned revision.
