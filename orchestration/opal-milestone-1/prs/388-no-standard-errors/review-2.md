# Review 2 of opal #388, pass 1

Branch `388-no-standard-errors`, code at `10f6a64c`, base `upstream/dev` abd9c282. Covers the commits since `8b4d69c` (Gemini's B1, B2, S1-S6, N1-N3, Q2, Q3). Report only; nothing was changed on the branch. Pass 2 (a fit stopped short of its optimum) is not part of this.

**Verdict: no blocking error in the code; drop commit `e3ebd2f3` before the PR is opened (finding 1), and fix findings 2 and 3 with pass 2.** Finding 4 is a choice for the user. Gemini's findings are fixed, apart from the case in finding 2.

## Findings

### 1. Must fix before opening: the branch now removes the credits from the README

The head of the fork branch is not `10f6a64c` but `e3ebd2f3`, "Re-build changed documents", which the fork's own `render-rmarkdown.yaml` added after the push. It changes `README.md` only: it deletes the sentences that credit Darcy Webber's sbt, SS3 and MULTIFAN-CL (added on `dev` by `4d81d230`). Merging the branch as it is would delete them from `dev`.

Cause, already on `dev`: `4d81d230` edited `README.md` but not `README.Rmd`, from which it is rebuilt. So the same thing can happen to any fork branch whose push starts that workflow.

Drop the commit from this branch, and put the credits into `README.Rmd` in a separate small PR.

Check: `git show e3ebd2f3 -- README.md`; `git show upstream/dev:README.Rmd | grep -c Darcy` gives 0.

### 2. Should fix: the advice fails when the only fixed effect is the one held and the model has random effects

`R/opal-estimates.R`, `.opal_estimates_bound_text()`, the condition `all(held) && !length(fit$random)`.

`small_opal_object(random = TRUE)` has one fixed effect, `log_B0`, and two random ones. With `log_B0` held at an upper bound, the message says to map it to `NA` and refit. Done exactly as printed, the model builds and `opal_fit()` then stops with "'d' must be a nonempty numeric (double) vector": it cannot fit a model without a fixed effect. Say so in this case instead of giving the advice. Rare in real models.

Reproduce: `X3.R`.

### 3. Should fix: a model edited after set-up gets advice for the unedited one, with no warning

Same function, `configured <- !is.null(cfg) || !is.null(fit$configuration$setup)`.

`opal_update()` keeps the set-up record when the map, parameters or data are changed. The message then prints only `parameter_values()`, which starts again from the configuration and loses those changes. Example: the spec-348 fit, with both catchabilities fixed at other values through `opal_update(map = , parameters = )`, and B0 held at a bound. Following the message gives a model with 27 estimated parameters where 26 were expected: catchability is estimated again. All standard errors are finite and nothing is said.

Before Q3 the message printed both routes, so the right one was there. Suggested: print the map route when the fit's map (or data) is no longer the one its set-up gives, or add "if you changed the model with opal_update(), repeat that change".

Reproduce: `X6.R edited`.

### 4. For the user to decide: random effects with `ignore.parm.uncertainty = TRUE`

The fixed effects are now `NA`, as asked. The random effects keep their standard errors, with no message, although these leave out the uncertainty of the fixed effects and so are too small. On the quickstart with `rdev_y` random (52 fixed, 75 random) they are 0.89 to 1.00 of the full ones, median 0.98.

The user of `ignore.parm.uncertainty` asked for this, but the rule is that opal gives no standard error that is not valid, and neither the help nor a message says that these are conditional. At least say so in the help and in a message; or blank them. The new test expects silence (`expect_identical(z$seen, character())`).

Reproduce: `X2.R`.

### 5. Test gaps

15 deliberate breaks of the new code; 10 are caught by the two new files and one more by `test-outputs-by-name.R`. Not caught:

* three of the seven reasons in `summary()$failed_on` can be removed: parameters outside their bounds, population not valid, biology or catch checks (`f3`, `f4`, `f5`). The test is called "names every reason";
* the printed bound taken from the estimate instead of the bound (`k9`). The two differ only within the bound tolerance, so this is minor.

The shared-parameter test stops at "the model sets up". I ran it to the end (below): it works.

### 6. Nits

* A single recruitment deviation at a bound: the message names `recruitment_deviation[2002, step 1]` but not that `parameter_values()` needs `years = 2002, step_in_year = 1`. Without them it fixes all 16 deviations, with no error, and leaves 12 rows instead of 27.
* When the Hessian fails, the message says "RTMB::sdreport() failed (...)", which is not what failed.
* When the Hessian fails on an unchecked fit with a parameter at a bound, the bound is not mentioned, because the gradient is only taken from the `sdreport`.
* After a check that ended in an error, the message says to "check the fit with opal_check()", which the user has just done.
* `pr-draft.md`: two over-long lines in the NEWS entry ("`ignore.parm.uncertainty = TRUE` no longer gives 0. Standard errors of good fits...", "No fitted value changes...").

## Each fix, by my own reproductions

| Item | Result |
| --- | --- |
| B1 zeros for fixed effects | Fixed. `NA` for the fixed effects; a bad fit gives `estimates_hessian`, checked or not. Random effects: finding 4 |
| B2 `sdreport` of another fit | Fixed for another value of a parameter that is not estimated (steepness 0.9 against 0.75, same estimates). The names cannot differ on the fit's side: `opal_attach_fit()` refuses |
| B2, true ones accepted | Yes: `RTMB::sdreport(obj)` and with `par.fixed`, `getJointPrecision`, `bias.correct`, `skip.delta.method`, `getReportCovariance = FALSE`, fixed and random models; the three stored fits |
| S1, Q3 table units and one route | Fixed; finding 3 |
| S2 equal bounds | Fixed. Same side as `opal_check()` for `sigma_r` (lower), steepness and B0 (upper) |
| S3 advice as printed | Fixed; finding 2 |
| S4 failing Hessian, errored check | Fixed: `estimates_no_se`, all `NA`, also with a given `sdreport` after an errored check |
| S5, N1-N3, S6 | Done |
| Q2 `failed_on` | Right for a check that passed, no convergence, an indefinite and a singular Hessian, at a bound, and an error |

**Printed values.** For every kind of row of the spec-348 table that could be estimated in the example (B0, steepness, sigma_r, growth, catchability, creep, hyperstability, Dirichlet-multinomial, deviations, logistic and double-normal selectivity, mirrored selectivity), I set both bounds to a value, read the printed `init` and gave it back to `parameter_values()`. All were accepted and set up, and the printed value was within 2e-10 (relative) of the bound. That includes values 1e-11 above their start.

**Shared parameter, followed to the end.** One `length_comp_theta` for three fleets at an upper bound: fixing all three gives 25 of 25 finite standard errors. Fixing only one stops with a clear error.

**A valid fit loses nothing** in the cases run: `opaka_quickstart_fit.rds` 127 of 127, `assessment_example.rds` 3 of 3, `io_yft_age_sf_fit.rds` 319 of 319, with the computed and a given `sdreport`, no message. By design, an unchecked fit loses them if the given `sdreport` says `pdHess = FALSE`; `opal_check()` brings them back.

## Expectations of existing tests

Only `test-outputs-by-name.R` changed: one set-up line, no expectation or tolerance. I ran the old version of that test on the new code: 1 of its 8 expectations fails, as the notes say, because the reference comes from a numerical Hessian. The two new files pass (18 tests, 65 expectations; 24 tests, 157 expectations; about 15 s each with others running).

## Not checked

The full suite and `R CMD check` (not repeated), and the numbers in the notes' study tables.

Scripts: `study/review-2/` (`pre5.R` is the set-up and expects the branch installed in `/tmp/l5`; paths are those of the review container).

# Pass 2: `17ff2ab1`

**Verdict: no-go until finding 1 is fixed** (the text of one message, and a test for it). The distance itself is right in every case I tried, findings 1 to 5 of pass 1 are dealt with, and the changed helper loses no check.

## Findings

### 1. Must fix: the advice to continue the fit does not work for a fit that ran out of iterations

`R/opal-estimates.R`, `.opal_estimates_inform_optimum()`: "Continue the fit, for example with opal_fit(fit, newton_steps = 5)".

`opal_fit()` keeps the fit's own `control` (`.opal_optimise()`, `x$control`), so a fit that stopped at its iteration limit stops at the same limit again. That is the main way to be short of the optimum. Quickstart, 127 parameters:

| Stopped after | Distance | Following the advice as printed | With `control = list(iter.max = 1000, eval.max = 2000)` added |
| --- | --- | --- | --- |
| 10 iterations | 13 | stops after 10 more: largest gradient 258, Hessian not positive definite, all `NA` | converges, passes the check, 127 of 127 |
| 20 | 1.7 | stops after 20 more: largest gradient 5.2, Hessian not positive definite, all `NA` | converges, passes the check, 127 of 127 |
| 40 | 0.086 (kept) | optimum reached by the Newton steps, but the check fails: "the optimiser did not report convergence" | converges, passes |

The fit stopped after 40 iterations gets no message, being within 0.1; it shows that the check fails even where the Newton steps reach the optimum.

Print the `control` too, at least when `fit$fit$opt$convergence` is not 0 or the fit has its own `control`. The new test follows the advice on a fit attached by hand, which has no iteration limit, so it does not see this. Add one with `control = list(iter.max = ...)`.

Reproduce: `Z1.R`, `Y0.R quick`, `Z2.R`.

### 2. Should fix: CONFIG-SPEC's message table is behind the code

Rows `estimates_at_bound` and `estimates_no_se`. Missing are "with the keys shown; repeat the changes you made with opal_update()", the `years` / `step_in_year` / `index` keys, "No fixed effect would be left ...", "the Hessian could not be computed (...)", "opal_check() cannot pass the fit until that error is solved", and the message about random effects with `ignore.parm.uncertainty = TRUE`.

### 3. Nits

* No test fixes the threshold: with 0.45 in place of 0.1 the new file passes (it tries 0.05 and 0.5 standard errors). Once the user has decided the number, one expectation on it is enough.
* The `ignore.parm.uncertainty` message for random effects has the class `opal_estimates_no_se`, although standard errors are given. Someone who catches that class to detect "no standard errors" is misled.
* `pr-draft.md`, "Who is affected": add fits that stopped short of the optimum.
* `notes.md` still describes the field `hessian_not_pd`; it is now `failed_on`.

## The distance

| Case | Result |
| --- | --- |
| Fixed effects, quickstart stopped at 20, 40, 60 iterations | 1.65, 0.0855, 0.0076; computed and given `sdreport` agree to 0.02% |
| Default `opal_fit()`, quickstart | 0.00005, far inside |
| A parameter held at a bound (`log_B0`), the rest short | 0.1885 from the free block directly, computed and given: the formula for a given `sdreport` is right. Both messages appear |
| Random effects (`rdev_y`, 52 fixed and 75 random) | 0.000125, computed and given; standard errors kept. The small model moved off its optimum: both agree |
| Scale | Parameters scaled by up to 100 and 1/100: the same distance to 6 digits. From 1e4 and 1/1e4 the Hessian cannot be inverted: no distance, but `sdreport()` then has no standard error either, so nothing wrong is shown |
| Nearly singular, positive definite (constructed) | A gradient of rounding size (1e-9) gives at most 0.045 down to a curvature of 1e-15; a real gradient of 1e-3 gives more than 100. Behind that no distance can be had, and `opal_check()`'s test fails too |
| Converged fits with a flat or nearly flat parameter | 14 sets of parameters, with and without Newton steps: the distance is at most 4e-7, so none is wrongly called short. Those that lose their standard errors do so for the Hessian or a bound, as `opal_check()` says |
| `ignore.parm.uncertainty = TRUE` on a fit that is short | Reported as short |
| Outside a bound | Only up to the tolerance is possible: `opal_attach_fit()` refuses 1e-7 and more. 5e-9 outside is reported, and following the advice brings it back |

This says that the distance is computed as documented. Whether 0.1 is the right limit is the user's decision; the worker's table shows standard errors 0.82 to 1.26 times the right ones between 0.03 and 0.1.

## The changed stand-in `sdreport`

It weakens no rule. I broke the at-bound rule in three ways and ran the six `test-spec-348-*` files that use the stand-in with the new helper, and again with the old one (and the distance rule switched off, as before):

| Break | New helper | Old helper |
| --- | --- | --- |
| Nothing is ever at a bound | 4 failures in `-bounds` | the same 4 |
| At a bound whatever the gradient's sign | 6 in `-bounds` | the same 6 |
| Any parameter with a gradient counts as held | 6 in `-bounds` | 6 in `-bounds`, 5 in `-estimates`, 1 in `-random` |

So the third is now caught in one file instead of three. Without breaks, all six files pass with both helpers, so no expectation depended on the change. The new test with the true gradient does catch the distance rule being switched off.

## Tests of the new rule

`test-estimates-no-se-optimum.R`: 14 tests, 46 expectations, about 8 s. Of 10 deliberate breaks it catches 9 (rule off, held parameters not left out, for a computed and a given `sdreport`, not divided by the standard error, given `sdreport` ignored, wrong parameter named, outside the bounds ignored, not blanked, a limit of 0.01); the tenth is the first nit. The other two files pass as well (24 tests, 157 expectations; 18 tests, 65).

## Pass 1 findings

1 (README commit): gone. 2, 3 (as a sentence), 4 (kept, with a message, by ruling), 5 and the nits: done. The cause of 1 is still on `dev`: `README.Rmd` has no credits.

Not repeated: the full suite and `R CMD check`. Scripts: `study/review-2/` (`pre6.R`, `Y0.R`, `Z1.R`, `Z2.R`, `breaks6.R`, `run6.R`, `run6o.R`).

# Pass 3: `1bfaf3a7` (`tmp-388-limit-001`)

**Verdict: go.** No finding on what the function returns. Finding 1 is the usage line; the others are small. The findings of pass 2 are dealt with, except that the limit itself is still not pinned (finding 2).

## Findings

### 1. Should fix: `?opal_estimates` shows an internal name

The usage line, `args(opal_estimates)` and an editor's hint all show `max_distance = .opal_estimates_max_distance`. A user cannot look that up: evaluating it gives "object not found".

Best way: write the number in the signature and derive the constant from it. opal already does this for the gradient tolerance (`formals(opal_check)$gradient_tolerance`, `R/bias-adjustment.R`, `R/opal-estimates.R`).

```r
opal_estimates <- function(fit, cfg = NULL, sdreport = NULL, max_distance = 0.01) {
...
.opal_estimates_max_distance <- formals(opal_estimates)$max_distance
```

Tried on a copy: it installs, roxygen writes `opal_estimates(fit, cfg = NULL, sdreport = NULL, max_distance = 0.01)`, the constant is 0.01, and the optimum test file passes except for the one expectation that asks for the internal name (`quote(.opal_estimates_max_distance)`). The number in the prose of the help and in CONFIG-SPEC stays written out, as it is now.

### 2. Nit: the user's number is not pinned

All tests take the limit from the constant, so they pass with 0.005 or 0.045 in its place. With finding 1, change that one expectation to `expect_identical(formals(opal_estimates)$max_distance, 0.01)`: it then guards the decision.

### 3. Nit: two conditions of the option are untested

Behaviour is right in both (table below), but the tests pass without them. One fit that is both held at a bound and short covers both:

* the message must not offer `max_distance` when it would not help (`option`);
* no override warning when nothing is shown (`option &&` before the warning).

### 4. Nit: the printed value depends on two R options

`format(value)` follows `options(OutDec = ",")`, giving `max_distance = 0,05`, which does not run, and `options(digits = 1)`, which can round down to a value that is too small (60 of 200). `format(value, digits = 15, decimal.mark = ".")` avoids both. With R's defaults the value worked for all 3012 distances tried, from 0.01 to 1e8, and is at most 10% above the distance.

### 5. Nit: PR text

The NEWS entry and the description do not name `opal_estimates_conditional_se`, and the description says of `ignore.parm.uncertainty = TRUE` only that fixed effects get `NA`, not that the random effects keep theirs, with a message. NEWS does not name the class of the new warning.

## For information

* **0.01 does not bound the error of a parameter the data say almost nothing about.** In the small test model `log_B0` has a standard error of 35.5 on the log scale. At a distance of 0.0058 `opal_estimates()` gives 50.6 for it (1.42 times) with no message; after 4 iterations, at 0.0037, 1.25 times. The help says "nearly all", which is right, and the worker's figures for larger models agree with it (at 0.01, at most 1.8% of standard errors were more than 10% off). Both values say "not estimated", so I would not change the limit for this.
* **With `rdev_y` random, the quickstart does not pass `opal_check()` after the advice** (largest gradient 0.0017, limit 0.001), but neither does its default `opal_fit()` (0.0011). The advice does bring the standard errors back (127 of 127). Not caused by this PR.

## What was checked

| Case | At 0.01 | With `max_distance = Inf` |
| --- | --- | --- |
| Short (0.05), computed or given `sdreport` | `NA`, names `max_distance = 0.05`, which works | shown, with the warning |
| Short, random effects, computed or given | `NA` | 3 of 3 shown, with the warning |
| Short, random effects, `ignore.parm.uncertainty = TRUE` | `NA` | random effects shown, with the warning and the conditional message |
| Short, fixed effects only, `ignore.parm.uncertainty = TRUE` | `NA` | `NA`, `no_se`, no warning |
| Hessian indefinite, or singular | `NA`, option not named | `NA`, no warning |
| Held at a bound; held and short | `NA`, option not named | `NA`, no warning |
| Outside its bounds | `NA`, option not named | `NA` (the PR's test) |
| Hessian cannot be computed; current check ended in an error; covariance `NaN` | `NA`, option not named | `NA`, no warning |
| `sdreport = FALSE` | | no message, no warning |

* **Values of `max_distance`:** -1, -Inf, `NA`, `NaN`, a vector, an empty vector, text, `TRUE`, a list, `NULL` and a date are refused with `opal_estimates_argument`. 0 is allowed and withholds everything, even at the optimum (it says 3e-13 short). `1L` works.
* **Within 0.01:** no warning, whatever `max_distance` is.
* **The sentence for a passed check** appears only with a current, passed check: not without a check, with a failed one or with a stale one. It is reachable with `opal_check()`'s defaults (`log_B0` moved by 0.5: gradient 0.0003).
* **Positional calls** with up to three arguments behave as before; the new argument is last.
* **The continue advice (pass 2, finding 1):** quickstart stopped after 10, 20 and 40 iterations now converges, passes the check and has 127 of 127 standard errors.
* **`test-outputs-by-name.R`:** the two cases (without and with random effects) now compare finite numbers. When I made `opal_estimates()` take its values at the better point, the test failed, as it should.
* **Tests on this head:** optimum 23 tests, 116 expectations; advice 18, 65; main 24, 157; outputs by name 45, 189; no failure. Of 9 deliberate breaks of the new code 5 are caught: no warning, warning always, value rounded down, argument check, sentence for any check. Not caught: the two limits (finding 2) and the two conditions (finding 3). Letting the option override a parameter at a bound is caught too.
* **Help, CONFIG-SPEC, NEWS and PR text** agree with the code apart from finding 5. CONFIG-SPEC's rows now match the messages.

Not repeated: the full suite and `R CMD check`. Scripts: `study/review-2/` (`pre7.R`, `V1.R` to `V5.R`, `T7.R`).
