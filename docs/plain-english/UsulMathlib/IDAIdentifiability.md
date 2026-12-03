# IDA reachable interpretation counting

Source: [IDAIdentifiability.lean](../../../formal/lean-mathlib/UsulMathlib/IDAIdentifiability.lean).

Candidate, pending exact-head compiled replay. Extension is the subtype of functions on actual cases that factor through the supplied encoder and agree with supplied labels. FreeFeature is the subtype of reachable, unattested feature values. It excludes unused codomain labels.

* readFree_at: choice of representative is immaterial by factorization.
* readFree_injective: agreement on all free features plus known labels fixes the full interpretation.
* readFree_surjective: every assignment on the free reachable features extends, assuming consistent labels and an inhabited answer carrier.
* extensionEquiv: the resulting bijection.
* extension_card: finite cardinality is the answer-carrier size to the power of the free-feature count, with finiteness hypotheses.
* extension_empty_of_inconsistent and extension_card_inconsistent: conflicting labels give an empty extension type and zero count.
* hukm_card and hukm_extension_card: specialize to the actual five-constructor ruling type.

This is mathematical compatibility only, not a source or juristic authorization theorem. The Mathlib package remains downstream of the dependency-free kernel.
