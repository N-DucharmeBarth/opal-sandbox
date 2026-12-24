# Open items across all work streams

The steps to close stage 1a and 0.2.4 are in `CLOSE-OUT.md`.

One list, so nothing depends on a session's memory. Checked at every merge and at the start of each wave. Remove a line only when its "done when" holds. Last audit: 2026-12-22, at the wave 3 close-out. Finished lines are in this file's git history.

## With the user

| Item | Done when |
| --- | --- |
| What blue shark needs in April from the initial state over one cycle (stage 9) and MSY for two sexes | decided after 0.2.4 (DESIGN section 11) |
| #351 (not urgent): a fleet whose selectivity finds almost no fish loses its catch without a penalty under the default preset. Proposed: the penalty covers it; until then #299 reports it | 1b orchestrator, 2026-12-24 | decided and in #351 |
| #388: random effects keep standard errors that leave out the fixed effects' uncertainty when the user asks for them (`ignore.parm.uncertainty = TRUE`), with a message (my ruling 2026-12-24) | `prs/388-no-standard-errors/review-2.md`, 4 | user has seen it |
| #340: prior on sigma_R in the reference fits: lognormal, centre 0.6, SD 1 on the log scale (worker's default, in use) | `prs/340-random-effects-reference/` | user has seen it |

## With the top-level orchestrator

| Item | Where it is now | Done when |
| --- | --- | --- |
| **#320**: final run done 2026-12-24 (every stored fit stage 1a can express replicates; nothing wrong). Left: article PR (branch `320-article-named-outputs` e7253c24) rebased on #379 (both change the article), with the second pass (albacore verb build: is the change of the recruitment deviations now said?), in one PR | `replication/summary.md`, `prs/320-article/` | milestone 1 closed |
| `vignettes/io-yft-new-interface.qmd` shows `opal_estimates()` and `plot_composition()` by name (Gemini review of #348, question 3) | with #320 | in the vignette |
| Benchmark baseline refresh: several measures improved beyond tolerance | CI messages on `dev` | decided and, if needed, run |
| Slower than the three files of the clean-up PR (dev b7be73e9): `test-opal-legacy.R` 190 s, `test-opal-setup.R` 172 s, `test-opal-baseline.R` 162 s, `test-opal-setup-fuzz.R` 110 s; the clean-up worker profiles them only | test-times artifact, run 51432822686 | user decides on a second PR; test integrity comes first (user, 2026-12-23) |
| Versions (user, 2026-12-23): `dev` 0.2.9000 from the `main-into-dev-0.2.4` PR; stage 1a is a pre-release from `dev`, 0.2.9001, tag `v0.2.9001`, when #320, #379 **and `main-into-dev-0.2.4`** are merged (so that it has everything of 0.2.4: #338, the fixes from the Gemini review of 0.2.4); next `main` release 0.3.0 after stage 1b; 0.2.5 and up stay free for maintenance | 0.2.4 orchestrator told | in DESIGN sections 8.3 and 9 and CONTRIBUTING; tag made |
| DESIGN rows and questions of the audit of 2026-12-23 | fork `tmp-design-audit-rows` ce8436a8; 0.2.4 orchestrator told | merged with `main-into-dev-0.2.4` |
| Benchmark case `bet_fit` starts at the optimum and measures no fit; articles are rendered on every push, forks too; the coverage job has no times per file | same, L25 and L27 | with the baseline refresh |
| **Decided by the user 2026-12-24: into 0.2.4 with #393.** Index residuals of random-effects fits are cut off near 3.5 to 3.9 (exact 5, 6 and 8 come out as 3.50, 3.49 and 3.93; reproduced), no warning. Into 0.2.4 with #393 (recommended; about one line, own commit, same Gemini review) or later? | `prs/osa-random-effects/check-index-cap.R`; 0.2.4 orchestrator | decided; in #393 or an issue of its own |
| **Decided by the user 2026-12-24: A, keep them, with the warning** (unlikely in practice: analysts wait for a final last year). Should `opal_config()` keep incomplete first and last model years by default? With an October start, 200 t a year gives 150 t in the first and 50 t in the last year. A: keep them, with a warning that names the years (built, goes ahead); B: only years the catch covers in full, own PR (CONFIG-SPEC 4.2) | 1b orchestrator, 2026-12-24 | answer recorded in CONFIG-SPEC |
| **Decided by the user 2026-12-24: A, the youngest class counts neither in B0 nor in the walk (legacy preset unchanged); shorter steps for early maturity; same default to be confirmed for stage 7.** B0 when the youngest age class spawns (#299). Its spawning output counts in B0 but never in the yearly walk, so an unfished stock settles below B0 (at most 6e-7 in the bundled models; 52% of B0 in an extreme example). A (recommended): leave that class out of B0 under the default preset, legacy unchanged; B: 0.2.0's rule with a setup message above 0.1%. Built as 0.2.0 until then | `opal-stage-1b/prs/299-engine-core/design.md` section 12 | in ENGINE-SPEC (R23) and DESIGN |
| **#388** (standard errors that are missing or not valid, no message; stage 1a), started 2026-12-24 | `prs/388-no-standard-errors/` | merged |
| **Decided by the user 2026-12-24: stop with a message, as #388.** The rule of #388 in `project_dynamics()` and `get_cor_pairs()`: confirmed by running (B0 at a bound: spread of projected biomass 1.5 to 1.8 times that of the refit with it fixed; half the draws beyond the bound; no message) | `prs/388-no-standard-errors/projections-check.md`, `issue-draft-42-projection-uncertainty.md`, `schedule/post-projection-issue.sh` | #397 (posted 2026-12-24, milestone 1b); built with #310 |
| From the #320 final run, posted 2026-12-24: #389 plot arguments (stage 1b, with #311), #390 selectivity messages (stage 1b, with the fit summaries), #391 growth from length and SD at age (no milestone; decided with #384 after the engine) | the issues | taken up there |
| Complete parameter table (standard errors, bounds, gradient, index, fixed ones as an option) and a one-page fit report, both wanted by the user 2026-12-24; `get_par_table()` goes with 0.3.0 (user, 2026-12-24); stage 1b with #311 | `issue-draft-43-fit-report.md`, `schedule/post-fit-report-issue.sh` | **#398** (posted 2026-12-24); built with #311 |
| **#340 part A**, started 2026-12-24 (user): penalised, Laplace and MCMC fits of IO yellowfin on the 0.2.0 engine; board dates with `set-dates.sh` | `prs/340-random-effects-reference/` | merged before #309 |
| Fork: 118 merged branches to delete (`schedule/delete-merged-branches.sh`, checks each branch is unchanged); the unmerged finished `tmp-*` branches after a look at what later stages can reuse (engine prototypes, study branches) | `schedule/merged-fork-branches.tsv` | run by the user (fork login) at the close of stage 1a |
| Which design ideas came from WHAM, SPoRC and CASAL2 (the user says some time; not blocking) | README names them without details | in README or DESIGN |
| Credits, rest of group B (code that the new engine replaces, and design elements): sources written with #299 to #306 | `prs/credit-audit/inventory.md` | each row credited or found to be opal's own |
| SS3 converter and its guide say that opal's Dirichlet-multinomial has its constant on the predictions only | with #300 | in the guide |
| #379's message "the default prior moved" is about 300 characters and comes once per `parameter_values()` call: 34 of them on the swordfish build hide the bias messages. Proposed: one short line per call | `replication/summary.md`, second pass | branch `prior-moved-message` (clean-up worker, 2026-12-24) merged |
| A model ported from a fit without bias adjustment: nothing says that the estimated deviations keep an adjustment of 1 (albacore 14312 against 5785 at the old estimates) | same | the stage 1b rules for b (ENGINE-SPEC R33 to R36) cover it, or a sentence in the porting help |

## With the 0.2.4 orchestrator

| Item | Where it is now | Done when |
| --- | --- | --- |
| #338: port to `main` | on `dev` | released in 0.2.4 (in the release branch a582724a, done with the merge of PR 392) |
| `opal_check()` message on the bias adjustment says 1; for a deviation shared by m steps it is 1/m | PR 370 or the release PR | corrected (in the release branch a582724a, done with the merge of PR 392) |
| `_test-times.csv` rows of 370, 372, 374 | release PR | added (`main` has no such file; with `main-into-dev`) |
| Help of `opal_profile()` and `opal_mcmc()`: the infeasible-catch penalty adds the fleets' rates and can set the lower limit of B0 | proposed | in the release PR or declined (in the release branch a582724a, done with the merge of PR 392) |

## With the stage 1b orchestrator

| Item | Where it is now | Done when |
| --- | --- | --- |
| Default prior on the uncentred q, SD 5: ENGINE-SPEC R38 and DESIGN section 9 | with the Gemini findings on #296 | in the #296 PR; tested on real models in #302 |
| #361: bias adjustment of deviations shared by several steps or ages, derived and tested; then lift the refusal of 0.2.4. Return shape of `methot_taylor_ramp()` | ENGINE-SPEC | in the #361 PR |
| **#377, decided by the user 2026-12-23**: one optional function `opal_tune_sigma_r()` (name chosen by the user) with both methods, updating sigma_R between refits (default) and the Stock Synthesis weighting; opal's objective unchanged; a message when a penalised fit estimates sigma_R directly. Issue text rewritten (`issue-draft-38`, `schedule/update-377.sh`). ENGINE-SPEC 13.2 and R33/R35, DESIGN: with the next ENGINE-SPEC change (1b orchestrator told) | study `prs/sigma-r-penalty/results.md` | issue updated; **the function starts once stage 1a (0.2.9001) is out** (user, 2026-12-23), before #361 and #373 if they are not there yet |
| Simulated multinomial samples (#300, #363): nearest whole fish still loses 7 to 11% of the total sample size on `opal_baseline`, where three quarters of the samples have an effective size below 1. Rounding up or down at random, with the fraction as the probability, is right on average. Differs from the user's decision (nearest), so it goes to the user | 0.2.4 orchestrator, `release/simulate-sample-sizes.md` | decided before #300 |
| #373: `init_from()` does not carry an adjusted bias adjustment | posted | with #361 |
| #300: when the default preset no longer rounds, `setup_dm_integerization` and the rounding sentences in the help of `weights()`, `prep_lf_data()` and `prep_wf_data()` apply to the legacy preset only | user's question on PR 382, 2026-12-23 | changed with #300 |
| **#380, decided by the user 2026-12-23**: new engine keeps both `tails` settings, `"accumulate"` the default, `"truncate"` drops fish outside the range on BOTH sides; today's behaviour only under the legacy preset. Current engine: a warning when `"truncate"` meets observed fish outside the range (small PR to `dev`, in 0.2.4) | study part 2; `schedule/update-380.sh` | warning in 0.2.4; the rest with #300; ENGINE-SPEC, CONFIG-SPEC 5.10 and DESIGN section 9 with the next docs change |
| **Decided by the user 2026-12-23**: the K multiplier rounding bug (on `dev` since #242, in no release) is fixed in the first #298 PR as its own commit, with a NEWS line | 1b orchestrator told | merged with #298 part 1 |
| **Decided by the user 2026-12-23**: a prior on a shared value counts once also under the legacy preset when the sharing comes from the user's own verb: an index split by catchability blocks or seasons (one extra SD), a selectivity mirrored with `by_mirror()`. Imports left as they are keep 0.2.0's count (R57) | #298 review, design questions 1 and 2 | ENGINE-SPEC R57 and DESIGN section 9 with the next docs change; built in #300 |
| **Decided by the user 2026-12-23**: effort creep follows time order for imported indices too, with a message on import when their rows are out of time order (results can then differ from 0.2.0) | #298 design, ENGINE-SPEC 3.4 | ENGINE-SPEC 13.1 and DESIGN section 9 with the next docs change; built in #301 |
| #365: a default prior is recognised by its values, so a user's identical prior moves with a new start (#379); decide when priors for MCMC are designed whether a prior records who wrote it | Gemini review of #379, question 4 | with #365 |
| #361: `opal_bias_adjust(form = "ramp")` sets b = 0 at a step on its bound; the ramp's own value would avoid the jumping between refits | Gemini review of 0.2.4, question 3 | decided with #361 |
| #300: a half-integer sample size can round the other way when an imported Dirichlet-multinomial model is recomputed (io_yft: 15 of 1114 samples). Goes away for the default preset with unrounded data | in `dev`, not released | legacy preset checked in #300 |
| **#393: `opal_osa()` with random effects gives wrong composition residuals** (all three likelihoods) and blank multinomial ones (all versions since 0.2.0); the check of 2026-12-23 looked only at finite values and was wrong to call it fine. Fix tested: whole-number support and no density above the remaining count | `issue-draft-41-osa-random-effects.md`, `prs/osa-random-effects/` | in 0.2.4 (user, 2026-12-24: the release is held for it), `dev` and #300 |
| `simulate()` ignores lambdas and penalties; shared random deviations are drawn separately | documented in PR 370 | decided with `opal_simulate()` (#363) |
| `inst/extdata/assessment_example.rds` has the old `include` flag | nothing reads it | regenerated with the v7 rebuild (#309) |
| Questions from the Gemini reviews: selectivity versions across stages 5 and 11a; survival deviations by age and step | ENGINE-SPEC 13.2 | answered there or in an issue |

## For later stages

* 0.2.x: `simulate()` cuts off the fraction of a multinomial sample size (34.99997 gives 34 fish on Opakapaka). The new engine rounds (#300, #363); a fix or a sentence in the 0.2.x help is for the 0.2.4 orchestrator to propose.
* Stage 5: the double normal's joiners (age-based curves in quarters and in years differ by up to about 0.015 with the peak inside the age range, and without a bound when the peak is at the last ages); conditional draws for correlated deviations with fixed elements in `simulate()`.
* Stage 6: the penalty for catch not taken under `"pope"`. Stage 7: order of spawning and settlement at one fraction.
* **Readability of the code around the engine** (user, 2026-12-17 and 2026-12-23; `gap-routing.md`), after stage 1b, no change in behaviour: `opal_setup()`'s checks as a table of rules (id, phase, check, message) and one file per setup phase. Already under way: the form registry (#297); the 0.2.0 adapter goes with stage 1b (#309). Added 2026-12-23, scope not yet looked at: the fitting code (`opal-fit.R`, `opal-object.R`, `opal-lifecycle.R`, 3,900 lines). Issue #378 (posted 2026-12-23), for after stage 1b; it was missing from this list and from DESIGN until 2026-12-23. **`one()` in `.opal_parameter_spec` becomes `single_value()` (user, 2026-12-23, on PR 383).**
* **#384, tutorial "Add your own form"** (user, posted 2026-12-23): for users and agents, selectivity, growth, stock-recruit, natural mortality; draft `issue-draft-40-add-your-own-form.md`, `schedule/post-own-form-issue.sh`. Selectivity part with #305 (stage 5), growth and M with stage 8. **Decided by the user 2026-12-23: forms can be registered from a user's script (`opal_register_form()`, working name), and contributed to opal as the second step.** DESIGN sections 8.2 and 9 with the next docs PR; ENGINE-SPEC: new process functions get a fixed set of arguments.
* **Running opal's slow functions in parallel** (user, 2026-12-24: an idea to investigate and build later; no issue yet, not part of #300). Candidates: `opal_osa()` with random effects (Opakapaka about 2.6 h, almost all of it re-solving the model), `opal_multistart()`, `opal_profile()`, `opal_grid()`; `opal_mcmc()` has `cores` already. First thoughts: one argument `cores = 1` (off by default, the user gives the number), base R's `parallel`, no new package. To investigate: Windows (RTMB's own `parallel = TRUE` uses `mclapply()`, which Windows lacks: background sessions instead), memory per core for large models, start-up time, the same result for any number of cores (random draws made first), what the new engine gains by itself.
* #365: scales that respect natural limits (steepness on 0.2 to 1) before MCMC without bounds.
