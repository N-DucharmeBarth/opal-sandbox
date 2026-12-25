# Handover: opal stage 1b

For the next orchestrator of stage 1b: a **top-level session, started by the user** (not a child of ours, see section 8), who knows none of our messages. State of 2026-12-25, about 02:40Z; #299 and #300 are moving, so read the top of `STATUS.md` for anything later. Written by the present orchestrator (session_01DnfY2HxAj7oAisPXT19tb8), whose parent is the milestone 1 orchestrator (session_01DnfY2KFsN352tQp3kpf3R6).

## 1. In one paragraph

Stage 1b replaces opal's 0.2.0 engine by a new one, built beside it: setup makes tables (events, removals, records, parameters), one loop walks them, and one function per likelihood serves fit, simulation and residuals. Specification, form registry, reference harness and tables are merged. The engine core (#299) is about to be opened. The likelihoods (#300) are written and in review. No user runs the new engine before #301. The 0.2.0 engine goes last (#309).

## 2. Read, in this order

1. `/CLAUDE.md` and `opal-patches/ORCHESTRATION.md` (sandbox).
2. opal `dev/ENGINE-SPEC.md` on the newest branch that has it (now `tmp-300-likelihoods`, then `dev`). **It is the truth about the engine.** Section 12: order of work and "done when" for every issue. Section 13.2: open questions with their owner.
3. opal `dev/CONFIG-SPEC.md` (settings, tables, messages) and `dev/DESIGN.md` (goals, stages, decisions in section 9). Where DESIGN and ENGINE-SPEC differ on the engine, ENGINE-SPEC is newer.
4. `STATUS.md` here, from the bottom up. Every choice of the user has the word DECISION.
5. `prs/<issue>/`: `pr-draft.md`, `notes.md` (choices and why), `review.md`, `design.md` (#300).

Out of date, for history only: `proposal.md`, `spec-outline.md`, `issue-draft-01` to `-21`, the two schedules in `STATUS.md`, `README.md` (the planning job). DESIGN section 9 still says "open until a prototype" for exact residuals (PR 407 brings that row; decided since, section 5).

## 3. Where each issue stands

Merged: #293 to #298, #307. (#313, #315 are merged pull requests, not issues.)

| Issue | State | Needs first |
|---|---|---|
| #299 engine core, with the cap of #351 | Two Gemini reviews; last fixes being made (section 4) | PR 407 merged |
| #300 likelihoods, with #352, #364 | Written, in review (section 5) | #299 |
| #301 `opal_obj()` and fits on the new engine | Not started. The large one: first fits, contract v7, messages. Collected tasks: section 6 | #300 |
| #312, first part (`opal_check()`, `opal_diagnose()`, `opal_profile()`) | Not started | with #301 |
| #361 map of deviations, with #373 (adjustment after a refit) | Not started. #361 lifts the stop in `simulate()` for shared deviations | #301 |
| #377 sigma_R between refits | Decided (user): `opal_tune_sigma_r()`, both methods of the engine study, the objective unchanged | pre-release 0.2.9001 out |
| #362 window of poorly informed deviations; #281 phases with random effects; #314 Newton steps with random effects | Not started. The default of #362 is the user's to choose | #361 (#314: #281) |
| #351 cap | Built in #299. Left: message for catch not taken (R53, with #301), MCMC test that settles the scale of the penalty, unit of the 1e-6 in the rate | #301, #361 |
| #302 uncentred catchability | Not started | #301 for fits |
| #304 tails of the length grid | Not started; default is open | #300 |
| #308 import of seasonal models | Not started; needs a value of `biology_timing` for "start of step" | #301 |
| #303 outputs with uncertainty; #311 `get_*()` and plots, with #389 (arguments of the plots: which composition panels are drawn, own y scale in `plot_cpue()`) | Not started | #301 |
| #310 projections, with #397 (stop at a bound or bad Hessian: decided) | Not started | #301, #307 |
| #312 rest, with #390 (selectivity messages) and #398 (table of all estimates) | Not started. Takes the plot and table of mean size (Francis TA1.8) and the interface of `opal_osa()` | #311 |
| #363 `opal_simulate()`; #403 `simulate()` drops length data | #403 is tested on the new engine in #300; 0.2.x keeps the fault | #312 |
| #360 `min_age` | Not started. Proposed as an own small pull request; the user has not answered | - |
| #380 tails `"truncate"` | Decided and built in the tables (#298). Left: recovery by simulation, message only for legacy | #301 |
| #340 reference results on the 0.2.0 engine | Part A, PR 408: the reference fits themselves (penalised, Laplace, MCMC, with SDs, correlations and tolerances). Nothing is left to fit on the old engine. Part B: the new engine compared with them, chains without parameter bounds included | #301, #361; before #309 |
| #309 removal of the 0.2.0 engine, contract v7 | Last | all above, #340 |
| #306 validation and documentation | Last | #309 |
| #316 checks in setup | One rule in ENGINE-SPEC section 12, no dependency known | - |
| #305 splines | After stage 1b (user). One signature for forms is to be decided with it and #384 | - |
| #409 `len_mid` taken from the workspace | Not started, small. A data list without `len_mid` and with a damaged `n_len` reads it from the user's workspace, without a message, and the objective is wrong. Remedy: stop with `opal_data_length_grid` when the model needs lengths; a model with weight and selectivity at age must still build. Text: `orchestration/opal-milestone-1/issue-draft-46-len-mid-workspace.md` on `claude/opal-milestone-1-orchestrator` | - |

Near it, outside the milestone, no date: #406 (starts of `opal_mcmc()`), #365 (sampling without bounds, proper priors).

**Next:** #299 merged; #300 rebased, checked, opened; then #301. #302, #304, #308, #311 can run side by side after it; #316, #360 and #409 at any time, #377 after 0.2.9001.

**By 26 February:** #296 to #300 took four days of work (22 to 25 December), with the engine planned to end on 29 January. So the milestone looks reachable with a month in hand. That is my judgement and not a calculation: the pace was set by reviews and by the user opening and merging, and three things can cost weeks: #301 (first real fits), #309 (old fits must rebuild) and the simulation studies (#377, MCMC of #351, recovery of #380 and #300). If time gets short, I would propose to the user to postpone #362 and #314 first (#377 is decided; not without asking), never #340 or #309. DESIGN section 8.3 says what has to follow by April.

## 4. #299

* Branch `299-engine-core` 50122a44, on dev 3a12ea7d. Checked there: extended suite (40,306 checks at d58398b1, same content without PR 404), 25,554 checks of the touched and engine files, R CMD check without warnings, setup results equal.
* Running: fixes to Gemini's second review (`prs/299-engine-core/gemini-triage-b-parent.md`) on `tmp-299-gemini-b`; the author's 13 tests are ready on `tmp-299-gemini-b-tests` 1d942473.
* Then: join, check by the reviewer, rebase on dev after PR 407 (conflict in `dev/DESIGN.md` only, tried with 4a95fe00), `tools/suite.sh`, PR text, message to the parent. The user opens it. No third Gemini review.
* After the merge: one refresh of the memory baselines for all (on the parent's close-out list).

## 5. #300

* Code: `tmp-300-likelihoods` **1a270aa3**, on 50122a44. All distributions in fit, simulation and residuals without random effects; equal to 0.2.0 on the four bundled models (sum 1.3e-16 relative). No full suite yet.
* Hand-worked tests: `tmp-300-spec-tests-2` **c63f2497** (on 1a270aa3): 99 tests, 737 checks, all pass. To be merged with the fixes, with one sentence for ENGINE-SPEC: only bins of whole-fish samples draw a random number.
* Independent review done (`prs/300-likelihoods/review.md`): right on 160 random models, except indices that share a catchability version (M1). Fixes and tests under way; the same reviewer checks them.
* Residuals with random effects (DECISION 2026-12-25): TMB's own means, no sum of our own. Counts and index with today's walk, whose early stops are made visible (`oneStepPredict(trace = , tra = 2)`; blank on any doubt); `discreteSupport` was tried and is 2.4 to 3.2 times slower; Dirichlet with `splineApprox = FALSE`. Being built on `tmp-300-osa-random`. The conditions are in `STATUS.md`. Why: `oneStepPredict()` can give a wrong residual without a message (`issue-draft-tmb-profile-na.md`; the parent prepares the post).
* Not written: `opal_osa()` itself (expected time, progress, arguments: #312), what needs fits (#301), and texts listed in `prs/300-likelihoods/notes.md`.
* Then: fixes, reviewer's check, Gemini, rebase after #299, suite, PR.

## 6. Tasks collected for #301

ENGINE-SPEC section 12 has the definition. Beside it: call `.opal_engine_one_biology()` and the check of the youngest class from `opal_setup()`; give the message R53 with `.opal_catch_not_taken()`; remove the handlers for `setup_composition_snapshot` and `setup_composition_outside`, and `.opal_adapter_limits()`; `setup_truncate_tails` for legacy only; message on import for creep out of time order; refuse a prior on random deviations at setup (today only `simulate()` stops); help of `weights()` and `opal_osa()`; the tests that need fits (rounded against unrounded data, #380 recovery, theta at its bound). Details in the `notes.md` of #298, #299 and #300 (search `#301`).

## 7. Decisions

Two standing rules of the user:
* **Statistical correctness comes before computing time**, unless the user overrules it in a case.
* **Test integrity:** no test is skipped, loosened or rerun to get a pass; a failure is explained first.

Open decisions:

With the user:
1. #360 as an own small pull request.
2. A parameter that is estimated although its form does not use it: stop or say (#298 part 1).
3. Defaults of #362 and #304; penalty scale after the MCMC test (#351).

For the next orchestrator to propose: relative constant or setup message for the 1e-6 in the harvest rate when a stock is given in very large units (#351). The rest: ENGINE-SPEC section 13.2, each with its owner.

## 8. Traps

**Process**
* Workers and reviewers here are subagents **inside my session**: they end with it, and a session at nesting depth 8 cannot start sessions. What they know must be in `notes.md`. A session that the user starts can start real sessions; one that we start cannot.
* `gh api` on upstream is refused; read upstream by git. Issue texts come from the drafts or from the parent. A session cannot delete branches on the fork.
* The fork's own workflows can add a commit to a PR branch: `git fetch` before you name a head.
* A frozen branch (somebody reviews it) does not move, also not for a rebase. Fixes go to `tmp-*`; the PR branch moves after the reviewer's check.
* Stacked branches: put the lower one on the real merge commit with `rebase --onto` and compare the trees. Rebased copies of commits conflict.
* `git merge-tree` for each open branch after every merge.
* Merge order now: 407, 408, pre-release 0.2.9001, #299, #300.

**Checks that fooled us**
* `expect_equal()` compares absolutely when the expected value is smaller than the tolerance: a variance test could not fail (#300).
* A deliberate error that no test notices is a missing test. Count only hand-worked tests, written by somebody who has not read the code.
* A test that injects a failure may not hit it: a walk with growing steps jumped over the count.
* The reference job of PR 402 failed on one type of processor only (Xeon 8573C), always there: not chance. Rerunning until green would have hidden it.
* Changing `dev/DESIGN.md` or CONFIG-SPEC can fail tests that read them.
* Times measured beside other R runs vary by a factor of 2. Final timings need a quiet machine.

**Cost**
* 15 GB of memory: three heavy R runs at once at most.
* `tools/suite.sh`: about 80 min. `tools/touched.sh`: about 60 min. Install of R: a minute (`CLAUDE.md`). Building the 0.2.0 model: 37 to 48 s for the large ones; the new engine 2 to 5 s.
* Residuals with random effects on Opakapaka: 10 to 12 s per call before the first, then seconds each; hours for all.
* Memory gate: a case fails above 1.10 of its baseline. `opaka_setup` was at 1.1007 once; now 0.863 thanks to the last commit of #299 (`.opal_setup_check_shares()`), 1.085 without it. Look at it with every change of setup.

## 9. Branches on the fork

**Keep:** `299-engine-core`, `tmp-299-gemini-b`, `tmp-299-gemini-b-tests`, `tmp-300-likelihoods`, `tmp-300-spec-tests-2`, `tmp-300-osa-random` (not pushed yet) until their pull requests are merged; `tmp-298-spec-tests` until stage 6 (two tests for the `"pope"` rule); everything not named here belongs to other jobs.

**Can go now** (merged or replaced; the user deletes): `296-engine-spec`, `297-form-registry`, `298-engine-inputs`, `298-engine-records`, `307-reference-harness`; all `tmp-296-*`, `tmp-297-*`, `tmp-307-*`, `tmp-402-*`; all `tmp-298-*` except `tmp-298-spec-tests`; `tmp-300-spec-tests` (its tests are in 1a270aa3 unchanged; only its stand-in helper differs).

**After #299 is merged:** all other `tmp-299-*`.

## 10. Who is running, and what they owe

| Who | What | Owes |
|---|---|---|
| This session | #299 and #300 | Final head and PR text of #299; #300 up to the point agreed; devlog entry; this file up to date |
| Subagent, worker #299 | `tmp-299-gemini-b` | Fixes, numbers of the 150 starts, mutation count |
| Subagent, reviewer #300 | - | Check of the fixes |
| Subagent, test author #300 | `tmp-300-spec-tests-2` | Tests from the review, residuals with random effects |
| Subagent, worker #300 | `tmp-300-osa-random` | Residuals with random effects |
| Parent | Milestone 1, dev, posts to TMB and GitHub, monitor of the pull requests | Merge order, refresh of the baselines |

**Moment of the handover** (agreed with the parent, which tells the user): at the merge of #299 the user starts the new orchestrator, with #301 (design note and hand-worked tests first), and this session finishes #300 up to its merge, then closes. Reason: the worker, the author and the reviewer of #300 live in this session, and what they know of the code would be lost in the middle of the review fixes. #301 builds on #300, but its design can start from 1a270aa3.
