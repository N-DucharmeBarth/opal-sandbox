# Review: opal #388, no standard errors when they are not valid

Branch `388-no-standard-errors` at `72b77ce`, base `upstream/dev` 59bd47ab. Report only; nothing was changed on the branch.

**Verdict: no-go until findings 1 and 2 are fixed.** Both are small. Everything else asked for holds.

## Findings

### 1. Must fix: an unchecked fit can still show standard errors where `opal_check()` says "not positive definite"

`R/opal-estimates.R`, `.opal_estimates_hessian_pd()`, the line `if (isTRUE(sdreport$pdHess)) return(TRUE)`.

`RTMB::sdreport()` works on a numerical Hessian (`optimHess()`), `opal_check()` on the exact one (`obj$he()`). For a nearly flat fit the two can fall on different sides of zero. Of 22 cases tried (11 sets of free parameters in the test file's small model, each at the fit and slightly off it), 3 disagree, all at a converged fit:

| Free besides `log_B0` | Smallest eigenvalue (exact) | `opal_check()` | `sdreport` `pdHess` | Finite SEs, unchecked | after `opal_check()` |
| --- | --- | --- | --- | --- | --- |
| `log_cpue_q`, `log_cpue_omega` | -1.2e-11 | not PD | TRUE | 3 of 3 (7.5e4 for `log_B0`) | 0 |
| `log_k`, `log_L2` | -9.4e-10 | not PD | TRUE | 3 of 3 | 0 |
| `cpue_creep`, `log_cpue_q` | -1.3e-13 | not PD | TRUE | 3 of 3 | 0 |

So the same fit gives standard errors or none depending on whether it was checked, with no message in the first case. That is against the decision, and the statement that the test is `opal_check()`'s (help, CONFIG-SPEC, PR text) is not true there.

Suggested fix, one line in `.opal_estimates_sdreport()`: give `sdreport()` the Hessian `opal_check()` uses, `hessian.fixed = .opal_fit_hessian(obj, fit$fit$opt$par)`. In all 22 cases `pdHess` then equals `opal_check()`'s answer. It replaces the numerical Hessian, so there is still only one (quickstart, 127 parameters: 0.11 s against 0.16 s). The PR's test file passes with it. Standard errors of good fits move slightly (quickstart: ratio 0.9999 to 1.004; small model: 1e-6), so say so in the PR.

A **given** `sdreport` of an unchecked fit has the same gap (3 of 3 shown in all three rows). Either compute the exact Hessian once in that case, or say in the help that its own `pdHess` is trusted. The help lists the order but also says "the test is that of `opal_check()`".

Add one of these fits as a test. Reproduce: `study/review/E.R`, `B2.R`.

### 2. Must fix: the advice in the bound message does not work when followed literally

`R/opal-estimates.R`, `.opal_estimates_bound_text()`; the same words are in the help and CONFIG-SPEC. Tried on the configured spec-348 model, 28 free parameters (`study/review/D.R`).

* **Map route: an error.** `opal_update(fit, parameters = , map = )` with the parameter mapped to `NA` stops with `opal_bounds_layout` ("28 lower and 28 upper values but the model has 27 estimated parameters") in every case where the bounds had been supplied, which is the usual reason a parameter is held. With `bounds = NULL`, or the bounds given again without that parameter, it works. The PR's own test gives the bounds again, so it does not show this. The message should say to take the parameter out of `bounds` too.
* **Verb route: silently another value.** `parameter_values(..., estimate = FALSE)` as printed, without `init`, fixes the parameter at its **configured start value**, not at the bound. The refit then gives finite standard errors and no message, but for a different model. Print `parameter_values(..., init = <the bound>, estimate = FALSE)`.

With `init` set to the value the message prints, the verb route works in every case tried: B0 (three bounds, one of which rounds to just outside the bound), a vector `q`, one `par_sel` element (l50), an l50 shared by mirrored fleets, and three parameters at once. All remaining standard errors are finite and there is no message.

### 3. Should fix: rules no test covers

23 deliberate breaks against `test-estimates-no-se.R` (12 tests, 63 expectations, 5 s). 13 are caught, including every main rule: blanking for each problem, random effects blanked, all and not only the held one blanked, the stored check used, the free block, `sdreport = FALSE` quiet, a single `NA` quiet, bound side, units and label. The other ten are not caught:

* **No second Hessian for an ordinary fit** (`b3`: remove the `pdHess` shortcut). The cost promise has no test.
* **A stale check is not used** (`b2`: drop `.opal_validation_current()`).
* **Near a bound is not at it** (`e1`: count anything within 1 of a bound as held). The decision depends on this rule.
* Message text: several parameters (`c4`), "first five, and k more" (`c5`), the wording when the Hessian fails too (`c6`).
* `estimates_no_se` not repeated beside the other two (`d4`, `d5`); the result when the Hessian cannot be computed (`b7`); held or active parameters left out of the Hessian test (`b6`).

The first three deserve a test each; the rest are optional. The notes say the blocks changed last "were not broken again"; this run now covers them.

### 4. Nits

* A fit whose stored check says "not positive definite" and whose `sdreport()` fails gets only `estimates_no_se`. CONFIG-SPEC says that message is not repeated where `estimates_hessian` gives the reason; here the reason is known but not given. All values are `NA` either way.
* Help: "`se` ... `NA` when it cannot be computed" is fine, but "given the fixed value" holds only after finding 2.
* `notes.md`, second table, last row: "1.00 (0.96-1.03)" is the figure the section above it withdraws. Remove it.
* `pr-draft.md`: `devtools::check()` is unticked although the notes report `R CMD check` with no errors or warnings. Say which was run.
* PR text: add the effect of finding 1's fix on good fits, if taken.

## What was checked

**1. Ways in** (`study/review/A.R`): as decided for a computed and a given `sdreport`, `sdreport = FALSE` (quiet), a failing `sdreport()`, random effects (fixed and random rows, good and at a bound), a fit without a stored check, a stale check, a fit that passes `opal_check()` as converged at bounds (blanked, message), and a parameter 1e-3 from its bound (kept, quiet). The bundled `opaka_quickstart_fit.rds` keeps 127 of 127 and `assessment_example.rds` 3 of 3, both quiet. The single `NA` in a good fit is covered by the PR's test, which catches break `d3`; I did not repeat it separately. Not tested: a model with random effects only (my example could not be fitted).

A parameter inside the bound tolerance whose gradient is only rounding (-1e-14) counts as held and blanks everything. `opal_check()` lists it too, so this is the rule as decided.

**2. Advice:** finding 2. **3. Agreement with `opal_check()`:** finding 1; the other 19 cases agree.

**4. Other places that use the Hessian or standard errors.** Listed only, not changed; found by searching `R/`, `vignettes/` and `dev/vignettes/`, not by running them:

| Place | Can an invalid one still be used or shown? |
| --- | --- |
| `project_dynamics()`, `R/projections.R` about 100-160 (also on `main`) | **Yes.** Draws come from the inverse of the whole Hessian with no test for a held parameter. A Hessian that is not PD generally stops in `chol()` |
| `get_cor_pairs()`, `R/utils.R` about 310-340 | **Yes.** Correlations from `solve(H)`, no test |
| Raw `RTMB::sdreport()` in `dev/vignettes/`: `opakapaka.qmd` 558, 796; `projections.qmd` 351-355; `projections_opakapaka.qmd` 238-242 | **Yes**, shown without a test |
| `opal_bias_adjust()`, `methot_taylor_ramp()`, `R/bias-adjustment.R` (`dev`) | No for a Hessian that is not PD (error). With a parameter at a bound it uses the others' values with that one fixed: valid, but a different rule from this PR. I found no such function on `main` |
| `summary()`, `print()`, plots, `opal_compare()`, `check_estimability()` | No standard errors shown |

I found no profile code that uses standard errors.

**5. Tests:** no existing test file is changed; the only test change is the new file. Breaks: finding 3.

**6. Cost:** counted. No extra Hessian for a good fit (small model, random effects, quickstart), for a parameter at a bound with a PD Hessian, or for a checked fit; one for an unchecked fit whose `pdHess` is `FALSE`.

**7. Texts:** plain, and they match the code apart from findings 1, 2 and 4. The PR's "2 to 62%", "up to 10 times" and "88 of 92" match the tables in the notes; I did not rerun those studies.

Not repeated: the full suite and `R CMD check`.

## Scripts

`study/review/`: `pre.R` (set-up; expects opal 72b77ce installed in `/tmp/l3` and its source in `/home/user/opal`), `A.R` (ways in), `C.R` and `D.R` (configured fit, advice), `E.R`, `B2.R` and `G.R` (agreement, proposed fix), `breaks388.R` and `run388.R` (breaks). Paths are those of the review container.

# Fix check: `1d46620` (with `7da9955`)

**Verdict: go for the code.** Before the PR is opened, bring `pr-draft.md` and `notes.md` up to `1d46620` (item 1); at the time of this check they described `7da9955`. The verdict also assumes that the full suite and `R CMD check`, which the worker was running, pass; I did not run them.

| Asked | Result |
| --- | --- |
| 1. The 22 nearly flat cases | `opal_estimates()` agrees with `opal_check()` in all 22, for an unchecked and a checked fit, computed and given `sdreport`, with the same messages |
| One Hessian for an ordinary fit | Yes: one for a computed or a given `sdreport`; none for a checked fit given its `sdreport` |
| Standard errors of good fits, new over old | small model and spec-348 (28 parameters) within 3e-6 of 1; random effects model the same; quickstart (127) 0.9999 to 1.0036. Estimates identical, no new `NA` |
| 2. The advice as printed, both routes | B0, a `par_sel` element, a mirrored slot and three parameters at once: all remaining standard errors finite, no message, the objective within 4e-10 of the fit at the bound, and the two routes agree. Also with bounds whose printed digits fall just outside the lower and the upper bound |
| 3. The three missed breaks | All caught: a second Hessian, a stale check, near a bound |
| 4. The `summary()` line | Right for a failed, an unchecked, a stale and a converged-at-bounds check; no Hessian computed |
| 5. Help, CONFIG-SPEC | True and plain. The stored "not positive definite" is now also said when `sdreport()` fails |

`test-estimates-no-se.R`: 22 tests, 131 expectations, no failures, about 15 s with four running at once (5 s before).

## Left over

1. **Before opening:** `pr-draft.md` and `notes.md`. The PR text should say that standard errors of good fits also change slightly, because they now come from the exact Hessian (quickstart: ratio 0.9999 to 1.004). The NEWS entry should say it too, and "No fitted value changes" stays true. In the notes, the description of the Hessian test, the head commit, the withdrawn "1.00 (0.96-1.03)" and "were not broken again" are out of date.
2. Optional: three breaks of the new code pass the tests. `hessian.fixed` not handed to `sdreport()` (`n1`: the values then come from a second, numerical Hessian); the `summary()` line shown from a stale check (`u1`); the positions printed for several parameters (`m5`: no test holds two at once). One expectation each would do; a stale check on `summary(x)$hessian_not_pd` is the cheapest.
3. Nit: the message prints the unit inside the value ("init = 3456.789123 t"), so that piece cannot be pasted as it stands. "3456.789123" has to be taken without the "t".

Scripts: `study/review/B4.R` (22 cases), `D4.R` (advice), `S4.R` (good fits), `breaks4.R` and `run4.R`.
