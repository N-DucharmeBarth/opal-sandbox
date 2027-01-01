# #303: review of the outputs with standard errors

Head 3e5097aa (fork, `tmp-303-outputs`) against `dev` a04317d4. R 4.6.2. Report only.
**0 blocking, 5 should fix, 6 nits, 3 questions of design.** I read the notes and the draft first, as the
brief asks, so this is not a review blind to the worker's claims.

I found no wrong value, and no standard error from `opal_update()` or `opal_derived()` where the fit is
at a bound, flat, not positive definite or not converged.

## Should fix

**S1. A quantity cannot be asked for in total and by partition in one table.** `R/opal-structure.R:719`:
the key of `outputs` leaves `by_partition` out.

    two <- rbind(tb[6, ], tb[6, ]); two$by_partition <- c(FALSE, TRUE)
    opal_update(fit, outputs = two)
    # `outputs` has 2 rows with the same quantity, target, age_lower and age_upper (first: (numbers, NA, NA, NA)).

The standard error of a total does not follow from those of its parts, and a second `opal_update()`
replaces the stored table. The names in `sdreport()` ("numbers, by partition") already tell the two apart.
Users cannot have two partitions yet (`stage_sex`), so nothing is wrong today, but this PR writes the
rule. Fix: add `by_partition` to the key (code, CONFIG-SPEC 5.11, message).

**S2. The stored Hessian is not protected.** `R/opal-outputs.R:91`. The stored tables and draws have a hash of
their content; the Hessian has only the key of what it was made for.

    b$fit$hessian$hessian <- b$fit$hessian$hessian * 4; opal_save(b, f); y <- opal_read(f)
    # no error or warning; standard errors from opal_update(y, outputs = ) are 0.5 of the right ones

The key also lacks the engine's checksum: after a change of the engine's code a file reads with a
warning, and its old Hessian is used with new derivatives. Only the objective is compared, to 1e-6 of it.
Fix: a hash of the record, checked in `.opal_hessian_current()`, and the checksum of the engine that made it
in `made_for`. A mismatch only means calculating again. (Second half read in the code, not run.)

**S3. The advice for a table changed by hand does not work.** `R/opal-object.R:275`.

    x$config$outputs$adreport[6] <- TRUE
    opal_update(x, outputs = x$config$outputs)
    # The table `outputs` was modified directly; use opal_update(x, outputs = ).

`opal_update()` validates first and gives the same error; so does `opal_save()`. Fix: let `opal_update()` pass
when `outputs` is given, or say to take the unchanged object: `opal_update(<the object before the change>, outputs = )`.

**S4. The draft and CONFIG-SPEC 5.11 recommend `RTMB::sdreport(opal_rtmb(fit))` without its limit.** It gives
standard errors where opal refuses them. B0 at its upper bound (600): `sdreport()` gives 24 of 24 values a
standard error, `opal_update(fit, outputs = fit$config$outputs)` none, with a message. The text says "for the
default rows use ... or, as before, ...", as if the two were equal. Fix: say that RTMB does not check the fit, or
leave that route out.

**S5. Three things that no test notices** (see the breaks below): the limit of 0.01 standard errors
(4 times as large passes), the unit of spawning biomass (always NA passes), and the advice for a fit with
random effects (`newton_steps`, which does nothing there, passes). Each needs one line in an existing test.

## Nits

* **N1.** `opal_fit(check = FALSE)` with another table: `opal_derived(x, "outputs")` says "a fit does it only when
  the table `outputs` is not the default one", but it is not the default one; the check was off. The advice works.
* **N2.** `hessian$positive` is not always about the stored matrix. With a parameter clearly held at a bound it is
  the answer for the others. Seen: `positive = TRUE` with a smallest eigenvalue of -0.049. `valid` is right (FALSE).
  R62 says "positive definite". Say it there, or store both; #397 could read the wrong one.
* **N3.** If the Hessian cannot be calculated, `opal_update(outputs = )` stops with the bare error (tried with a
  replaced function: `lapack broke`). The values could be given with `outputs_no_se`, as for a failing `sdreport()`.
* **N4.** NEWS: "No standard error is given where it would not be valid, and a message says why". For a value that is
  0 or that no estimate moves there is no message.
* **N5.** The default rows in another order count as "not the default table", so every fit calculates them.
  `R/engine-checks.R` sorted the rows before comparing; that line went.
* **N6.** A bound placed exactly at the optimum: valid or not depends on the sign of a gradient of 1e-9. This is
  the rule of #388, not of this branch.

## Questions of design

**D1. The one reader is stricter than the decision for #397.** DESIGN (row of 2026-12-24) and ENGINE-SPEC
R46 let `project_dynamics()` and `get_cor_pairs()` stop for a parameter at a bound and a Hessian that is not
positive definite. `.opal_fixed_covariance()` also stops above 0.01 standard errors from the optimum. That
may be wanted, but it is new. `opal_estimates(max_distance = )` can be overridden by decision; the reader cannot,
so #398 cannot use it as it is. An argument `max_distance` would do.

**D2. With random effects the reader is not enough for #310.** It gives the fixed effects only: 2 x 2 on the small
model, which has 7 values to draw. Projections need the deviations and their correlation with the fixed effects, so
the joint precision at the modes. #310 should know this now. #314 needs Hessians at points on the way, not this
record; the last one could be stored.

**D3. Age ranges of `recruitment`** are refused; the issue lists them. I agree with the refusal, marked *(proposed)*.
F in stage 3 fits the form: a row has a target and ages, though a value per step needs its own times.

## Checked and found right

| What | How | Result |
|---|---|---|
| Quarterly `io_yft`, 310 parameters | seven quantities, 1,799 values, against 0.2.0's engine with a finite-difference Jacobian and a made-up covariance | values within 2e-14, standard errors within 4e-6 |
| Ages in years | `io_yft`, ages 1 to 2 are quarterly classes 4 to 8 | within 3e-15 |
| First row of recruitment, step of the others | 0.2.0's age class 1 at each step | within 2e-15 |
| Likelihood profile | small penalised model in plain R, 8 values of the eight rows | ratio 0.999 to 1.005 |
| Simulation | 120,000 Metropolis draws, same model in plain R | delta method / SD of draws 0.84 to 1.09 (penalised), 0.87 to 1.04 (random); the difference is curvature, as the profile shows |
| Near a bound | upper bound of B0 from 1% above the optimum to 5% below | held ones all without standard errors |
| Flat direction | one observation, B0 and q free | none |
| Not converged | `iter.max = 2` | none, distance 0.39; the advice then works, also with random effects |
| Hessian of NaN | replaced function | none |
| Belongs to | `x$fit` put into an object with other data | the key alone accepts it (data are not in it), but the identity of the object refuses the object |
| Life of the record | attach without check, `makeadfun_args`, phased fit, file | dropped, or equal to a fit made at once |
| `dev` files | small, random, Opakapaka: saved by `dev`, read, updated | equal to the head's fits to 1e-8; check still current |
| `dev` against head | same three: inputs, estimates, objective, iterations, objective and gradient elsewhere, report, summary | identical to the last bit |
| Two indices | one in weight, rows not in order of year | rows, units and years right |
| Odd tables | NULL, no rows, NA, tibble, factor, reversed ages, Inf, duplicates | a clear error or the right table |
| Runtime after the switch | `simulate()`, `sdreport(bias.correct = TRUE)`, `retape()` | work; the gradient after `retape()` moves by 2e-15 |

`t` of an index is always the start of its step, because other times are refused until stage 6. An index with
`month = 7` in an annual model shows `t = 2002`: what the model does.

**Whole suite**, `NOT_CRAN=true`, one process per file: 198 files, **52,642 checks**, no failure, 38 skipped, 38
warnings. The number is right for this branch; that #304 reports the same one is a coincidence or a slip there.
The notes say 197 files and 40 skipped: the test file was split later; I did not look into the two skips.

## Breaks (each installed, both new test files run)

| Break | Noticed |
|---|---|
| none (control) | no failure |
| all index rows instead of the target's | yes |
| `opal_check()` does not keep the Hessian | yes |
| weight and numbers of the index unit swapped | yes |
| `first_age` ignored | yes |
| no outputs after `opal_attach_fit()` | yes |
| `opal_estimates()` uses a Hessian of another fit | yes |
| limit of the distance 4 times as large | **no** (S5) |
| unit of spawning biomass NA | **no** (S5) |
| advice for random effects | **no** (S5) |
| parameter outside its bounds ignored | no; only within the tolerance of a bound can a fit get there, and there it was held too |
| fraction of the step left out of `t` | no; cannot be reached before stage 6 |
| `area` and `morph` swapped | no; cannot be reached before stage 11; the partition test could give areas |
| Hessian not started at the fit's modes | no; `opal_rtmb()` sets them too, so probably the same |
| B0 as the sum over partitions | no; the same value |

## Simpler

| Cut | Saves | Lost |
|---|---|---|
| One set of texts for `.opal_hessian_problems()` and the messages of `opal_estimates()` | about 20 lines | nothing; do it with B3 |
| `opal_estimates()` reads `valid`, `held` and `distance` from the record | about 20 lines there | nothing; do it with B3 |
| The empty table as the first row of a full one without its rows | about 5 | nothing |
| `objective` and `method` of the record, which nothing reads | about 3 | a note for #314 |
| The message on many values | about 15 | the issue asks for it; it comes after the time is spent |

The two halves of the objective (`.opal_objective_for_reports()`) look odd but are needed; the comment says why.

## Not checked

`R CMD check`, extended tests, the worker's times and file sizes on `io_yft` and `opal_baseline`, `wcpo_bet` and
`opal_baseline` with outputs, several partitions by a calculation of my own (I read the test, whose reference is
plain R), a merge with `304-length-grid-tails` and `tmp-301-names`, MCMC (still closed on this engine).

## Check of the fixes (d2559143, one commit on 3e5097aa), 2026-12-31

**All fixed: S1 to S5, N1 to N5, D1. Nothing blocking or to fix is left; 2 new nits.**

| Point | Tried | Result |
|---|---|---|
| S1 | `numbers` and `spawning_biomass` in total and by partition in one table; one of these rows twice | runs; the double row is refused and the message names `by_partition` |
| S2 | Hessian times 4 in a saved file | made again, standard errors right |
| S2, older files | saved by `dev` and by 3e5097aa (small, random, Opakapaka) | read; Hessian made again once, then current; the check stays valid |
| S2, no needless work | after a fit, after `opal_check()`, after new metadata, saved and read, read in a new R session | current each time |
| S3 | the advice with the table changed by hand | works |
| S3, one step beside | also a row less in `likelihood`, `parameters` or `version_map`; changed `engine_inputs`; changed estimates | each still stops |
| S4 | draft, help, CONFIG-SPEC 5.11 | the route is gone; the message for the 0.2.0 engine keeps it, rightly |
| S5 | the three breaks again | all noticed |
| N1, N2, N4 | texts read against the code | right |
| N3 | Hessian that fails, in `opal_update()` and in `opal_fit()` | 47 values, NA, one message |
| N5 | default rows in reverse order, and as a tibble in another order | not calculated at a fit |
| D1 | `max_distance` 0.01, 1, Inf, NA at a distance of 0.75 | error, matrix, matrix, error; a bound stops it with Inf too (their test) |

**Breaks.** 11, each a fix taken out or weakened: all noticed.

**Tests.** The 19 files that name `outputs` or the structure check (without `test-engine-records.R` and
`test-spec-300-likelihoods.R`): 10,747 checks, no failure. Only the two new files changed their count, by 8 and
22. That fits the 52,672 of the notes (52,642 + 30); I did not run the whole suite again, nor `R CMD check`.

**Nothing else changed.** The commit touches the checks, the record, the texts and the tests, no file of the engine.
Draft and NEWS are true.

New nits:

* **N7.** The default table without its row `numbers`, which is not reported, still counts as another table, so
  every fit calculates the four default series. Comparing the reported rows only would cover this and the order.
* **N8.** R62 and `covariance_invalid` do not mention `max_distance`; the notes list it as a new decision.

## Last look before the pull request (a2588be9, `dev` 925b6f48 merged), 2026-12-31

**B1, B2 and all earlier points hold. 0 blocking, 1 line of the draft to correct, 1 new nit.**
I missed B1 in my first review: I had seen that `format()` rounds to 7 digits and did not try it with
`options(digits = )`, nor with ages that differ beyond them.

| Point | Tried | Result |
|---|---|---|
| B1, names | 16 rows, ages 1e-9 apart, 1e-5, 1/3, open ranges, default rows out of order; penalised and random; 8 settings of `digits`, `scipen`, `OutDec`, `encoding` | each standard error equals that of its row asked for alone; no name twice |
| B1, index names | `cpue, by partition`, a backtick, a quote, letters beyond ASCII, `numbers`, ` #1`, `c` | right |
| B1, length | one too few, one too many, none, NULL, all NaN, an error | NA for all and a message; one NaN leaves only its row NA |
| B2, moved Hessian | same estimates, other SDs, index values, catch, prior or weights; penalised and random | never accepted, made again right (10 of 10) |
| B2, not stale | check, metadata, control, phases, another table, saved and read twice, new R session, fit continued | current each time |
| S1 (check that ended in an error) | with `max_distance = Inf` too, and after a new check | none, with the reason; back after the new check |
| S2, S3 | Hessian times 4; table changed by hand, alone and with a weight; table of another object | right; refused; stale |
| `opal_estimates()` | small, random, at a bound, Opakapaka, on both engines: plain, with `cfg`, `max_distance`, a given `sdreport`, and its messages | identical to `dev` |
| `opal_compare()`, `init_from()`, `opal_data_weights()` | the same eight fits | identical to `dev` but for the build times that `opal_compare()` shows (weights are refused for random effects, as on `dev`) |
| Default fits | the same eight: estimates, objective, iterations, objective and gradient elsewhere, report, summary | identical to the last bit; nothing derived is stored |
| `io_yft`, `opal_baseline` | inputs, objective, gradient and the operations of the tape | identical |
| Fits saved by `dev` 925b6f48 | small, random, Opakapaka | read, updated, equal to the head's |

**Breaks.** 8. Seven noticed: `format()` in the names, names not unique, no check of the length, key without the
model, error of the check ignored, `skip.delta.method` out, table of another object. Not noticed: recruits by the step
of the spawning instead of the settlement. The two are the same step in every model that runs today.

**Tests.** The 42 files that touch this: 11,005 checks, no failure, each file the count of `study/suite-counts.csv`.
The whole suite and `R CMD check` I did not run again.

**Correct in the draft.** "A fit saved with an earlier development version reads and can be updated": not one from before
#304. A file of a04317d4 reads, but `opal_update(outputs = )` stops ("this version makes other inputs of its
configuration") and says how to make a new object. `dev` 925b6f48 does the same without this branch, so it is no fault here.
Suggested: "A fit saved with `dev` since #304 ...; an older one has to be set up and fitted again, as on `dev`."
NEWS and the rest of the draft are true.

**N9 (nit).** The default table plus a row `numbers` with `by_partition = TRUE` is refused in a model with one partition,
because "another row gives in total" the same. That row has `adreport = FALSE`, so it gives nothing. Compare only reported
rows, or say "another row has in total". Setting `by_partition` in the row itself works.
