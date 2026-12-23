# Open items across all work streams

One list, so nothing depends on a session's memory. Checked at every merge and at the start of each wave. Remove a line only when its "done when" holds. Last audit: 2026-12-22, at the wave 3 close-out. Finished lines are in this file's git history.

## With the user

| Item | Done when |
| --- | --- |
<<<<<<< HEAD
=======
| Merge PRs 370, 371, 372, 374 when their checks are green | merged |
| Gemini review of ENGINE-SPEC (#296, 14d5618c), started 2026-12-22 | report pasted |
>>>>>>> origin/main
| What blue shark needs in April from the initial state over one cycle (stage 9) and MSY for two sexes | decided after 0.2.4 (DESIGN section 11) |
| Credit audit of existing opal code (below): scope | proposed by the orchestrator, agreed |

## With the top-level orchestrator

| Item | Where it is now | Done when |
| --- | --- | --- |
<<<<<<< HEAD
| **#348**, started 2026-12-23: worker, separate test author, memory cases and extended tests, Claude review, Gemini | brief written: `prs/348-fit-outputs-by-name/brief.md` | merged |
| **#320 starts as soon as #348 is merged**, whatever the date (user, 2026-12-22): replication on the finished interface; closes stage 1a | first runs in `replication/` | milestone 1 closed |
| Benchmark baseline refresh: several measures improved beyond tolerance | CI messages on `dev` | decided and, if needed, run |
| Small, from the reviews of 376: the second attach error of a random-effects fit has no class; `*_at_bounds` warnings lack `opal_condition`; the catalogue test should cover every condition id | `prs/config-spec-wave-3/triage.md` | done with #348 or posted |
| Versions (user, 2026-12-23): `dev` 0.2.9000 from the `main-into-dev-0.2.4` PR; stage 1a is a pre-release from `dev`, 0.2.9001, tag `v0.2.9001`, when #320 merges; next `main` release 0.3.0 after stage 1b; 0.2.5 and up stay free for maintenance | 0.2.4 orchestrator told | in DESIGN sections 8.3 and 9 and CONTRIBUTING; tag made |
| **Audit of 2026-12-23** (plan agreed by the user): three issues and nine comments to post, DESIGN rows on fork `tmp-design-audit-rows` | `posting-2026-12-23/post.sh`; `audit-2026-12-23/README.md` | posted; DESIGN rows merged |
| Outdated sentences in CONFIG-SPEC: status "draft until merged", 5.12a "after approval", section 2 on derived tables, `(s-1)/n_season` in two stage rows, 6.1 without `opal_estimates()`, `opal_data_weights()`, `opal_catchability()` | `audit-2026-12-23/milestone-lists.md` L26 | with the "silent changes" PR |
| Benchmark case `bet_fit` starts at the optimum and measures no fit; articles are rendered on every push, forks too; the coverage job has no times per file | same, L25 and L27 | with the baseline refresh |
| Sandbox: the epo-bet converter stores the month within the quarter where opal reads a calendar month | same, L29 | fixed or noted in the converter |
| #320 gaps and the remaining part 1 findings as issues of the last stage 1a wave: sorted while #348 runs | `replication/summary.md`, `handover-review/report-part1.md` | posted or marked as covered |
=======
| CONFIG-SPEC docs PR (decisions, lifecycle condition ids, Appendix A) | fork `config-spec-wave-3`, being written | merged |
| Workflow re-evaluation, project README, status update | being written | sent to the user |
| Benchmark baseline refresh: several measures improved beyond tolerance | CI messages on `dev` | decided and, if needed, run |
| #320 gaps and the remaining part 1 findings as issues of the last stage 1a wave | `replication/summary.md`, `handover-review/report-part1.md` | posted or marked as covered |
>>>>>>> origin/main
| Engine report and shared document repeat the wrong #364 attribution and have a stray comma in the intro | `engine-study-plan.md`, Claude Doc | both corrected |
| Board dates of #340 (reference fits by 12 February, before #309) | `schedule/dates.tsv` changed | `set-dates.sh` run by the user |
| Credit audit: which existing functions and texts of opal came from SS3, MULTIFAN-CL, papers or packages without a citation (user rule, 2026-12-22) | not started | issue or docs PR |
| SS3 converter and its guide say that opal's Dirichlet-multinomial has its constant on the predictions only | with #300 | in the guide |

## With the 0.2.4 orchestrator

| Item | Where it is now | Done when |
| --- | --- | --- |
| #369: message where rounding changes composition data | written, in review | merged |
| #338: port to `main` | on `dev` | released in 0.2.4 |
| `opal_check()` message on the bias adjustment says 1; for a deviation shared by m steps it is 1/m | PR 370 or the release PR | corrected |
| `_test-times.csv` rows of 370, 372, 374 | release PR | added |
| Help of `opal_profile()` and `opal_mcmc()`: the infeasible-catch penalty adds the fleets' rates and can set the lower limit of B0 | proposed | in the release PR or declined |

## With the stage 1b orchestrator

| Item | Where it is now | Done when |
| --- | --- | --- |
| Default prior on the uncentred q, SD 5: ENGINE-SPEC R38 and DESIGN section 9 | with the Gemini findings on #296 | in the #296 PR; tested on real models in #302 |
| #361: bias adjustment of deviations shared by several steps or ages, derived and tested; then lift the refusal of 0.2.4. Return shape of `methot_taylor_ramp()` | ENGINE-SPEC | in the #361 PR |
<<<<<<< HEAD
| Estimated sigma_R in a penalised fit: SS3 multiplies `log(sigma_R)` in the recruitment penalty by the sum of b (`sd_offset_rec`, SS_popdyn.tpl:62, SS_objfunc.tpl:759), opal by the number of deviations. No effect on the fit when sigma_R is fixed. Toy (#377, `prs/sigma-r-penalty/toy-sum-b.R`, true 0.6, SE of the data 0.1/0.2/0.3): opal's form 0.59/0.56/0.50, SS3's 0.60 each | found 2026-12-22, not decided; checked only in the toy | draft 38, posted by the user; decided after the check on a full model |
| Simulated multinomial samples (#300, #363): nearest whole fish still loses 7 to 11% of the total sample size on `opal_baseline`, where three quarters of the samples have an effective size below 1. Rounding up or down at random, with the fraction as the probability, is right on average. Differs from the user's decision (nearest), so it goes to the user | 0.2.4 orchestrator, `release/simulate-sample-sizes.md` | decided before #300 |
=======
>>>>>>> origin/main
| #373: `init_from()` does not carry an adjusted bias adjustment | posted | with #361 |
| #300: a half-integer sample size can round the other way when an imported Dirichlet-multinomial model is recomputed (io_yft: 15 of 1114 samples). Goes away for the default preset with unrounded data | in `dev`, not released | legacy preset checked in #300 |
| Residuals of random-effect fits with the Dirichlet-multinomial: in a stand-alone test with opal's settings the last bin with fish of every sample has a non-finite residual, also for whole counts | `prs/design-wave-3/dm-obs-residuals-test.R` | reproduced with `opal_osa()`, then an issue |
| `simulate()` ignores lambdas and penalties; shared random deviations are drawn separately | documented in PR 370 | decided with `opal_simulate()` (#363) |
| `inst/extdata/assessment_example.rds` has the old `include` flag | nothing reads it | regenerated with the v7 rebuild (#309) |
| Questions from the Gemini reviews: selectivity versions across stages 5 and 11a; survival deviations by age and step | ENGINE-SPEC 13.2 | answered there or in an issue |

## For later stages

* 0.2.x: `simulate()` cuts off the fraction of a multinomial sample size (34.99997 gives 34 fish on Opakapaka). The new engine rounds (#300, #363); a fix or a sentence in the 0.2.x help is for the 0.2.4 orchestrator to propose.
<<<<<<< HEAD
* Stage 5: the double normal's joiners (age-based curves in quarters and in years differ by up to about 0.015 with the peak inside the age range, and without a bound when the peak is at the last ages); conditional draws for correlated deviations with fixed elements in `simulate()`.
* Stage 6: the penalty for catch not taken under `"pope"`. Stage 7: order of spawning and settlement at one fraction.
* **Readability of the code around the engine** (user, 2026-12-17 and 2026-12-23; `gap-routing.md`), after stage 1b, no change in behaviour: `opal_setup()`'s checks as a table of rules (id, phase, check, message) and one file per setup phase. Already under way: the form registry (#297); the 0.2.0 adapter goes with stage 1b (#309). Added 2026-12-23, scope not yet looked at: the fitting code (`opal-fit.R`, `opal-object.R`, `opal-lifecycle.R`, 3,900 lines). Issue #378 (posted 2026-12-23), for after stage 1b; it was missing from this list and from DESIGN until 2026-12-23.
=======
* Stage 5: the double normal's joiners (age-based curves differ by up to 0.0016 with the step length); conditional draws for correlated deviations with fixed elements in `simulate()`.
* Stage 6: the penalty for catch not taken under `"pope"`. Stage 7: order of spawning and settlement at one fraction.
>>>>>>> origin/main
* #365: scales that respect natural limits (steepness on 0.2 to 1) before MCMC without bounds.
