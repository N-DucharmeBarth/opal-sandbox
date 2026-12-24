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
