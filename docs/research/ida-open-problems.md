# IDA mathematical open-problem register

Date: 2026-12-02. Baseline: [main c5c4d598](https://github.com/larsbx/usul-al-fiqh-deontic-circuits/commit/c5c4d598e822a29a5b29adf61670e35e8700f22f).
Scope: repository-derived mathematical obligations; no claim of novelty in the wider literature, substantive juristic ruling, or new authority.

The [compiled proof-claim register](../../formal/lean-proof-claims.json) is the evidence boundary. This register is a research backlog, not an enlargement of verified claims. A theorem candidate requires exact-revision kernel replay, axiom audit and applicable independent controls before promotion.

| ID | Open obligation | Existing basis and boundary |
|---|---|---|
| IDA-01 | Identify and count consistent factoring interpretations; characterize structural constraints determining unattested classes | [Factor](../../formal/lean/Usul/Cat/Factor.lean): qiyas_determined, unattested_free. Source fidelity independent. |
| IDA-02 | Classify conservative algebraic extensions and additional operations preserving the five ruling distinctions | [IDA](../../formal/lean/Usul/IDA.lean): distributive lattice, involution, non-Boolean carrier. Do not equate unknown with mubah. |
| IDA-03 | Coarsest sufficient context for selected evaluators, computable dependency representation, transport stability | [Guarded context](ida-guarded-context-preservation.md): fiber constancy; native omission erasure countermodel. Full admitted snapshot instantiation remains open. |
| IDA-04 | Descent and obstruction for proof/evidence-bearing local sections | [Sheaf](../../formal/lean/Usul/Cat/Sheaf.lean): ordinary section gluing, uniqueness and obstruction. Higher/cohomological obstructions are a question, not a result. |
| IDA-05 | Completeness, countermodels and proof search for consistent signed-atom/conjunction fragment | [Semantics](../../formal/lean/Usul/Typing/IDASemantics.lean): soundness, opposing premises incompatible; vacuous entailment needs explicit treatment. |
| IDA-06 | Relate grounded/preferred acceptance and reconciliation; characterize confluence and graph-completeness assumptions | [FiniteGrounded](../../formal/lean/Usul/FiniteGrounded.lean), [Tarjih](../../formal/lean/Usul/Tarjih.lean). No unconditional skeptical/grounded equality. |
| IDA-07 | Necessary/sufficient observation conditions; bridge omission and predicate histories | [EventBridge](../../formal/lean/Usul/Typing/IDAOmissionEventBridge.lean): checkpoint-relative correspondence and conditional adequacy. External capture not established. |
| IDA-08 | Compositional delegation, concurrent execution, revocation and liveness | [Agency](../../formal/lean/Usul/Agency.lean): modeled arbitrary-history safety. Concurrent durable execution distinct. |
| IDA-09 | Conservative translations between indexed interpretation institutions | [Institution](../../formal/lean/Usul/Cat/Institution.lean): entailment transport and reflection under model surjectivity. No automatic cross-profile arrows. |
| IDA-10 | Evidence-relative semantic adequacy and impossibility boundaries | [Context manuscript](ida-context-theory-manuscript.md): conditional receipt soundness and fixed-receipt varying-history countermodel. Actual-history membership independent. |

## First proof packages

### IDA-01: simultaneous freedom and unique identification

Candidate declarations in Factor.lean: unattested_assignment and extensions_unique_iff_attested. The former extends an arbitrary function on unattested features; the latter requires a consistent known list and two distinct answer values. Every reachable class must be attested for unique interpretation. Duplicate cases in the same feature class are not independent degrees of freedom.

For finite reachable feature set R and attested subset A, consistent labels fix one answer per member of A. Restriction to R minus A gives a bijection between factoring extensions on the reachable domain and functions from R minus A to the answer carrier. For the five-element carrier the count is 5^(|R minus A|). The downstream Mathlib candidate now implements the restriction bijection and finite count, including the actual Hukm specialization and inconsistent-label emptiness; exact-head compiled replay is still required.

Independent finite enumeration (in this development session): 216 consistent partial assignments of five values over all subsets of three feature classes, 1,000 matching total-function incidences, and 20 conflicting duplicate-label controls. All matched the expected count or rejection. This is finite evidence, not kernel replay.

### IDA-03: common sufficient view

Candidate declarations family_view_criterion and family_view_universal in UsulTest/IDAGuardedContext.lean. A view contains exact scope and all answers for a selected family; every sufficient projection factors uniquely from its reachable image to this view. This is the coarsest information partition up to equivalence, not a smallest serialized representation. The actual authenticated/admitted domain, evaluator dependency closure, authority and history changes remain open.

### Next obligations

1. Replay candidate declarations and audit their compiled axioms. Add fixed typed contracts and finite counting/bijection controls.
2. Verify the new finite-count candidate with explicit free reachable feature subtype and inconsistent-case zero count. Duplicate, unreachable, empty and singleton controls are implemented.
3. Instantiate the family view on the native context and omission evaluators; then address the full admitted snapshot subtype and revalidation. Add counterexamples for hidden dependencies, stale authority and changed evaluator versions.
4. Establish consistent-fragment completeness and a countermodel-producing decision procedure; separate contradictory premise sets.
5. Relate the two history types and prove evidence-relative adequacy under explicit semantic assumptions.

Structural, computational, semantic, and evidential preservation are separate claims. Never promote an interpretation, report, source, or authority merely because a proof about its encoding succeeds.

## Verification status

The baseline hosted formalization, fixture, roadmap and semantic-evidence workflows succeeded. New candidate proofs have not been compiled locally (Lean unavailable). No new claim is inserted into the verified proof-claim register prior to exact-head replay. No sources, rulings, or admission policies are changed.

### 2026-12-02 follow-up

The original candidate head efc3df7 failed the [core Lean job](https://github.com/larsbx/usul-al-fiqh-deontic-circuits/actions/runs/46950201283/job/143708972868) at two over-broad simplification calls and an unsupported tactic, and the roadmap gate reported a missing roadmap edit. The follow-up replaces those simplifications with exact conditional rewrites, uses case analysis, and updates the roadmap. [IDAIdentifiability.lean](../../formal/lean-mathlib/UsulMathlib/IDAIdentifiability.lean) introduces readFree_at, readFree_injective, readFree_surjective, extensionEquiv, extension_card, extension_empty_of_inconsistent, extension_card_inconsistent, and hukm_extension_card. The independent control script enumerates actual case functions and tests the restriction bijection, including 216 partial assignments, 1,000 incidences, 20 conflicts and seven edge controls. Local execution of equivalent Python controls passed. No new Lean theorem is certified until compiled at the new revision. The original proof-claim register remains unchanged.

### 2026-12-02: merged counting reconciliation and constrained identification

Baseline main 6df5be0 contains PRs #179 and #180. The downstream Mathlib bridge now aliases the core types and adapts its Bijection to Equiv. The core needs no Inhabited answer assumption. The Mathlib theorem now includes a candidate exact agreement of its forward map with the core and numerical cardinality for a supplied finite index. The plain-English gate's two missing companions, incorrect Mathlib heading/source and missing index entry are addressed.

New candidate [FactorDual.lean](../../formal/lean/Usul/Cat/FactorDual.lean) treats a supplied orbit presentation Sum (P × Bool) S. Each fixed point must be mubah by the actual Hukm involution theorem. Normalize endpoint labels to their paired representative. If fixed labels and normalized labels are consistent, the constrained space bijects to the unrestricted representative extension space. With u wholly unattested pairs, an exact Fin (5^u) index follows from FactorCount. Otherwise the constrained space has a Fin 0 index. A fixed point has one allowed value regardless of whether it is attested. Unlike unrestricted counting, one attested endpoint determines its partner. This does not prove actual act/omission semantic correspondence.

Independent JS enumeration reproduced all 8,035 partial labelings over five orbit shapes (1 + 6 + 36 + 216 + 7,776); the largest shape has 512 compatible partials and 800 matching extension incidences. The committed Python reproduction is added to the Mathlib verification workflow. Local Lean is unavailable; main's relevant CI was queued at inspection. No proof-claim promotion.

Next: exact-head replay and fix failures, general involution orbit decomposition, order-constrained extension counts, joint order/duality constraints, and the actual admitted-context instantiation of IDA-03.

### 2026-12-02: joint order/duality extension criterion

[FactorOrder.lean](../../formal/lean/Usul/Cat/FactorOrder.lean) extends the program from cardinalities to exact feasibility. Given a supplied preorder r, finite labeled cases have a monotone extension into Hukm iff every ordered attested pair has ordered labels. The lower-envelope construction gives the least extension. The possible values at a point are exactly those satisfying all predecessor and successor bounds. For a supplied involution tau reversing r, saturate D by adding (tau x, sigma h) for each (x,h). A joint monotone/equivariant interpretation exists iff the saturated labels are order-compatible: necessity follows from equivariance, sufficiency from symmetrizing an ordinary extension via the qualitative median of H(x), sigma(H(tau x)), and mubah. An additional candidate label is attainable iff the augmented saturated list is compatible. This characterizes existence and pointwise identifiability, not the full cardinality of joint constraints. No semantic or juristic validity of r or tau follows.

Independent finite enumeration checked all preorders on labeled sets of sizes 0 through 3 (35), 6,415 order partial labelings, 95,430 order point-value tests, 34 preorder/anti-involution structures, 5,839 joint partial labelings and 86,430 joint point-value tests; all agreed with the criteria. Of the joint labelings 475 had a model. The reproducible Python script is wired into existing CI. Exact-head Lean replay remains pending; no promotion to the verified register.

Next obligations: count constrained models rather than just decide feasibility; develop chain gap counts and general finite order-polynomial recurrence, then combined order/involution counting and admitted-context completeness.

### 2026-12-02: exact constrained cardinality recurrence and chain-gap formula

[IDAConstrainedCount.lean](../../formal/lean-mathlib/UsulMathlib/IDAConstrainedCount.lean) supplies a candidate two-sided branch bijection: a model H on the actual finite domain maps to the pair of its value k at x and the same H with (x,k) appended to the known list. The inverse forgets the added label. Consequently N(D) = sum over k of N((x,k)::D). For a covering inventory, an exact feasibility test permits pruning to zero; a fully covered feasible leaf is unique. The candidate searchCount_exact proof inducts on the remaining inventory and specializes to both order-only and joint order/duality constraints via FactorOrder. Repeated inventory entries and conflicting evidence are covered without multiplicity inflation. Finiteness is explicit to prevent Nat.card's infinite-type zero from being misread as an actual count. The Lean recurrence is noncomputable as written; the separate Python replay executes a corresponding finite algorithm, not extracted Lean code.

**Chain formula (written mathematical derivation, not yet a Lean cardinality theorem).** Index the n chain positions from 0 to n-1 and the ruling chain by 0 through 4 solely for order/counting. Normalize duplicates and reject conflicting labels or descending attested values. Add virtual boundaries (-1,0) and (n,4). For adjacent attested or virtual boundaries (i,a),(j,b), k=j-i-1 vacant positions have b-a+1 allowed ordered values. Their weakly increasing assignments correspond bijectively to nonnegative multiplicities of the allowed values summing to k; stars and bars gives binomial(k+b-a,k). The gaps are independent once endpoints are fixed, giving the product. Without attestations this reduces to binomial(n+4,4). For reversal tau(i)=n-1-i, equivariance forces the second half from the first, an odd central point is mubah, and the last first-half value cannot exceed mubah. Normalize second-half evidence by reversal and sigma, require compatible central evidence, and apply the gap product to the first floor(n/2) positions with upper code 2. Without attestations this gives binomial(floor(n/2)+2,2). Empty domains and duplicate evidence are included. No assertion about actual act orders or omissions follows.

Local Python replay of the new script passed: 35 preorders, 6,415 order counts, 34 order/anti-involution structures, 5,839 joint counts, 9,331 chain partial labelings (each compared for both unconstrained-by-duality and reversal-equivariant monotone models), 102 duplicate/order/conflict controls. The chain formula uses combinatorial enumeration independent of the recursive search. Exact-head Lean verification remains pending; no promotion to the proof-claim register. Next: formally prove the gap product and reversal-half bijections; improve computational complexity by quotienting preorder-equivalent points and branching on dual orbits; then develop minimal determining sets and the authenticated-context quotient.
