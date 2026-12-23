# #336 verb gaps: fix check of round 2

Reviewer session, 2026-12-18. Fork branch `tmp-336-round2-fixes` at 7c45d59
(two commits on a8692ca). Notes at sandbox d40641b.

**Verdict: go.**

| Item | Result |
| --- | --- |
| S1 new row from a fitted row | Fixed. Round-2 case A (`ll` `use = FALSE` multinomial, then `var_adjust = c(survey = 0.5)`) sets up. Mutation (`from <- same[1]`): 1 failing test. |
| S2 component-wide columns inherited | Fixed. Case B: the survey row gets `add_to_comp` 0.001, `n_cap` 50, and setup passes. Mutation (copy `distribution` only): 1 failing test. |
| S3 named vector limits the call (orchestrator's decision) | Fixed. `var_adjust = c(ps = 0.5), use = FALSE` and `..., distribution = "multinomial"` are both `identical()` to the per-target call. Mutation (drop the `only` skip): 1 failing test. |
| N1 effective flag in the bounds and finite-start checks | Fixed. Case E (unused theta at 81031.8) sets up. Mutation (both checks back on `pt$estimate`): 1 failing test. |
| N6 non-numeric or NA elements | Fixed. A list, a character vector or an NA element gives `opal_legacy_argument`, and an integer vector is accepted. Mutation (check disabled): 1 failing test. |
| N3, N5 | `summary(cfg)$n_estimated` is 12, as in `print()`. `log_k_mult = numeric(0)` is accepted. |
| Full suite (`devtools::test()`, `NOT_CRAN=true`, `OPAL_SOURCE_ROOT`) | `FAIL 0 WARN 32 SKIP 11 PASS 12617`, 1120 s. The warnings come from likelihoods-schemes, opal-fit, prep-wf and others; this PR does not touch those files. The skips are environment-gated. |
| R CMD check (`--no-manual --ignore-vignettes`, tests on, `NOT_CRAN`, `OPAL_SOURCE_ROOT`) | Status OK with 2 NOTEs, both outside the diff: the `.renvignore` hidden file, and `head`/`tail` undeclared in `R/composition-schemes.R`. |

The mutations were run on copies of 7c45d59 with `pkgload::load_all()` and
`test-verb-gaps.R` (20 tests, 0 failing unmutated).

## Design-question proposals (notes.md)

* DQ1: do it now. It is one sentence at `@param n_cap` and in the
  `weights()` details: unequal per-fleet caps set up on this engine only for
  `use = FALSE` fleets. It changes no code, and it keeps the PR's headline
  feature from inviting a setup error.
* DQ2: defer, as proposed (stage 11a). Every group is `"all"` until
  partitions exist, so nothing can go wrong now.
* DQ3: defer to stage 1b, as proposed; it is already routed.
