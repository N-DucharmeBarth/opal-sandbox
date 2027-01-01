# Open items of stage 1b and later

The one list, owned by this session (session_01DnfY2KUwgJr7JGMH87kaQa). It takes the place of `orchestration/opal-milestone-1/OPEN-ITEMS.md` on `main` (handed over on 2026-12-28 with sandbox PR 40; compared line by line that day). The section "From this session" adds what only this session's notes had. A line goes only when it is done.

## From this session

| Issue | Item | Source |
| --- | --- | --- |
| #301 | `random = character()` costs an unused second tape: normalise it in `.opal_make_tape()`; an argument `purpose` rather than flags (R9, R35) | review of 421 |
| #301 | Remove `.opal_adapter_dirichlet_zero()` with its handler, so that `setup_dirichlet_zero` is reported; engine records sort names with "radix" | design of #301 |
| #301 | Setup message for a model with weight at age only and selectivity by length (R58) | #417 |
| #301 | Trial on stored fits after its second step | design of #301 |
| #301 | The tasks in `HANDOVER.md`, section 6, and the corrections at its head | first 1b session |
| #316 follow-up | Missing or NA `theta` row becomes 1 without a message, and Gemini's findings 2, 3, 4, 9, 10: issue 427 (posted by the user on 2026-12-28), with bins narrower than the model's as point 6 | review of 422 |
| - | Fields read from the workspace: `issue-draft-01-fields-from-workspace.md`, not urgent | #409 |
| - | `index_extra_sd` of an unused index stays estimated: small pull request | #316 |
| #417, #351 | Should the cap read the share taken of a length, not the largest rate at age? **User decides** (ENGINE-SPEC 13.2) | #417 |
| - | `get_pla()` (0.2.0): 1 - pnorm(z) has no digits left more than 8 SD beyond the bins, and its 1e-12 lets a class 7 SD beyond the bins still count for half. Changes 0.2.0's numbers, so only with a decision; the legacy preset must keep it | Gemini's review of #417, my check |
| #311 | Plots and `get_*()`: the predicted catch of one length can exceed the fish of that length before the pulse (the cap reads ages) | Gemini's review of #417 |
| #360 | **User, 2026-12-30: build it**, default stays one step (`prs/360-min-age/notes.md`); after #427, before #308 and #311 | planned |
| #411 | Memory option of TMB in today's engine: **user, 2026-12-31: stays off, a clearer message** (`prs/411-memory-setting/`) | decided |
| #301 | When the new engine becomes the default: the user will answer; do not ask again | 2026-12-27 |
| #312 | Help of `opal_msy()` with a harvest penalty | #299 |

## Stage 1b, by issue

| Issue | Item | Source |
| --- | --- | --- |
| #301 | Remove what holds `setup_dirichlet_zero` back (restart in `R/engine-records.R`, handler in `R/opal-setup.R`) | #300, triage of Gemini |
| #301 | `io_yft_makeadfun` into the timing check of pull requests when the benchmarks run on the new engine (user, 2026-12-27). First let equal code pass several hosted runs: the build of a model can take one of two times, about 12% apart, for the same code | PR 423 |
| #301 or #306 | Article `io-yft-new-interface.qmd`, line 221: "rounds the counts" is wrong once the new engine is the default | PR 419 |
| #301 | Memory option of TMB for random effects: put back after use, also after an error and in parallel workers; same values and SEs; ask the user about today's engine | #411 |
| #301, #300 | The guide to the SS3 converter says that the Dirichlet-multinomial has its constant on the predictions only: check the wording against R54 | #320 |
| #361 | With a lambda on random recruitment deviations their simulated SD is sigma_r / sqrt(lambda), but the bias adjustment uses sigma_r: at lambda 0.25 and sigma_r 0.6 the simulated mean recruitment is 1.72 times the curve. **User, 2026-12-31: follow the weight** (`prs/361-shared-deviations/decisions.md`) | #300 |
| #361 | Bias adjustment of deviations shared by several steps or ages, derived and tested; then lift the refusal of 0.2.4. Shape of the value of `methot_taylor_ramp()` | ENGINE-SPEC |
| #361 | `opal_bias_adjust(form = "ramp")` sets b = 0 at a step on its bound; the ramp's own value would stop the jumping between refits | Gemini on 0.2.4 |
| #361 | A model ported from a fit without bias adjustment keeps an adjustment of 1 without a word (albacore 14,312 against 5,785 at the old estimates): R33 to R36, or a sentence in the porting help | #320 |
| #373 | `init_from()` does not carry an adjusted bias adjustment | #361 |
| #377 | `opal_tune_sigma_r()`, both methods, updating between refits the default, objective unchanged; message when a penalised fit estimates sigma_R directly (user, 2026-12-23). May start: 0.2.9001 is out | `opal-milestone-1/prs/sigma-r-penalty/results.md` |
| #302 | Default prior of the uncentred q, SD 5: test it on real models | ENGINE-SPEC R38 |
| #310, #397 | Projections and correlations stop at a bound or a bad Hessian (user, 2026-12-24) | `opal-milestone-1/prs/388-no-standard-errors/projections-check.md` |
| #311, #398 | Complete parameter table and one-page fit report; `get_par_table()` goes with 0.3.0 (user, 2026-12-24) | `opal-milestone-1/issue-draft-43-fit-report.md` |
| #311, #389 | Arguments of the plots | #320 |
| #312 | Composition residual wrong and shown when two values of the random effects fit about equally well (-11.0 for -1.18; none of 1,341 with one recruitment deviation). Look at several deviations; try a second start as a check for large residuals; say it, and the cost per bin, in the help of `opal_osa()` | `prs/300-likelihoods/check-final-head.md` of the first 1b session |
| #312, #390 | Selectivity messages; with them: the default start of a double normal is on the grid edge when the largest count is in the first length bin, and `opal_setup()` refuses its own default | #299, Gemini |
| #340 B | Full MCMC draws on fork branch `tmp-340-reference-results` (69845702): **keep** until part B is done, then ask the user to delete it before #309 (user, 2026-12-27) | #340 |
| #363, #403 | `simulate()` of 0.2.x: no length data when one fleet's samples are switched off; lambdas and penalties ignored; the fraction of a sample size cut off. The new engine is right in all three; keep that in `opal_simulate()` | #340, #300 |
| #363 | `RTMB::checkConsistency()` in fast mode stops on an object with priors | #340 |
| #309 | `inst/extdata/assessment_example.rds` has the old `include` flag: made again with the v7 rebuild | #357 |
| #306 | Credits for the design ideas from WHAM, SPoRC and CASAL2, which the README names without details (the user says which, some time) | credit audit |
| #306 | Credits of group B of the inventory: each row credited, or found to be opal's own | `opal-milestone-1/prs/credit-audit/inventory.md` |

## #301, for its later parts

* **B2:** the check of stored engine inputs runs only when the object's runtime is made, not for a tape from `.opal_make_tape()` alone (review of B1, G2): look again when `opal_fit()` calls that. One call that makes an object again from its own configuration and keeps `control`, `makeadfun_args`, `metadata`: decide there; an exported function needs the user.
* **C:** profiles, jitter and multistart change start values or the map of an object themselves. After a change of the engine the same check would refuse such objects with the wrong advice (G1): compare only what still follows from the configuration.

## No issue yet, small

| Item | Proposal |
| --- | --- |
| `R CMD check` notes `head()` and `tail()` without an import (`R/composition-schemes.R`) | one line in `importFrom(utils, ...)`, with the next small pull request |
| The fit in `dev/vignettes/bet.qmd` is not converged (largest gradient 0.74, 10 parameters at bounds) | look at it when the article moves to the new engine (#306) |
| `pkgdown.yaml` on `main` still has the `release` trigger, which can cancel the site build after a release | goes with 0.3.0; until then dispatch `pkgdown.yaml` on `main` after a release |
| TMB 1.9.27 and RTMB 3.0 are on CRAN; `renv.lock` has 1.9.25 and 2.0 | try opal with them: reference tests, memory of the Hessian, `opal_osa()`, the trace text that the residuals of #300 read |
| kaskr/adcomp#428: TMB ends its walk at a NaN without a message | if TMB says yes, prepare the pull request (`opal-milestone-1/posting-2026-12-24/gemini-review-tmb.md` has tested lines); when TMB warns, use the warning |
| `test-osa-random-effects.R` takes 377 s in the CI, the slowest file by far (residuals of the 0.2.0 engine, #393) | shorten with the same care as #300 (PR 424), or let it go with `opal_osa()` on the new engine (#312, #309) |
| Coverage job of the CI: about 70 minutes, decides how long a pull request waits | after the shorter tests of #300, measure again; it runs the extended tests |
| **Combining structural and estimation uncertainty across the models of a grid, possibly with unequal weights** (user, 2027-01-01: to come back to later, not now; "most straightforward with MCMC draws") | Today `opal_grid_draws()` takes the same number of draws from each member, which is an equal weight. To think about: weights given by the user (expert, or from diagnostics or predictive scores) and how they are recorded; draws by weight from each member; fits without MCMC (draws from the Hessian, with the work on reference points); members that fail a check; models with different data, whose objectives say nothing about weights; projections over the pooled draws; the blue shark question on ensembles in DESIGN.md. No issue yet |
| Parallel runs of slow functions (`opal_osa()` with random effects, `opal_multistart()`, `opal_profile()`, `opal_grid()`): an idea of the user, 2026-12-24 | investigate after stage 1b: one argument `cores = 1`, base R's `parallel`, Windows, memory per core, the same result for any number of cores. **2026-12-31: the user wants it as an issue for later: posted as #443 (draft 06).** Until then callr and future stay optional (Suggests): user, 2026-12-31 |
| Maintenance release 0.2.5 | Trial with RTMB 3.0 and TMB 1.9.27 done 2026-12-29 (`orchestration/opal-rtmb-3-trial/results.md`): 0.2.4 and `dev` give the same results, so none is needed (the user had said to wait for the trial). If one comes later: cherry-pick from `dev` |
| `renv.lock` to RTMB 3.0 and TMB 1.9.27 | At the next refresh of the benchmark baselines or when stage 1b closes, in a pull request of its own |
| Weekly check with the newest CRAN packages | *(proposed, for the user)*: CI restores `renv.lock`, so it never runs what a new user installs. A schedule runs only from the default branch |

## Later stages

* **With the user, before stage 9:** what blue shark needs from the initial state over one cycle, and MSY for two sexes (DESIGN section 11).
* **#305 and #384 (stage 5; growth and M in stage 8):** forms registered from a user's script (`opal_register_form()`, working name), then contributed to opal; tutorial for users and agents (user, 2026-12-23). #391, growth from length and SD at age, is decided with it.
* **Stage 5, selectivity by age times length (#417, Gemini):** `available` has to be multiplied by the part at age before the key, and only the part at length after it.
* **Stages 5 and 6, growth within a step (#417, Gemini):** one accumulator per fleet and step is exact only while all pulses of a step share one key; then one per biology, or accumulation at length.
* **Stage 5:** the joiners of the double normal (age-based curves in quarters and in years differ by up to about 0.015 with the peak inside the age range, without a bound when it is at the last ages); conditional draws for correlated deviations with fixed elements.
* **Stage 6:** penalty for catch not taken under `"pope"`; two hand-worked tests wait on fork branch `tmp-298-spec-tests`: **keep it.** **Stage 7:** order of spawning and settlement at one fraction; whether the youngest class counts in spawning output (same default as in #299, to be confirmed).
* **#365, #406 (MCMC):** scales that respect natural limits (steepness on 0.2 to 1) and proper priors before sampling without bounds; whether a prior records who wrote it (a user's prior equal to a default moves with a new start); whether a run that has not converged always fails the check when all chains start at one bound.
* **#378, after stage 1b:** `opal_setup()`'s checks as a table of rules, one file per phase; the fitting code; `one()` in `.opal_parameter_spec` becomes `single_value()` (user, 2026-12-23).
* **Stage 11b, deviations of the initial numbers at age (found 2026-12-28):** one per age class for all partitions (`init_rdev_a`). Right for sexes and morphs, perhaps not for areas. No entry in DESIGN or CONFIG-SPEC yet: put it in with the curves-by-partition pull request, as an open question *(proposed)*.
* **From Gemini's review of #301 B1 (2026-12-28):** B2: does the order of rows in a configuration change `identity$target` where fits are compared (kept so in B1); the settings of RTMB after a build (R8, `test-spec-301-settings.R`). #309: the checksum warning comes three times with `opal_read(rebuild = TRUE)`. #384: `.opal_setup_message_random_bounds()` stops for a random parameter that only a registered form declares.
* **Test-time table (from the milestone 1 session, 2026-12-28):** `tests/testthat/_test-times.csv` has no rows for `test-engine-length-within-age.R` and `test-spec-length-within-age.R` (425). Take them in with the rows of the next pull request's own new files, from the `test-times` artifact of its first CI run. The row of `test-engine-partitions.R` went in with `301-fits`; next: `test-values-v7.R`.
* **When this branch goes to `main`:** CLAUDE.md names the milestone 1 list as the current one; point it here.
* **From the design check of the new engine (`orchestration/opal-engine-design-check/report.md`, sections 3 and 5): each is a decision for the user when its stage starts, one at a time.** 11a: `sex_ratio` beside a sex partition (recommended: refuse it). 11b: one removal event per area for the cap (recommended); the initial state with movement (recommended: solve the equilibrium). 10: observations inside an interval of continuous F (recommended: numbers at the fractions asked for); Newton steps as a setting, default from a test at high F. Its section 3 is reading for the author of each stage.
* `rdev_y` becomes `rdev_est` with #361 (ENGINE-SPEC). **User, 2026-12-30: renamed**, on the new engine only, in a small pull request of its own after B3 and before part C (so that draws are stored under the new name). For #301 B3 either way: estimates are named from the configuration's table, the engine's name stands in one place.
* **From Gemini's review of the curves by partition (2026-12-28).** Stage 8: `.opal_setup_message_grid_short()` looks at the first biology only. #384: the bins of weight samples compute the length-weight relationship themselves and not through the registry of forms.
* **Reviews of #296:** selectivity versions across stages 5 and 11a; survival deviations by age and step (ENGINE-SPEC 13.2).

## From #301 part B2 and the review of #377 (2026-12-29)

* Part D: `opal_from_legacy()` drops a catch of -1 without a message (`wcpo_bet`, fleet 12, step 265); the import should say so.
* #308: `npo-bsh` O2 is imported but `opal_setup()` stops on a selectivity `start` of 0 (as -Inf on the engine's scale 0.2.0 accepts it).
* Part B3: take the original of the spec test "two indices have each their own q and bounds", with `opal_estimates()`.
* Part B3: one list of quantities for estimates and comparisons on both engines, as the checks have. Part C: grid and profile points with nothing free are evaluated, not fitted. #303: derived quantities on a tape change the stored identity of an object: a second tape? #309: message code that turns the engine's tables back into names of 0.2.0's data (`R/lambdas.R`, `R/bias-adjustment.R`).
* #308: with several catch pulses of one fleet in a step, the removal tables of `opal_report()` and the message on catch not taken need the fraction or the event beside step and fleet (Gemini on B2).
* 0.2.0's engine: when a configuration has no `initial_bias_adjustment` rows, the warning at the start of a fit advises a `parameter_values()` call that stops, and hides the note with the recipe that works. B2 fixes it for the new engine (`.opal_bias_value_advice()`); use the same lines for configured objects of 0.2.0, texts only.
* **With the pull request that makes the new engine the default:** the default preset's value of `length_grid_tails` becomes `"accumulate"` (user, 2026-12-30; one place: `.opal_preset_length_grid_tails` in `R/opal-config.R`), with a NEWS entry, the help of `opal_config()` and the articles whose fits change.
* Stage 11a: `setup_dispersion_missing` prints `weights()` without `group`, which fails for likelihood rows by partition group. Stages 8 and 11a: the checks of weight composition bins skip models with several `length_weight` versions (Gemini on #427, 7 and design 2).
* #301 C: a fit taken out of `opal_profile()` with `prior_mapped_only` and a fixed `sigma_r` has its prior on `sigma_r` switched off, so `opal_tune_sigma_r(method = "ss3")` leaves it out without a word (Gemini on #377, 11).
* `_test-times.csv`, with #301 B3: rows of `test-values-v7.R` (63.17, 63.04, 327), `test-spec-301-check.R` (7.12, 7.09, 80), `test-spec-301-fit.R` (4.98, 4.95, 119), `test-spec-301-order.R` (2.23, 2.22, 55), `test-spec-301-phases-profile.R` (1.91, 1.9, 40) and a new one of `test-object-v7.R` (88.8, 88.71, 275), CI run 52696246912. Two tests of `test-object-v7.R` (rounding of Dirichlet-multinomial samples; samples without catch) take 70 of its 90 s: look whether smaller models do.
  And from opal pull 436 (run 52811916441, artifact 18269521209): test-opal-setup-gaps 28.91, test-opal-setup-fuzz 72.63 (stored 93.61, 709 checks; now 1,195).

## From the check of the plan (2026-12-30, `prs/plan-check/`)

* **Rename `rdev_y` to `rdev_est`** (user, 2026-12-30; next after #301 B3): parameter list, map, random set, phases, bounds, stored fit of the new engine; `opal_from_legacy()` and the import of `random = "rdev_y"` translate; `"rdev_y"` in a call on the new engine stops with a message that names `rdev_est`. Today's engine keeps `rdev_y` until #309. ENGINE-SPEC R33: "decided 2026-12-30" for the name. Vignettes and case studies change when they move to the new engine.

* **When the new engine becomes the default** (date parked): `length_grid_tails = "accumulate"` and `catchability_unit = "uncentred"` in the default preset; `config_format` step with migration; vignette caches and help; tests and benchmark harness that use the old call form.
* **Changes of the stored form, to be complete before that:** #302 (unit, format), #304 (setting), #308 (`biology_timing` for the start of a step), #360 (`min_age`), #361 (deviations per year), #303 (Hessian, outputs), #351's test (scale of the deviations, `cap_eps`).
* **#311 (user, 2026-12-30): the new tables take the names `get_recruitment()` and `get_selectivity()`.** The two functions of today's engine become internal under other names in the same pull request and go with #309. To change with them: `R/model.R`, `R/dynamics.R`, their tests, `vignettes/io-yft-ss3-comparison.qmd`, `dev/vignettes/lf_benchmark.qmd` and `profile.qmd`, `_pkgdown.yml`, `.github/copilot-instructions.md`, the list in `test-spec-301-gate.R`; NEWS. ENGINE-SPEC R44: names "decided 2026-12-30".
* **Growth of the bundled Opakapaka example, one year ahead: corrected in a pull request of its own right after #360** (user, 2026-12-30; #433, 27 to 30 January). Tests that compare engines or versions keep a fixed copy of today's inputs.
* #361 + #373: setup of the map, b by estimation mode as one function that #281 calls, `simulate()` with shared values, the port of `opal_bias_adjust()`, `methot_taylor_ramp()`, `opal_tune_sigma_r()`, the two points left from #377, the scale of the deviations as one switch.
* #303: outputs given when the tape is made, not in the stored inputs; the covariance stored once with its validity, for #310, #397, #398, #314. #362: data curvature. #314: Schur complement. #340 B after #351's test.
* #309: before the work, a list of every exported function (keep, internal, remove), the bundled data and stored files. `opal_as_tmbfit()` leaves with it.
* Part C: gate labels (`get_cor_pairs` with #310, `plot_composition` with #311).
* Default fecundity at age left behind by a change of growth or length-weight (found with #304; older): #435 (posted 2026-12-30; text `issue-draft-05-default-fecundity.md`); with #360, which changes the same code. Stages 8 and 11a: with several versions of fecundity, growth or length-weight the default is not recalculated by `setting()`.
* Rows of the parameters table that share a value but have two different `init` are accepted by `opal_setup()` (seen with `init_from()`, #301 B3, N2): which one counts is not said. Check and refuse or say; with #361.
* `init_from()` and fixed values: **user, 2026-12-31: keep them by default, option to replace, both in the help with minimal examples** (`prs/361-deviation-map/decisions.md`).
* From Gemini's review of #304: (a) the day the new engine is the default, `summary()` of a configuration saved before #304 must show `length_grid_tails = "renormalise"`; (b) #301 C: `opal_check(scope = "mcmc")` runs a stored fit of the new engine without `.opal_check_engine_inputs()`; (c) #435: can the default fecundity be kept at length also with as many bins as ages (the table has a `basis`)? Then the recalculation in `setting()` and its message go.
* `_test-times.csv`, with #301 B3 or the rename: rows from opal pull 434's run 52794368846 (artifact test-times 18264235516): test-tune-sigma-r-inputs 36.92, -messages 33.63, -no-estimate 22.7, -search 1.26, -warnings 20.53, test-tune-sigma-r 19.43.
  And from opal pull 436 (run 52811916441, artifact 18269521209): test-opal-setup-gaps 28.91, test-opal-setup-fuzz 72.63 (stored 93.61, 709 checks; now 1,195).
* #435, from #304: with `ss3_approximation` or multipliers of k, a direct edit of cfg$settings$length_grid_tails leaves the old default fecundity without a message.
* From Gemini's review of #301 B3: (a) `opal_compare()` does not see values exchanged between two times within one step, nor another time within the step (should be a note); (b) stage 11a: `opal_data_weights()` and the tables of the objective read the first dispersion, distribution and `sigma_r` only.
* Part C of #301: `opal_multistart()` and `opal_jitter()` must not calculate the outputs of every start (from #303).
* #310, from the review of #303: with random effects projections need the joint precision of fixed and random effects at the modes; `.opal_fixed_covariance()` gives the fixed ones only. *(proposed)*: projections and correlations with the fit's uncertainty also stop when the fit is more than 0.01 standard errors from its optimum.
* #301 B3, known gap: legacy preset, weight samples with a size range on bins that are a part of the model's weight bins: `opal_compare()` can miss a difference in the rule for the tails, or report one that is none. Goes with the 0.2.0 rule for weight bins; look again with #309.
* #361, study finished 2026-12-31 (`prs/361-shared-deviations/report.md`): one formula for shared and weighted deviations; legacy preset gets b = 1/m - SE^2/sigma_r^2 and the refusal goes *(proposed)*; the SE of a deviation at a bound is taken as if it were not there *(proposed)*; `opal_tune_sigma_r()` counts a shared deviation once. Not tested: the bound rule with shared deviations and in `opal_tune_sigma_r()`. **User, 2026-12-31: b follows the weight, no extra option** (`decisions.md`). Build after the rename; the study's session builds it.
* #361: `fit_sigma_r_estimated` (a penalised fit that estimates `sigma_r`) says nothing on the new engine: goes with the port of `opal_tune_sigma_r()`.
* `opal_compare()`: the printed list of rules that differ should have `length_grid_tails` (found on the two merged branches of pulls 437 and 438): one entry in `.opal_rules_v6` (`"renormalise"`) and in the rules of the new engine, with a test. Goes with C1 of #301 after both are merged.
* `_test-times.csv`, newest rows: run 52993655112 of opal pull 439 (artifact 18346885298); it replaces the lists above.
* #310, from Gemini's review of #303: the records of a walk over a part of the events leave earlier places NULL (`spawning_output`, `vulnerable`, `recruits`), where the matrices have NA. Settle when projections read them.
* #306: article `assessment-tools` (`opal_profile(assessment, "log_B0", ...)`): readable names when it moves to the new engine (decided 2026-12-31).
* Names: pull request of its own after #301 C1 to C3 (`prs/301-parameter-names/decisions.md`).
* `opal_baseline`: its own fit fails the check `harvest_penalty` (1e-4 to 3e-4 against 1e-10), on both engines, so nearly all points of a profile do too (#301 C1). Is the limit right for a model that touches the harvest cap a little? With #351 (scale of the penalty).
* #361, from the review of C1: `.opal_profile_estimate()` matches the column `label` only; with one estimate for several years it must match `also` too, and `pinned` and "Held by a profile" name all of them. With a test.
* #303, nit N9: with one partition, the default table plus a by-partition `numbers` row is refused although the total row has `adreport = FALSE`. With the next change of `R/opal-outputs.R`.
* Case study `npo-bsh`: the stored opal fit O2, which fails its check, is not at its best optimum: another start gives an objective 0.47 lower, B0 466,101 instead of 545,880 and depletion 0.697 instead of 0.747 (worker of #360, not checked by me). To redo when the case studies move to the new engine (#306).
* Checkpoints for `opal_grid_mcmc()`: none; an interrupted run loses what it has (#301 C3). With #365 or later.
* #411 on today's engine, numbers for the user's decision (#301 C3): with the option 170 of 212 numbers of a small check differ in the last digits (at most 8e-15), building takes 1.4 s instead of 10.3, memory about a quarter.
* #406: with bounds the chains start in the wrong place on both engines: Opakapaka at log B0 21.995 for 8.41 (objective 27,142 against 1,832); they are back within 150 warm-up iterations, with the same posterior (#301 C3, review B). The repair is one line but rests on a fault of StanEstimators 0.4.0: report it there first.
* #406, from #301 C3: a finite bound on one side only makes sampling fail (the start is read on the unbounded scale); a trial that gives the transformed starts through `init` works on Opakapaka. The fault is in StanEstimators 0.4.0: a report to its authors can be drafted for the user.
* #433: a corrected Opakapaka data list is still an import: its example needs the two `parameter_values()` calls after `opal_from_legacy()` to be without the message on growth ages (#360).
* **Pre-releases (user, 2026-12-31): 0.2.9003 when #301 is finished, 0.2.9005 when tables, plots and projections work on the new engine** (README, "Waves"). DESIGN 8.3 (table of periods) and 9 (row on the versions, "if there is one") get it with the pull request of 0.2.9003.
* Stage 11a, from Gemini on profiles: rows of selectivity by partition will be offsets, not natural values; `.opal_row_elements()` gives them the scale of the slot.
* Random effects, time against memory (#411, #301 last part; Opakapaka, two hosted machines): compression of the Hessian makes a gradient 1.9 to 2.7 times slower on either engine, a fit of the new engine (on) takes 87 and 269 s against 78 and 130 s of the 0.2.0 engine (off, as today), with 0.8 GB instead of 4.2. **User decides** when IO yellowfin is in: always, above a size, or a setting; and today's engine. Apart from that the new engine is 6 to 28% slower with random deviations (gradient tape 16% larger; suspected: the largest rate at age for the cap); study by the same worker after its pull requests.
* Random effects, memory (#301 last part, hosted runs): with compression the memory of a build does not depend on the number of random effects (Opakapaka 0.6 GB, IO yellowfin 1.4 GB). Without it, about 250 bytes for each operation of the tape and random effect (IO yellowfin: 40 deviations 8.9 GB, 75 fail at 14.5 GB); known before the Hessian is taped, so a rule by size is possible. A fit holds about twice the build. A gradient takes 1.5 to 2.8 times as long with compression.
* Fork branches to delete later (user): `301-benchmarks` (pushed by mistake; until its pull request takes the name), `tmp-301-benchmarks-runs`, `tmp-301-laplace`, `tmp-301-memory`, `tmp-301-c1-base`.
* `opal_config()` can find a useless start for cessation growth (lengths near 0), older than #360; `opal_setup()` now stops on it (SD is NaN). Needs an issue, or goes with #433.
* Speed with random effects, cause found (`prs/301-last-part/cap-study.md`): the largest harvest rate at age that the cap reads (254 to 262 ms a gradient on Opakapaka, 179 to 205 without the cap). No cheaper exact form found (two tried, both slower): it stays. Without random effects 0.46 against 0.38 ms.
* Random effects, **numbers complete for the user's decision** (#411): IO yellowfin with 256 random deviations: with compression a fit of the new engine takes 66 min and 2.7 GB (0.2.0 with it: not done in 80 min); without it both machines with 15 GB went down in the build (formula: 56 GB). Opakapaka with 75: formula 1.4 GB, build 2.0, fit 4.4 GB; fit 87 and 269 s with, 93 and 175 s without on the new engine. **User, 2026-12-31: always on in the new engine, with a setting to switch it off** (`prs/411-memory-setting/`). Today's engine: **user, 2026-12-31: stays as it is, with only a clearer message.**
* **Change of default to the uncentred q, from #302:** with omega 1 both units end at the same optimum from the default start on Opakapaka, io_yft, wcpo_bet and opal_baseline; the swordfish model (many optima) ends higher uncentred in 47 of 62 jittered starts (best 2,441.8 against 2,438.4 centred). Idea, not tried: the optimiser works in the centred q inside, while table, prior and bounds stay uncentred. Try before the default changes (#306).
* **`growth_first_age` of imports (#360, Gemini):** when the engine of 0.2.0 goes (#309), retire or clear it once both reference ages are given on the scale of `min_age`.
* **MCMC, both engines (review of 441):** if the density fails from some point inside a chain on, `opal_mcmc()` stops with "Stored MCMC samples must be a finite ...", without the cause. Forced by the reviewer, no real model known. Small; with #301's follow-ups.
* **Residual helpers outside `.opal_with_tape_settings()` (#411, Gemini 9):** `.opal_index_residuals()`, composition residuals and the one-step predictions make tapes with random effects directly; wrap them when #312 opens them to users.
* **Names (#309, Gemini on the names):** `.opal_all_parameter_names()` takes the parameters with a name of 0.2.0's engine; when that goes, take those that are not reserved, and users' own forms (#384). `opal_fit(verbose = 1)` and `opal_phase_records()` still show internal names.
* **Bias adjustment through weights of the deviation map (stage 7, #361, Gemini):** with several entries in a row of M, b of an event is the sum of squared weights times b of each estimate; `.opal_fit_bias()` then needs the event in its key.
* **#444, averaging over q with random effects (draft 07):** decided 2026-12-31; after #302, before #306.
* **Index residuals with an averaged q without a prior (#444, Gemini 8; for #312):** the first observation of each q has a flat predictive density; `.opal_index_residuals()` walks 40,000 steps and calls it an outlier. Keep it out, with its own reason ("informs catchability").
* **A distribution per fleet for compositions on the new engine:** the engine can, only `opal_setup()` refuses it (an unfinished part of #300, ENGINE-SPEC section 1). Brief `prs/likelihood-per-fleet/brief.md`, after the usability fixes.
* **Opakapaka example: the indices have no observation error** (residual SD 0.018 for 0.1 assumed), so no example shows an ordinary index fit. With #433.
* **Selectivity at length within an age (#417) against SS3 for Opakapaka** (2027-01-01): spawning biomass of the new rule is 1.06 times SS3's operating model and 1.15 times its estimation model, of the average rule 0.98 and 1.06; one data set, SE 4 to 6%, the operating model within two SE in 74 of 75 years. Not settled by this: SS3's estimation model has growth platoons. The right comparison, `opaka_truth$em_no_platoon`, is an empty list in the package though its help describes it: the lead may have it; then run `prs/new-engine-article/ssb-against-ss3.R`. Data and help with #433, comparison with #306. The definition of SS3's spawning biomass is not checked.
* **IO yellowfin: 69 of 1,114 length samples are in quarters without catch of their fleet** (fleets 10, 12, 13; 8% of the sample size). The legacy preset compares them with equal proportions, so they inform nothing (`composition_no_catch` warns; the default preset is not affected). As snapshots: B0 -1.3%, final depletion 0.323 for 0.329, objective 540 lower. A question to the data for the IO yellowfin case study (#306): catch missing, or samples in the wrong quarter?
* **#361, when it is merged second to the usability fixes:** `opal_bias_adjust()` has its own `newton_steps = 5L` (`R/bias-adjustment.R`), then for 0.2.0's engine only (rule R63).
* From the article's findings, not done: a fishery without compositions gets a selectivity estimated from its prior alone and nothing says so (8); storing draws without the warm-up (10); long message lines (12).
