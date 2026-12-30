# 301-fits (part B2): notes

## Plan (written before the code)

Branch `301-fits` in `/home/user/opal-301f`, base 2ea131f4 (103bd2cf merged later). In this order, one commit each:

1. **One numeric pass.** `.opal_numeric_pass(parameters, inputs)`: the walk with history, the terms, the curve of
   maturity (the walk does not need it, a check does), the largest rate at age before the cap. `opal_report()` on v7
   is made of it.
2. **Checks.** The rules of `.opal_diagnose_report()` read a list of quantities; each engine makes that list. So the
   rules, names and tolerances stay in one place. `opal_check()`, `opal_diagnose()`, the diagnosis of a start.
3. **Attaching.** The checks of `opt`, layout, objective, map and bounds leave the old `opal_fit(data=, obj=, opt=)`
   as two functions that both paths call.
4. **Compression** of the Hessian of the random effects, in the builder of the tape (`.opal_make_tape_v7()`), so that
   no path can evaluate first; `TMB` into Imports.
5. **Messages** that read 0.2.0's data and would vanish in silence on v7: bias adjustment below 1, no initial bias
   adjustment, weights of 0, at bounds; new `fit_catch_not_taken`.
6. Gate rows, help, ENGINE-SPEC (R8, R9, row #281), CONFIG-SPEC, NEWS text.
7. Spec tests, own tests, mistakes on purpose, comparison of the engines, case studies.

Trouble expected: (a) texts of 0.2.0 have to stay to the byte while the code under them moves; (b) wcpo_bet with the
inputs of the tests does not converge on either engine, so it can only be compared at the same points; (c) two minima of the Laplace fit of
Opakapaka; (d) row counts that can be 0 (no catch, no weight, no maturity) where the old checks fail on empty values.

## What was done differently from the plan

* `TMB` is only called as `TMB::config()`, so it needs no import line in `NAMESPACE`.
* The gate calls of the ten functions are gone, not only their rows changed. That opened a hole that the gate had closed:
  `opal_fit(data, obj, opt)`, the old form, would have made a fit of 0.2.0's class of a runtime of the new engine. It
  still refuses, with the same error class and its own text (`.opal_refuse_new_runtime()`).
* `opal_attach_fit()` calls the two shared check functions on both engines (since the reviews; before, 0.2.0 went through the old
  `opal_fit(data=, obj=, opt=)`, because a test replaced that function. The test now replaces the check of the fitted point).

## Proposals (the four questions of the brief)

1. **`opal_fit()` always checks the stored engine inputs: yes, and it does.** Every path goes through
   `.opal_obj_make_runtime()`: a fit, a fit of an object built before, a refit, an attachment, a model with random
   effects. A test replaces the check by an error and expects it on each path. No code was needed.
2. **Row order and `identity$target` (D1): no harm in B2.** The target is only compared inside one object and its fit.
   Two objects from configurations in another row order fit to the same point with their own targets; an `opt` of one
   attaches to the other, because it is checked by its values. It matters for `opal_compare()` and the draws (B3, C).
3. **A call that makes an object again from its configuration, keeping `control`, `makeadfun_args`, `metadata`: not
   now.** Nothing in B2 needs it, and the error `engine_inputs_changed` already gives the call. An exported one would
   need the user.
4. **Case studies**: table below. Only fits without fixed selectivity at age and without seasons can be imported today.

## Numbers

Tolerances of the tests: objective 1e-7, estimates 1e-4 of a standard error, standard errors 1e-5 relative. They are far
above what is found, and far below what a user could notice: Newton steps end at a gradient of 1e-9 or less, where the
objective is flat to 1e-12.

Both engines, `newton_steps = 5`, legacy preset. "Estimates": largest difference in standard errors.

| Model | Objective new | New minus 0.2.0 | Estimates | SE, relative | Checks |
|---|---|---|---|---|---|
| Opakapaka (127) | 1832.412128381 | 2e-12 | 2e-14 | 6e-13 | pass on both |
| `io_yft` (310) | 14406.584798276 | -9e-12 | 1e-13 | 1e-12 | pass on both |
| `opal_baseline` (294) | 4087.142542161 | 1e-12 | 3e-14 | 2e-11 | `harvest_penalty` (1.7e-4) and the gradient (0.0018) fail on both; the same two parameters at their bounds |
| `wcpo_bet`, inputs bundled in opal, start at `log_B0` = 15 (270) | 92360.151990096 | -1e-10 | 7e-12 | 1e-11 | pass on both |
| `wcpo_bet`, inputs of the tests (270) | does not converge | see below | | | fails on both |
| Opakapaka, recruitment random (52) | 1878.667666118 | 6e-10 | 2e-4 | 5e-5 | all model checks pass; the gradient (0.0036 and 0.0011) is over 1e-3 on both |
| NPO swordfish O2b (84) | 2442.687162681 | 0 | 5e-14 | 7e-13 | pass on both |
| IO yellowfin, stored fit (310) | 14406.584809156 | 7e-12 | 1e-13 | 2e-12 | pass on both |
| EPO bigeye O2 (262) | 6169.818106 | see below | | | `selectivity` and the gradient fail on both |

* **`wcpo_bet` with the inputs bundled in opal** (`get_data("wcpo_bet", include_parameters = TRUE)`: no length compositions) converges and passes.
  From the bundled start (`log_B0` = 12) only the new engine can fit it: 0.2.0 stops at the start, where the catches are 2.07 times the
  vulnerable biomass in step 132. So the table has both engines from `log_B0` = 15; the new engine ends at the same objective
  from 12 (92360.151990). One pass of `nlminb()` from 12 stops earlier, at 92426.928411 with a gradient of 11 (the number in the design
  review, the same in five orders of the parameters); the second pass, which `opal_fit()` always makes, goes on to 92360.152. 9 s
  against 87 s.
* **`wcpo_bet` with the inputs of the tests** (`reference_inputs("wcpo_bet")`: length compositions of fleets 8 and 9 added, start at
  `log_B0` = 15) stops with "false convergence" on both engines, at different points (298630.40 and 297722.13). At each
  of the two points both engines have the same objective to 9 decimals. The gradient there differs (up to 46%), because
  the points lie at the edge of a cliff: 1e-6 to one side of the second point the gradient is -1.7e30 on the new engine and
  NaN on 0.2.0, to the other side both give 6130264222. So it is rounding at the edge, not the model.
* **EPO bigeye O2**: a fit ends at 6169.818 on the new engine and at 6180.923 on 0.2.0. Both engines have the same objective at both ends.
  These notes said "two minima" and that the end "depends on the order of the parameters". Tested directly, neither is right. Each engine
  with the parameters in five orders (two passes, no Newton steps; the first two rows are the orders of the engines):

  | Order | New engine: end, after 6 more passes | 0.2.0: end, after 6 more passes |
  |---|---|---|
  | of the new engine | 6169.818, 6169.818 | 6186.173, 6186.173 |
  | of 0.2.0 | 6186.979, 6169.818 | 6180.923, 6169.869 |
  | reversed | 6184.070, 6169.818 | 6176.950, 6176.950 |
  | random 1 | 6169.832, 6169.831 | 6180.576, 6169.818 |
  | random 2 | 6180.543, 6169.818 | 6184.306, 6169.823 |

  An engine given the other's order ends at neither's end, so the order alone does not explain them. The surface has a flat valley at
  6169.818, where ends far apart in the parameters have the same objective, and at least one sharp place, with selectivity parameters at
  their bounds, where the optimisers that were tried stall (6176.950: twelve more passes and L-BFGS-B stay there, found by the reviewer).
  8 of the 10 ends go on to 6169.82 to 6169.87 with six more passes, and 6186.173 does with a few more. Where a fit stops depends on
  rounding, which the order of the parameters and the engine both change. Both engines give the same objective at each point that was
  compared. The fit fails its check on both engines, as it should. The stored fit of 0.2.0 is at 6169.818 too.
* **The default preset** (`engine_config()`, a made-up model; 13 parameters) converges and passes on both engines, but ends elsewhere: objective
  264.640 against 264.871, estimates up to 1.9 standard errors apart. The whole difference is the new defaults that 0.2.0 does not
  have: at the start 386.153 against 380.692; with the legacy preset's rules the new engine gives 380.6923608228, as 0.2.0 does.
  Length within an age (#417) is 5.375 of it, no spawning in the first age class 0.085. For the default preset the engines cannot be
  expected to agree, and no one should compare them.
* `opal_report(x)$catch_not_taken` and the check `catch_reconstruction` can fail where 0.2.0 passes: 0.2.0 took more fish
  than there were. The warning names fleet, step and share.
* **Phases**: Opakapaka in three phases ends where the fit without phases does (1e-7; 1e-4 SE).
* **Compression** (Opakapaka, recruitment random) on, off, and 0.2.0: the same Laplace objective at the start (to 1e-11) and gradient
  (1e-16 of the largest); the fits with and without compression 1e-6 SE apart, SEs 6e-7 relative. Tape 1.2 s against
  9.5 s; whole fit 82.7 s against 94.3 s; peak memory with the standard errors 780 MB against 4,948 MB (0.2.0: 4,669 MB).
* **Settings of TMB and RTMB** are as before after a fit, a fit that fails at the start, one stopped by its limits, and
  interruptions by a signal after 0.3, 0.8, 1.5, 3, 6 and 10 seconds, each with the user's own settings on and off.
* **Default engine**, base 2ea131f4 against this branch, Opakapaka, the same with random recruitment, `io_yft`: fit, check, report,
  diagnosis, attachment, five wrong attachments, a bad start, a weight of 0: identical, messages and errors included, apart from two time
  stamps. Time of a whole `io_yft` fit, four pairs in turn on a busy machine: base 95 to 113 s (mean 105), this branch 91 to 115 s (mean 100).

### Time and memory of a whole fit

Four pairs, engines in turn, each fit in its own process, without Newton steps (time: smallest to largest; memory: peak of the process):

| Model | New engine | 0.2.0 | Evaluations (objective/gradient) |
|---|---|---|---|
| Opakapaka | 1.4 to 1.5 s, 527 MB | 2.1 to 2.3 s, 521 MB | 35/21 and 32/23 |
| `io_yft` | 16.6 to 19.1 s, 905 to 943 MB | 70 to 87 s, 1,140 to 1,170 MB | 46/41 and 52/47 |
| Opakapaka, recruitment random | 74 to 82 s, 704 to 709 MB | 77 to 85 s, 3,530 to 3,541 MB | 23/6 and 11/5 |

A reviewer's processes ran on the same machine, so the seconds are rough. With random effects the time of a fit does not fall: the new
engine's optimiser takes 23 evaluations of the objective where 0.2.0 takes 11, in another order of the parameters.

### Case studies

| Stored fit | Import | Both engines at the stored optimum | Fit |
|---|---|---|---|
| `npo-swo` O2, O2b | yes | equal to 1e-12, gradient to 5e-13 | O2b as in the table; O2 not fitted |
| `epo-bet` O2 | yes | equal to 4e-12 | as above |
| `io-yft` workflow | yes | equal to 9e-12 | as in the table |
| `npo-swo` O1, O1-noLF, O1-noS6; `swpo-alb` O1, O1-mid; `epo-bet` O1; `npo-bsh` O1 | no: fixed selectivity at age | | #308 |
| `npo-swo` D | no: seasons within a step | | #308 |
| `npo-bsh` O2 | imported, but `opal_setup()` stops: a selectivity `start` of 0, which has no value on the engine's scale | | see "Open" |
| `io-yft` age-based exports | contract v5, not read | | |

## Spec tests corrected after the ruling

Each test had a wrong premise and says so in a comment. None is skipped.

1. `test-spec-301-fit.R`, a fixed deviation that is not 0. It took a bias adjustment of 0; `parameter_values()` sets 1 for such a value (#359).
   The hand model has 1 now: recruits exp(0.4 - 0.6^2/2) = exp(0.22) times those of the curve. The case with the row set back to 0 by hand
   keeps the original numbers. Both also have to differ from no deviation, a wrong step and the other adjustment.
2. `test-spec-301-check.R`, a catch just cut by the cap (new title). It took the penalty to be 0 below a rate of 0.999; it is smooth, and
   0.001 log(1 + exp(-4))^2 = 3.29e-7 at 0.995, so `harvest_penalty` fails beside `catch_reconstruction`. The value is tested. The cap of the
   test has the 1e-6 of the harvest rate now, and its tolerance stays 1e-12. `catch_tolerance` is tested on the check itself.
3. `test-spec-301-update.R`, `makeadfun_args`. An object that was never fitted has a list of `NULL`s in `fit`, so the test asks for
   `opt` and `parameters` to be `NULL` and for the whole element to be that of an object without a fit.
4. `test-spec-301-order.R`, two indices. It called `opal_estimates()`, which is part B3 (**on the list for B3: the test with
   `opal_estimates()`**). It reads both q and their bounds from the fit. The order of the rows of the configuration is not that of the
   engine, which numbers the versions by name ("another", "cpue"), so the test asks the table `versions` of the engine's inputs, which setup
   makes of the configuration.

Eleven mistakes for these four: a wrong step, a bias adjustment always 0 or always 1, a cap shifted by eps log(2), a rate without the 1e-6, no
penalty, a tolerance that is ignored, the fit kept, only its parameters kept, bounds in reverse order, upper bounds in reverse order. The
corrected test notices each.

Not taken: three tests of `opal_profile()` and those that need `opal_attach_mcmc()` (part C).

## After the two reviews (triage.md)

| Point | What was done |
|---|---|
| S1 | Test: from B0 = 120 the start fails `opal_diagnose()`, the fit passes, `max_harvest` is that of `opal_report(fit)` |
| F1 | The error of `opal_update(parameters = )` names `opal_fit(x, start = )` for another start and says that `parameter_values(init = )` moves the default prior; help of `opal_update()` too. The help of `opal_fit()` advised `opal_update(parameters = )` for random effects, which the new engine refuses: it names the configuration for it |
| F2 | Error `opal_fit_nothing_estimated`, before anything is built, also for `opal_attach_fit()` with an empty `opt`. With random effects left and no fixed effect the model has a runtime and a Laplace objective, unless the inner optimisation fails, as it does when a deviation has neither a density nor data that inform it (the last one at a recruitment weight of 0). A first version of these notes said that there is never a runtime; that was one test model. **For part C**: a grid or profile point with only random effects free can be evaluated from its runtime |
| F3 | One path. 66 attachments with 0.2.0 (33 right and wrong ones, without and with random effects), before and after: the same classes, texts and values. `.opal_cache_suspended()` had no use left and is gone |
| N1 | `expect_within()` in `helper-spec-301.R`, 45 calls (53 comparisons with the loops) in four files; all pass with absolute differences |
| N2 | Tests for all three |
| N3 | Corrected |
| N4, F7 | Two sentences in the help of `opal_diagnose()`, one in the warning |
| N6, F6 | New engine: the calls with version or target, one for each parameter. 0.2.0: its function sees no configuration, so it keeps "map the corresponding parameters off" and adds one call with a note on `version` and `target`. Phases: the error gives the whole list, with `rep(2, 12)`; the random effects move to the last phase and the phases are numbered again, so it also works when the move empties phase 1 or a middle phase. Tests run the calls as printed |
| F9 | Not changed: `check_estimability()` prints the table, once per check, on both engines. It is exported and has always printed; without it the output of the default engine would change |
| F8 | Open list, with #309: `.opal_weighted_uses()` and `.opal_bias_engine_inputs()` translate the engine's tables to names of 0.2.0's data |

Texts of the default engine that change by these rulings: the warning on a weight of 0 and the error on phases of random effects.

26 mistakes for these fixes. 18 in the changed code (the start judged, only the last version, the bias adjustment reversed or by row,
steepness from 0, the new error missing, late or with the wrong text, the advice missing or always there, the wrong or an unnamed
parameter, a wrong phase, phases lost, each part of the attach check missing): all noticed. 8 for `test-attach-random-start.R` (no
retry, retry from the wrong start, any error retried, noisy `gc()`, the full text kept, record wrong, the start not checked, the failed
attempt's tapes kept): run on the old and the new version of the file, with the same result, test by test: 7 noticed, and the last,
which only costs memory, by neither.

Checks at f85e1f80: whole suite with `NOT_CRAN` and opal 0.2.1 (51,001 checks, 189 files, none failed, 33 skipped); the 18 extended files
and `values-v7`; `R CMD check` without tests and vignettes (2 notes, not of this branch); 1,491 checks of the new engine's files on R 4.5.3;
default engine against 2ea131f4 (the R code of 103bd2cf) on Opakapaka, the same with random recruitment and `io_yft`: identical but for two
time stamps and the text of the warning on a weight of 0.

## Second round

* **Weight of 0 and shared parameters.** `.opal_warn_unidentified()` compared elements by position, so a parameter that a fleet of weight 1
  and one of weight 0 share was called unidentified, with a call that broke the configuration. It now compares the level of the map. The path of
  0.2.0 had the same fault, there also for one catchability of several indices; it is corrected too. There a sharing index or fleet counts
  only if it has data in the likelihood, because 0.2.0's weights have an entry for every fleet.
* Tests for the five mistakes of C4, a shared value on both engines, random effects alone with recruitment weight 1 and 0, the empty `opt`,
  and the lists of phases.

Checks at 0d27ad28: whole suite (51,032 checks, 189 files, none failed, 33 skipped), `lambdas` and `values-v7` also with the extended tests,
`R CMD check` (the same 2 notes), 14 mistakes on purpose (all noticed), default engine against the R code of 103bd2cf as above:
identical but for two time stamps and the text of the warning on a weight of 0. The other extended files and R 4.5.3 were last run at f85e1f80.

## A further review (gemini-triage.md)

Every input was run first and behaved as reported, but for the details marked (!).

1. One printed call fixes a whole set: `version = c("cpue", "another")`. It covers every row of the configuration that shares the value, also of
   an index, fleet or version that is not used, so the limit of five calls cannot cut a set.
2. 0.2.0: a fleet informs the dispersion only with switch 2 or 3; an empty index table informs nothing.
3. The warning on the bias adjustment gives lines that run, also when the rows are missing. Those of `recruitment_bias_adjustment` can be
   missing too: then 1 applies, which is right unless steps share a deviation; that case now has lines too.
   (!) A configuration on 0.2.0 without `initial_bias_adjustment` rows gets the old advice, which cannot be followed there either. Not changed.
4. `get_bounds()`, `check_bounds()`: empty tables. `check_estimability()`: class `opal_estimability_nothing_estimated` (CONFIG-SPEC row).
5. `.opal_uses_without_records()`: indices and fleets with a weight of 0 and no observation in the model's years are named, also their extra SD and
   dispersion. About 35 lines.
6. Rates reach the check as they are; a catch error that is no number is Inf, as on 0.2.0.
7. Curves at length are checked. Steepness is read version by version; `opal_setup()` cannot make a model with two versions today (by step it
   refuses with `opal_stage_versions`, by pool with `opal_stage_spawning`; a version that nothing uses is dropped), so the test makes one by hand.
8. Bias adjustments are read through `deviation_map`.
9. The tests named, and three more errors without class or pattern, all in `test-spec-301-save.R`. (!) `.opal_engine_product()` is in
   `R/engine-likelihood.R`.
10. Phases are printed in runs (`c(NA, rep(2, 299))`). Values that change all the time still give a long text. The other long call was the one
    of 1. The warning of 3 can pass 1000 characters only when both blocks lack their rows and deviations are shared (about 1200).
11. With a cap of 0 the fleets are named without rates.
12. `.opal_check_estimates_any()` validates the object and its contract first.
13. Help of `opal_setup()`.

Checks: whole suite at bcc875c6 (51,113 checks, 189 files, none failed, 33 skipped); aad96fff adds tests only (`values-v7` 321 checks). `lambdas`,
`opal-phases`, `values-v7` with the extended tests, `R CMD check` (the same 2 notes), 27 mistakes on purpose (two were not noticed at first
and have tests now), default engine against 103bd2cf: the same differences as before, two time stamps and the text on a weight of 0.
The other extended files and R 4.5.3 were last run at f85e1f80.

## Mistakes on purpose

67 mistakes over the new code: the report (order of dimensions, first age, unfished numbers, partitions), each check (first version
only, sums instead of the largest, NA dropped), the warnings (order, count, digits, share), the diagnosis of a start, compression and
the settings put back, the inputs that the messages read, attachment, the gate. 66 were noticed at first by `test-values-v7.R` and the
spec tests or by `test-opal-gate.R` (the old form of `opal_fit()`, which is how that hole was found). One was not: a harvest
rate just over 1 not named in the diagnosis of a start. A test for it was added and notices it.

## Open, for a ruling or another part

* Fixed effects at the bounds are named with the engine's names on v7 until B3.
* `wcpo_bet`: `opal_from_legacy()` drops a catch of -1 (fleet 12, step 265) without a message. 0.2.0 warns about it at the fit; the new engine
  says nothing, as it never sees it. Ruled: a message of the import, in part D.
* `npo-bsh` O2: see the table. Where 0.2.0 accepts a `start` of 0 (as -Inf on the engine's scale) the import cannot be set up again on either engine.
  Ruled: on the open list for #308.
* `opal_bias_adjust()` is named by the setup's message and refuses a v7 object until #361/#373 (part D).
* Several pulses in a step and the catch not taken: only #308 makes such models; on its list.
* Compression holds for tapes that the builder makes. If a user calls `retape()` on the runtime, TMB's own option applies.
* No standard errors of derived quantities before #303. `opal_derived()` reads what is stored, which is nothing yet.
* The Laplace fits of Opakapaka stop just over the gradient tolerance on both engines; Newton steps for them are #314.
* The workflow that runs the suite with the new engine as default (design section 3) is not part of this branch.

## The nine tests that need opal 0.2.1

They were skipped in the first runs. The reference library was built here in 20 seconds (`dev/install-reference-library.R`, into
`/opt/lib301ref`), and all nine ran and passed: in `test-reference-0.2.1.R` the four models (opaka, `io_yft`, `opal_baseline`, `wcpo_bet`);
in `test-reference-harness.R` the unfished-trajectory mutant, the stored values, a model that is NaN in both versions, the thread
settings, and `reference_run()` itself.
