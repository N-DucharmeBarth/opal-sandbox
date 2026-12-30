# Open items

**No longer kept.** The current list is `orchestration/opal-stage-1b-2/OPEN-ITEMS.md` (since 2026-12-28).

One list, so that nothing depends on a session's memory. Gone through line by line on 2026-12-27 at the close of stage 1a: finished lines are in this file's git history. Each line was checked against `dev` c71174c9 where that was possible. A line goes only when its "done when" holds.

**Owner from the merge of the sandbox pull request on: the second stage 1b session** (session_01DnfY2KUwgJr7JGMH87kaQa), except for the first table. How stage 1a closes is in `CLOSE-OUT.md`.

## Close of stage 1a (milestone 1 session)

Done on 2026-12-28 but for two steps of the user: merge of the sandbox pull request 40, then `schedule/delete-merged-branches.sh`.

## Stage 1b, by issue

| Issue | Item | Source |
| --- | --- | --- |
| #301 | Remove what holds `setup_dirichlet_zero` back (restart in `R/engine-records.R`, handler in `R/opal-setup.R`) | #300, triage of Gemini |
| #301 | `io_yft_makeadfun` into the timing check of pull requests when the benchmarks run on the new engine, after several hosted runs on equal code pass (user, 2026-12-27) | PR 423 |
| #301 or #306 | Article `io-yft-new-interface.qmd`, line 221: "rounds the counts" is wrong once the new engine is the default | PR 419 |
| #301 | Memory option of TMB for random effects: put back after use, also after an error and in parallel workers; same values and SEs; ask the user about today's engine | #411 |
| #301, #300 | The guide to the SS3 converter says that the Dirichlet-multinomial has its constant on the predictions only: check the wording against R54 | #320 |
| next pull request that adds or removes test files | Rows of `test-engine-length-within-age.R` (3.3 s) and `test-spec-length-within-age.R` (4.6 s) into `tests/testthat/_test-times.csv`, from its own `test-times` artifact | Copilot on PR 426 |
| #361 | With a lambda on random recruitment deviations their simulated SD is sigma_r / sqrt(lambda), but the bias adjustment uses sigma_r: at lambda 0.25 and sigma_r 0.6 the simulated mean recruitment is 1.72 times the curve. Follow the weight, or warn? **User decides when #361 starts** | #300 |
| #361 | Bias adjustment of deviations shared by several steps or ages, derived and tested; then lift the refusal of 0.2.4. Shape of the value of `methot_taylor_ramp()` | ENGINE-SPEC |
| #361 | `opal_bias_adjust(form = "ramp")` sets b = 0 at a step on its bound; the ramp's own value would stop the jumping between refits | Gemini on 0.2.4 |
| #361 | A model ported from a fit without bias adjustment keeps an adjustment of 1 without a word (albacore 14,312 against 5,785 at the old estimates): R33 to R36, or a sentence in the porting help | #320 |
| #373 | `init_from()` does not carry an adjusted bias adjustment | #361 |
| #377 | `opal_tune_sigma_r()`, both methods, updating between refits the default, objective unchanged; message when a penalised fit estimates sigma_R directly (user, 2026-12-23). May start: 0.2.9001 is out | `prs/sigma-r-penalty/results.md` |
| #302 | Default prior of the uncentred q, SD 5: test it on real models | ENGINE-SPEC R38 |
| #310, #397 | Projections and correlations stop at a bound or a bad Hessian (user, 2026-12-24) | `prs/388-no-standard-errors/projections-check.md` |
| #311, #398 | Complete parameter table and one-page fit report; `get_par_table()` goes with 0.3.0 (user, 2026-12-24) | `issue-draft-43-fit-report.md` |
| #311, #389 | Arguments of the plots | #320 |
| #312 | Composition residual wrong and shown when two values of the random effects fit about equally well (-11.0 for -1.18; none of 1,341 with one recruitment deviation). Look at several deviations; try a second start as a check for large residuals; say it, and the cost per bin, in the help of `opal_osa()` | `prs/300-likelihoods/check-final-head.md` |
| #312, #390 | Selectivity messages; with them: the default start of a double normal is on the grid edge when the largest count is in the first length bin, and `opal_setup()` refuses its own default | #299, Gemini |
| #340 B | Full MCMC draws on fork branch `tmp-340-reference-results` (69845702): **keep** until part B is done, then ask the user to delete it before #309 (user, 2026-12-27) | #340 |
| #363, #403 | `simulate()` of 0.2.x: no length data when one fleet's samples are switched off; lambdas and penalties ignored; the fraction of a sample size cut off. The new engine is right in all three; keep that in `opal_simulate()` | #340, #300 |
| #363 | `RTMB::checkConsistency()` in fast mode stops on an object with priors | #340 |
| #309 | `inst/extdata/assessment_example.rds` has the old `include` flag: made again with the v7 rebuild | #357 |
| #306 | Credits for the design ideas from WHAM, SPoRC and CASAL2, which the README names without details (the user says which, some time) | credit audit |
| #306 | Credits of group B of the inventory: each row credited, or found to be opal's own | `prs/credit-audit/inventory.md` |

## No issue yet, small

| Item | Proposal |
| --- | --- |
| `R CMD check` notes `head()` and `tail()` without an import (`R/composition-schemes.R`) | one line in `importFrom(utils, ...)`, with the next small pull request |
| The fit in `dev/vignettes/bet.qmd` is not converged (largest gradient 0.74, 10 parameters at bounds) | look at it when the article moves to the new engine (#306) |
| `pkgdown.yaml` on `main` still has the `release` trigger, which can cancel the site build after a release | goes with 0.3.0; until then dispatch `pkgdown.yaml` on `main` after a release |
| TMB 1.9.27 and RTMB 3.0 are on CRAN; `renv.lock` has 1.9.25 and 2.0 | try opal with them: reference tests, memory of the Hessian, `opal_osa()`, the trace text that the residuals of #300 read |
| kaskr/adcomp#428: TMB ends its walk at a NaN without a message | if TMB says yes, prepare the pull request (`posting-2026-12-24/gemini-review-tmb.md` has tested lines); when TMB warns, use the warning |
| `test-osa-random-effects.R` takes 377 s in the CI, the slowest file by far (residuals of the 0.2.0 engine, #393) | shorten with the same care as #300 (PR 424), or let it go with `opal_osa()` on the new engine (#312, #309) |
| Coverage job of the CI: about 70 minutes, decides how long a pull request waits | after the shorter tests of #300, measure again; it runs the extended tests |
| Parallel runs of slow functions (`opal_osa()` with random effects, `opal_multistart()`, `opal_profile()`, `opal_grid()`): an idea of the user, 2026-12-24 | investigate after stage 1b: one argument `cores = 1`, base R's `parallel`, Windows, memory per core, the same result for any number of cores |

## Later stages

* **With the user, before stage 9:** what blue shark needs from the initial state over one cycle, and MSY for two sexes (DESIGN section 11).
* **#305 and #384 (stage 5; growth and M in stage 8):** forms registered from a user's script (`opal_register_form()`, working name), then contributed to opal; tutorial for users and agents (user, 2026-12-23). #391, growth from length and SD at age, is decided with it.
* **Stage 5:** the joiners of the double normal (age-based curves in quarters and in years differ by up to about 0.015 with the peak inside the age range, without a bound when it is at the last ages); conditional draws for correlated deviations with fixed elements.
* **Stage 6:** penalty for catch not taken under `"pope"`; two hand-worked tests wait on fork branch `tmp-298-spec-tests`: **keep it.** **Stage 7:** order of spawning and settlement at one fraction; whether the youngest class counts in spawning output (same default as in #299, to be confirmed).
* **#365, #406 (MCMC):** scales that respect natural limits (steepness on 0.2 to 1) and proper priors before sampling without bounds; whether a prior records who wrote it (a user's prior equal to a default moves with a new start); whether a run that has not converged always fails the check when all chains start at one bound.
* **#378, after stage 1b:** `opal_setup()`'s checks as a table of rules, one file per phase; the fitting code; `one()` in `.opal_parameter_spec` becomes `single_value()` (user, 2026-12-23).
* **Reviews of #296:** selectivity versions across stages 5 and 11a; survival deviations by age and step (ENGINE-SPEC 13.2).
