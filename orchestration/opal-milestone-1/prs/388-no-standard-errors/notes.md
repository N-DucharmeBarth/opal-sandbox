# #388: say when a fit has no (valid) standard errors

Fork branch `388-no-standard-errors`, head 7da9955, base `upstream/dev` 59bd47ab.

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

The Hessian test: a current fit check's `metrics$positive_hessian`; else
`sdreport$pdHess = TRUE`; else `opal_check()`'s test on the parameters not
strictly held (only this case computes a Hessian again).

`summary()`/`print()` compute nothing new: beside the fit check's result they
show the stored "Hessian not positive definite" (new field `hessian_not_pd`;
`checks$fit` unchanged) and, as before, the parameters at bounds.

**Found on the way (bug on `dev`):** a failing `sdreport()` stopped
`opal_estimates()` with an R error (`summary(NULL, "fixed")` returns a table)
instead of giving `NA`. Fixed.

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
| for contrast: parameter at a bound, Hessian PD | all finite | 1.00 (0.96-1.03) 0% |

Partly finite values appeared far from convergence (largest gradient 360 or
more) and in one stored fit: npo-swo sexavg O2 (88 of 92 finite, not PD, at
bounds), which the first version of this table had missed. Exactly flat
parameters and the other stored non-PD fits give no finite value.

## Tests

`tests/testthat/test-estimates-no-se.R`: message and blanks for each state, the
bound message with names and table units, both problems together, and following
the advice (map to `NA`, refit) gives finite standard errors. The first version's
quiet guards were each broken on purpose and caught; the blocks changed since
were not broken again.

Expectations changed: only in this PR's own new test file (finite values under a
non-PD Hessian are now `NA`; "quiet at a bound" is now the message). No existing
expectation changed. `test-outputs-by-name.R` now prints one
`opal_estimates_at_bound` message from a model with q held at its bound.

The Hessian-test block mocks `.opal_hessian_pd()`, as
`test-converged-at-bounds.R` does.

## Verification

* Full suite, two parallel parts: 127 files, 17,061 expectations, 0 failures,
  29 skipped.
* `R CMD check` (vignettes not built: the R `quarto` package is not installed
  here): tests OK, 0 errors, 0 warnings, 2 notes, neither from this change.
* Help rebuilt with roxygen. Memory benchmarks not run: no change to building or
  fitting.
