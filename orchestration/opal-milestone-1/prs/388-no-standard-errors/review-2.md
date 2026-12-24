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
| Converged fits with a flat or nearly flat parameter | 14 sets of parameters, with and without Newton steps: the distance is at most 7e-8, so none is wrongly called short. Those that lose their standard errors do so for the Hessian or a bound, as `opal_check()` says |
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
