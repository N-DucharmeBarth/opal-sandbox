# #388: say when a fit has no (valid) standard errors

Fork branch `388-no-standard-errors`, head 7f8acb86, rebased onto `upstream/dev` abd9c282
(8b4d69c was on 59bd47ab; the only conflicts were in CONFIG-SPEC).

## The rule (user's decisions of 2026-12-24, relayed by the orchestrator)

When standard errors are asked for (computed or given `sdreport`), every `se`
and `se_method` is `NA`, random effects included, if

1. the Hessian is not positive definite (`opal_estimates_hessian`), or
2. a parameter is held at a bound by the rule behind `at_bound`
   (`opal_estimates_at_bound`), whether or not the Hessian is positive definite.
   Nothing is recalculated with the parameter fixed.

Both problems give both messages. `opal_estimates_no_se`: `sdreport()` failed or
gave no finite value and the Hessian does not fail. Estimates and `at_bound`
stay. Where `at_bound` is `NA`, only the Hessian decides.

The Hessian test: a current fit check's `metrics$positive_hessian`. Without
one, the `sdreport` opal computes is given `opal_check()`'s Hessian
(`hessian.fixed`; exact for fixed effects) and tested by `opal_check()`'s rule
on the parameters not strictly held. A given `sdreport` is judged by its own
`pdHess`, and no Hessian is computed for it (orchestrator's choice after the
exact test of a given `sdreport` blanked the #348 fixtures, which sit at start
values: 8 existing expectations failed at 1d46620).

Gap left: on an unchecked, nearly flat fit a user's own numerical `sdreport`
can show standard errors (the new nearly-flat block pins three such cases); the
help and CONFIG-SPEC say to run `opal_check()`.

Standard errors of good fits change slightly, being from the exact Hessian: new
over old 0.9999 to 1.004 on the quickstart (127 rows).

`summary()`/`print()` compute nothing new: `summary()$failed_on`, printed on a
"Failed on:" line, names every reason a failed fit check stored (`checks$fit`
unchanged).

**Found on the way (bug on `dev`):** a failing `sdreport()` stopped
`opal_estimates()` with an R error (`summary(NULL, "fixed")` returns a table)
instead of giving `NA`. Fixed.

## Gemini review (of 8b4d69c), fixed at 10f6a64

Each was reproduced by a test that failed first; 21 deliberate breaks of the new
and reviewed rules are each caught.

| | Fix |
| --- | --- |
| B1 | `cov.fixed` all 0 (`ignore.parm.uncertainty`): fixed effects `NA`; without a current check opal's own sdreport judges the Hessian |
| B2 | names of fixed and random parameters, fixed values to 1e-8 (was 1e-6 relative on the mean), values not estimated (from `sdreport$env$parameters`) |
| S1, Q3 | advice by model: configuration (record or `cfg`) gives table units and the verb; else engine values and the map |
| S2 | side from the check's record, else the gradient |
| S3 | shared rows named; 17 digits where 10 round to 0 or 1; "a map made with factor()"; no advice about others when there are none |
| S4 | a failing Hessian or an errored check gives `estimates_no_se`, not a numerical Hessian |
| S5 | tests for the six surviving mutations |
| S6, N1-N3 | help; "strictly held" spelled out; one standard error; `.opal_at_fit()` sets `last.par`, `last.par1`, `last.par2` too |
| Q2 | `summary()$failed_on`, printed on its own line: the check line keeps its form, which an existing expectation requires |

Since the rebase (#379), `parameter_values(..., init = <the bound>, estimate =
FALSE)` on `B0` also re-centres its default prior (it says so): the objective
differs by a constant (0.011 in the test), estimates and standard errors of the
others do not. The new test compares estimates, not objectives.

## Short of the optimum (Q1, the user's decision of 2026-12-24)

No `se` when the largest Newton step over the parameters not held, each over its
standard error, is more than 0.1, or a parameter is outside its bounds
(`opal_estimates_not_optimum`). `study/distance.R` and `distance-results.txt`:

| distance | points | SE over SE at the optimum |
| --- | --- | --- |
| <= 0.001 (every default and stored fit) | 45 | 1.00 |
| 0.001 - 0.03 | 4 | 0.99 - 1.01 |
| 0.03 - 0.1 (kept) | 9 | 0.82 - 1.26 (the 319-parameter io_yft fit; others 0.95 - 1.15) |
| 0.1 - 0.3 | 10 | 0.62 - 4.9 |
| 0.3 - 1 | 10 | 0.61 - 1.76 |
| > 1 | 9 | 0.30 - 13 |

The threshold is `.opal_estimates_max_distance`. 0.01 would hold the error to
about 1% and lose no finished fit studied; put to the orchestrator.

Fixtures: `spec348_sdreport()` now stands in for a finished fit (its gradient is
0 except at a bound). With the true gradient of the configured start 7
expectations of #348's tests were blanked; no expectation was edited, and one
new test gives the stand-in its true gradient.

## Second review (of 10f6a64c)

The render workflow's commit (README) was dropped by the force-push. No refit is
advised when no fixed effect would be left; deviations are named by `years` and
`step_in_year`, other vector elements by `index`; the verb advice says to repeat
`opal_update()` changes (the set-up record holds no map, so a changed model
cannot be told reliably); random-effect SEs of an `ignore.parm.uncertainty`
sdreport are kept and said to be conditional (orchestrator's ruling, the user
may choose otherwise); a failing Hessian is named and held parameters still
reported; no "run opal_check()" after an errored check; tests for the three
untested `failed_on` reasons and the printed bound.

## Third review (of 17ff2ab1)

The advice now passes `control = list(iter.max = 1000, eval.max = 2000)`;
conditional random-effect standard errors have their own class,
`opal_estimates_conditional_se`; CONFIG-SPEC's table follows the code; the
tests take the limit from `.opal_estimates_max_distance`.

## The user's decision (2026-12-24): 0.01 with an option

On `tmp-388-limit-001`: `opal_estimates(max_distance = 0.01)`, a warning beyond
it (`opal_estimates_distance_override`), and a sentence for fits that passed
`opal_check()`. The help's usage shows the default as
`.opal_estimates_max_distance`, so that the constant stays its only place.

## Changing the threshold

One constant, `.opal_estimates_max_distance` (`R/opal-estimates.R`; the tests
read it), and the texts that quote the number:

* the `opal_estimates()` roxygen block ("more than 0.1 of that parameter's
  standard error") and `man/opal_estimates.Rd`, rebuilt from it;
* `dev/CONFIG-SPEC.md` 5.12a, "Short of the optimum";
* `pr-draft.md`, the `opal_estimates_not_optimum` bullet (and its "at most
  0.0004" for default and stored fits, which holds at 0.01);
* this file, "Short of the optimum".

Random effects (`study/random-tolerance.R`, opakapaka, `rdev_y`): stopped at 20
iterations the distance is 0.15; `newton_steps = 5` with the printed control
gives 0.00014 (with the fit's own control, 0.033). Finished fits sit near
0.00012 whatever the inner tolerance (default to 1e-12).

## Limit 0.01, prepared (`tmp-388-limit-001` on the fork, ee138bc7; `pr-draft-001.md`)

Full suite 17,669 expectations, 0 failed; no example computes standard errors, no article calls `opal_estimates()`, no bundled or stored fit is above 0.0004. `test-outputs-by-name.R`, "standard errors are at the fit's estimates ...", would have passed comparing `NA` with `NA` (both cases blanked after 2 iterations); on that branch it runs 4 and expects finite `se` (fails when the Hessian is taken at the better point). No other test compares `se` from two fits that could both be `NA`.

Random effects at 0.01 (`study/random-0.01.R`, opakapaka, `rdev_y`): fits blanked when stopped early (distance 0.15) come to 0.00014 with the printed advice, all 127 `se` finite.
With the initial F of fishery 1 also estimated (`se` 2.06): blanked stops (not positive definite; 0.22) come to 0.0001, all 128 finite; the finished fit is at 0.0002.

## Which fits lose their standard errors

| Fit | on `dev` (finite fixed SE) | now | why | passes `opal_check()` |
| --- | --- | --- | --- | --- |
| npo-bsh O1 | 64 of 64 | all `NA` | `log_B0` at a bound | no |
| swpo-alb O1 | 69 of 69 | all `NA` | `log_B0` at a bound | no |
| npo-swo sexavg O2 | 88 of 92 | all `NA` | not PD, and at bounds | no |
| npo-swo O2 | 0 of 92 | all `NA` | not PD, and at bounds | no |
| npo-bsh O2 | 0 of 108 | all `NA` | not PD | no |
| epo-bet O2 | 0 of 262 | all `NA` | not PD | no |
| `opal_baseline`, refitted with its bounds | all finite | all 294 `NA` | 3 `par_sel` at bounds | no |

Keep them: `opaka_quickstart_fit.rds`, `assessment_example.rds`,
`io_yft_age_sf_fit.rds`, the IO yellowfin article optima (part 1 multinomial and
Dirichlet-multinomial, refined), swpo-alb O1-mid, npo-swo O1, O2b, D and the
two "no" runs (both variants; D of the two-sex model has its single `NA` as
before), epo-bet O1. No opal article and no sandbox article calls
`opal_estimates()`, so none changes. **No fit that passes `opal_check()` was
blanked among these**, but by the rule a converged-at-bounds fit, which passes,
is. The #320 tables made with `replication/named-outputs.R` would show `NA` for
the blanked fits if rerun.

## Parameters at a bound: what the full Hessian's values were

SE `dev` reports at the bound (whole Hessian) over SE with the held parameter
fixed there (free block at the same point; one refit with `log_h` fixed
reproduces the free block, ratio 1.000). Quickstart with `log_h`, `log_k`,
`log_L2` also estimated, 129 free parameters, held 1 or 3 SE from the optimum
(`study/bound.R`). M is data in opal and was not tested.

| held (gradient) | median | max (where) | n > 1.5 | B0 | q |
| --- | --- | --- | --- | --- | --- |
| `log_B0` 1, 3 SE (9, 14) | 1.00 | 1.32, 2.06 (`log_h`) | 0, 1 | - | 1.00 |
| `log_h` 1 SE (5) | 1.00 | 1.40 (`log_B0`) | 0 | 1.40 | 1.00 |
| `log_k` 1, 3 SE (51, 129) | 1.00 | 1.18, 1.39 (a deviation) | 0 | 1.02, 1.05 | 1.00 |
| `log_L2` 1, 3 SE (259, 835) | 1.00 | 1.08 (`log_k`) | 0 | 1.07 | 1.00 |
| `par_sel[1]` 1, 3 SE (121, 418) | 1.00 | 1.14, 1.05 | 0 | 1.04, 1.05 | 1.00 |
| `par_sel[2]` 1, 3 SE (10, 17) | 1.00 | 1.19, 1.00 | 0 | 1.00 | 1.00 |
| `par_sel[4]` 1, 3 SE (2, 3) | 1.00 | 1.18, 2.06 (`par_sel[5]`) | 0, 1 | 1.00 | 1.00 |
| `log_cpue_q` 1, 3 SE (84, 253) | 1.00 | 1.00 | 0 | 1.00 | - |

Too large, not wildly: at most about 2 times, for parameters correlated with the
held one (largest |correlation| among those tried 0.72). An earlier row in this
file's first version (ratio 0.96-1.03) compared with the free optimum and is
withdrawn. `par_sel[2]` at 3 SE has a full Hessian that is not positive definite
and a free block that is.

## How often invalid values were shown as normal ones (Hessian not PD)

"Ratio" is a finite standard error at the state over the same one at the proper
optimum. "Pushed off" adds `sd * N(0,1)` to the stored estimates (seed 1).

| State (Hessian not PD) | finite fixed SE | ratio: median (range); share > 1.5x off |
| --- | --- | --- |
| quickstart, `nlminb` stopped at 1 / 3 / 5 | 117, 100, 94 of 127 | 0.86 (0.35-3.0) 41%; 0.93 (0.26-2.6) 26%; 0.96 (0.08-3.5) 24% |
| quickstart random `rdev_y`, stopped at 1 / 3 / 10 | 49, 50, 51 of 52 (random 75/75) | 0.87 (0.50-9.9) 31%; 0.88 (0.52-2.4) 28%; 1.02 (0.23-1.4) 2% |
| npo-swo O1 pushed off (0.1) | 40 of 66 | 1.01 (0.24-5.3) 25% |
| npo-bsh O1 pushed off (0.5) | 58 of 64 | 0.99 (0.34-2.3) 17% |
| swpo-alb O1 pushed off (0.5) | 65 of 69 | 1.02 (0.50-3.9) 14% |
| epo-bet O1 pushed off (0.02 / 0.1) | 189, 143 of 214 | 0.93 (0.15-10) 12%; 0.66 (0.22-2.7) 62% |
| exactly flat parameter, quickstart without the selectivity prior (8 states) | 0 of 128 | - |
| stored non-PD fits: epo-bet O2 (the issue's), npo-bsh O2, npo-swo O2 (4 at bounds) | 0 of 262, 108, 92 | - |

Partly finite values appeared far from convergence (largest gradient 360 or
more) and in one stored fit: npo-swo sexavg O2 (88 of 92 finite, not PD, at
bounds), which the first version of this table had missed. Exactly flat
parameters and the other stored non-PD fits give no finite value.

## Tests

`tests/testthat/test-estimates-no-se.R` (24 blocks, 157 expectations) and
`test-estimates-no-se-advice.R` (18, 65), helpers in `helper-no-se.R`: message
and blanks for each state, the bound message with names and table units,
several parameters at bounds, both problems together, the printed advice run by
both routes (scalar, `par_sel` element, mirrored slot), given against computed
`sdreport`, `hessian.fixed` reaching `sdreport()`, one Hessian, a stale check,
near a bound. Deliberate breaks of the first version's quiet guards and of the
stale-check, single-Hessian and near-bound rules were caught.

One existing test changed: `test-outputs-by-name.R` ("standard errors are at the
fit's estimates...") now passes `hessian.fixed` to its reference `sdreport()`,
whose numerical Hessian is 1.7e-6 (relative) from the exact one; expectation and
tolerance unchanged. That file also prints one `opal_estimates_at_bound` message
from a model with q held at its bound.

The Hessian-test block mocks `.opal_hessian_pd()`, as
`test-converged-at-bounds.R` does.

## Verification

* Full suite, two parallel parts: 141 files, 17,617 expectations, 0 failures,
  29 skipped.
* `R CMD check` (vignettes not built: the R `quarto` package is not installed
  here): tests OK, 0 errors, 0 warnings, 2 notes, neither from this change.
* Help rebuilt with roxygen. Memory benchmarks not run: no change to building or
  fitting.
