# #336 verb gaps: fix check 3 (scoped)

Reviewer session, 2026-12-18. Fork branch `tmp-336-gemini-fixes` at a8692ca,
one commit on 14b6f9b. NEWS at sandbox 22996b5.

**Verdict: go.**

| Item | Result |
| --- | --- |
| F1 share labels per (quantity, parameter, share) | Fixed. Opakapaka imported with `map$log_lf_tau <- factor(1:3)`, then fleet_3 `use = FALSE`: the `log_lf_tau` map is now `1 2 NA` and `setup_dispersion_unused` fires. This is the same result as the unlabelled form. The F1 test fails under the mutation (`label <- pt$share`): 2 failures. CONFIG-SPEC says "the same label of the same parameter". |
| F2 B4 test with a phase-3 row | Fixed. The scenario gives `setup_phases` "Phase 2: no parameter starts in it". With the mutation (phase checks back on the raw flag), the B4 test fails: 1 failure. |
| (target, group) test | Added. Mutation (key by target only): 1 failure. |
| NEWS (22996b5) | Matches the behaviour: positive catch in the model years, `initial_f = 0`, and single-value recycling. Nit: the `init_from()` entry says "before" twice; it could be merged into one clause. |
| `test-verb-gaps.R` | 98 pass, 7.4 s after load |
| Full suite (`load_all`, `NOT_CRAN=true`, `OPAL_SOURCE_ROOT`) | `FAIL 0 ERR 0 SKIP 11 PASS 12601`. The skips are env-gated (extended, self-test, benchmark, BLAS); with `load_all` the development-setup tests run, so there are fewer skips than under R CMD check. |

R CMD check and the extended article tests are unchanged since fix check 2
(14b6f9b): the commit changes only the body of one helper, a CONFIG-SPEC
sentence and tests, so I did not rerun them.
