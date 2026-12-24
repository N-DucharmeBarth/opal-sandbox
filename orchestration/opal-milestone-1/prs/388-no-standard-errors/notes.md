# #388: say when a fit has no (valid) standard errors

Fork branch `388-no-standard-errors`, head 13f32bb, base `upstream/dev` 59bd47ab.

## What changed

* `opal_estimates()` gives one message when standard errors were asked for and
  cannot be used:
  * `opal_estimates_hessian`: the Hessian is not positive definite, whatever
    number of standard errors is finite;
  * `opal_estimates_no_se`: the Hessian passes, and `sdreport()` failed or
    gave no finite value.
  Two classes, one call gives at most one. Values are unchanged.
* **Found on the way (bug on `dev`):** a failing `sdreport()` did not give `NA`
  standard errors as documented; `summary(NULL, "fixed")` returns a table, and
  `opal_estimates()` stopped with an R error. Fixed.
* The Hessian lines of `opal_check()` moved to `.opal_fit_hessian()` (same code),
  used by both.
* CONFIG-SPEC: two rows after `estimates_argument`, four lines in 5.12a.

## The rule

1. A current fit check: its `metrics$positive_hessian`.
2. Else `sdreport$pdHess = TRUE`: positive definite.
3. Else `opal_check()`'s test (drop parameters strictly held at a bound, then
   `.opal_hessian_pd()`, with its fallback where `chol()` fails). Only this case
   computes a Hessian a second time, and only for a fit without a current check
   (`opal_fit()` checks by default).

`sdreport()` differentiates the gradient numerically (`optimHess()`) and tests
with `chol()`; `opal_check()` uses the exact Hessian for fixed effects. With a
current check, the check's answer wins, so the two can never disagree in what is
reported.

## Parameters at a bound (point 2)

`sdreport()` inverts the whole Hessian, held parameters included. Where that is
positive definite (quickstart with `log_B0` held 0.01 and 0.05 below its
optimum), the free parameters' standard errors are those of the unconstrained
matrix: all finite, ratio to the optimum's 0.96 to 1.03. They are not
conditional on the held value. Where the whole Hessian is not positive definite
but the free block is, `opal_check()` passes and this stays quiet, but the free
parameters' standard errors come from inverting an indefinite matrix and are not
reliable (or `NaN`). Not fixed here (it would change values); no bundled or
case-study fit reached that state. A fix would be `sdreport()` on the free
block: an issue if wanted.

## Random effects (point 3)

The same rule on the fixed-effect (marginal) Hessian, `optimHess()` as in
`opal_check()`. When it is not positive definite the random effects' standard
errors stay finite (75 of 75) and close to the optimum's (none more than 1.5
times off in the states below), because their first term does not use the fixed
block. They are still counted as not valid in the message.

## summary() (point 4)

Nothing added. `print()`/`summary()` of an object whose check found the Hessian
not positive definite shows only `Fit check: failed`, not the reason. The reason
is in `x$validation$fit$metrics$positive_hessian`. The issue asked for the
message in `summary()` too: open point.

## Point 5: blank all standard errors when the Hessian is not positive definite?

Left as `sdreport()` gives them. The switch is one line in
`R/opal-estimates.R`: `.opal_estimates_blank_not_pd <- TRUE` (the message then
says all are `NA`; one test expects finite values and would change).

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

Reading:

* Partly finite standard errors appeared only far from convergence (largest
  gradient 360 or more). The three stored non-PD fits (gradient 0.02 to 1.6) and
  the flat cases give no finite value anyway.
* So blanking would change nothing in the real fits seen, and elsewhere hides
  numbers that are off by more than 1.5 times for 2 to 62% of parameters.
* **Recommendation (proposed, the user's to decide): blank.**
* Not measured: `opal_baseline` at states away from its stored start (positive
  definite there, 294/294; the longer run was stopped), `wcpo_bet`, `io_yft`.
  A saddle close to a converged fit was not found, and may exist.

## Tests

`tests/testthat/test-estimates-no-se.R`, 9 blocks, about 10 s. On `dev`: the
message, failing-`sdreport()`, bound and random-effect blocks fail. The two
purely quiet blocks pass there by nature, so each has a deliberate break that it
catches: message on any `NA`; not guarded by "asked". For the bound block:
`pdHess` only; stored check ignored; held parameters not left out. No existing
expectation changed.

The bound block mocks `.opal_hessian_pd()` to fail on the full Hessian, as
`test-converged-at-bounds.R` does: no small model with a negative curvature in a
strictly held parameter was found.

## Verification

* Full suite, two parallel parts: 127 files, 17,026 expectations, 0 failures,
  29 skipped.
* `R CMD check` (vignettes not built: the R `quarto` package is not installed
  here): tests OK, 0 errors, 0 warnings, 2 notes, neither from this change.
* Help rebuilt with roxygen. Memory benchmarks not run: no change to building or
  fitting.
