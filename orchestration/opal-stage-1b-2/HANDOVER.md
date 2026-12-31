# Handover: opal stage 1b

**Next handover: when #301 is finished** (the lead, 2026-12-30), with #377, #427 and #304 merged. The next session then takes #302, #303, #308, #361 on, to #309 and #306, and is a session that the lead starts. **How we work together: `WORKING-TOGETHER.md`.** Before that day this session:

1. brings this file up to date from top to bottom (state, traps, branches; sections 4 to 6 are of the first session and go);
2. goes through `OPEN-ITEMS.md` line by line and gives every line an issue or an owner;
3. writes the brief for the new session: first tasks, what is running, which agents and sessions exist and which can be archived;
0. publishes the pre-release 0.2.9003 with the lead (README, "Waves"), `dev` is 0.2.9004;
4. brings the records to `main` by pull request, writes the devlog entry, and stays reachable for questions.

> **Copy of the first 1b session's file, checked on 2026-12-25 by the second session.** Its
> original is on `claude/opal-stage-1b-orchestrator`. Corrections:
>
> * Section 3, "Next": #299 is merged (`dev` ca85ff29) and `299-engine-core` with all `tmp-299-*`
>   can be deleted (section 9).
> * Section 6 leaves out, for #301: the handler for `setup_dirichlet_empty` and the restart
>   `opal_every_prior` with its sentences in R57, 13.1 and CONFIG-SPEC; the names and active
>   selectivity versions from the new tables; that `bounds` of the engine inputs has rows for
>   fixed and random elements, which the optimiser must not get; the benchmark harness.
> * Not named anywhere: after #301, plots, projections and residuals do not yet run on a new
>   object. Answer in the design of #301, section 3.
> * The estimated parameters can stand in another order than in 0.2.0 (`wcpo_bet`). Compare
>   by name and element.
> * `wcpo_bet` converges from its bundled starts on neither engine.


For the next orchestrator of stage 1b: a **top-level session, started by the user** (not a child of ours, see section 8), who knows none of our messages. State of 2026-12-25, 16:58Z, after the merge of #299; #300 is with Gemini, so read the end of `STATUS.md` for anything later. Written by the present orchestrator (session_01DnfY2HxAj7oAisPXT19tb8), whose parent is the milestone 1 orchestrator (session_01DnfY2KFsN352tQp3kpf3R6).

## 1. In one paragraph

Stage 1b replaces opal's 0.2.0 engine by a new one, built beside it: setup makes tables (events, removals, records, parameters), one loop walks them, and one function per likelihood serves fit, simulation and residuals. Specification, form registry, reference harness, tables and the engine core (#299, PR 414) are merged. The likelihoods (#300) are written, reviewed and tested; Gemini's review is next. No user runs the new engine before #301. The 0.2.0 engine goes last (#309).

## 2. Read, in this order

1. `/CLAUDE.md` and `opal-patches/ORCHESTRATION.md` (sandbox).
2. opal `dev/ENGINE-SPEC.md` on the newest branch that has it (`dev` for #299; `300-likelihoods` with the likelihoods). **It is the truth about the engine.** Section 12: order of work and "done when" for every issue. Section 13.2: open questions with their owner.
3. opal `dev/CONFIG-SPEC.md` (settings, tables, messages) and `dev/DESIGN.md` (goals, stages, decisions in section 9). Where DESIGN and ENGINE-SPEC differ on the engine, ENGINE-SPEC is newer.
4. `STATUS.md` here, from the bottom up. Every choice of the user has the word DECISION.
5. `prs/<issue>/`: `pr-draft.md`, `notes.md` (choices and why), `review.md`, `design.md` (#300).

Out of date, for history only: `proposal.md`, `spec-outline.md`, `issue-draft-01` to `-21`, the two schedules in `STATUS.md`, `README.md` (the planning job). DESIGN section 9 says "open until a prototype" for exact residuals (decided since, section 5); #300 corrects the row.

## 3. Where each issue stands

Merged: #293 to #299, #307. (#313, #315 are merged pull requests, not issues.)

State of this table: 2026-12-30. The newest state is at the end of `STATUS.md`; the text outside the table is from 2026-12-25.

| Issue | State | Needs first |
|---|---|---|
| #299 engine core, with the cap of #351 | Merged 2026-12-25 (PR 414, dev ca85ff29; section 4) | - |
| #300 likelihoods, with #352, #364 | Merged (dev, 2026-12-28) | #299 |
| #301 `opal_obj()` and fits on the new engine | Under way. Merged: one tape builder (421), objects (428), curves by partition (431), fits (432). Under way: B3 estimates and comparisons (`prs/301-names/`). Then: rename `rdev_y` to `rdev_est` (user, 2026-12-30). Left: C profiles and MCMC, D messages and import. Each part: worker, then two reviews side by side on one frozen head (the usual one, and one by the stronger model for design, and trying to break it), fixes, both check, Gemini | #300 |
| #312, first part (`opal_check()`, `opal_diagnose()`, `opal_profile()`) | Not started | with #301 |
| #361 map of deviations, with #373 (adjustment after a refit) | Not started. #361 lifts the stop in `simulate()` for shared deviations | #301 |
| #377 sigma_R between refits | Built, reviewed; Gemini's findings being fixed. Six choices for the user | - (0.2.9001 is out) |
| #362 window of poorly informed deviations; #281 phases with random effects; #314 Newton steps with random effects | Not started. The default of #362 is the user's to choose | #361 (#314: #281) |
| #351 cap | Built in #299. Left: message for catch not taken (R53, with #301), MCMC test that settles the scale of the penalty, unit of the 1e-6 in the rate | #301, #361 |
| #302 uncentred catchability | Not started | #301 for fits |
| #304 tails of the length grid | Under way, session of its own. Decided 2026-12-30: `"accumulate"` in the default preset, from the day the new engine is the default | #300 |
| #308 import of seasonal models | Not started; needs a value of `biology_timing` for "start of step" | #301 |
| #303 outputs with uncertainty; #311 `get_*()` and plots, with #389 (arguments of the plots: which composition panels are drawn, own y scale in `plot_cpue()`) | Not started | #301 |
| #310 projections, with #397 (stop at a bound or bad Hessian: decided) | Not started | #301, #307 |
| #312 rest, with #390 (selectivity messages) and #398 (table of all estimates) | Not started. Takes the plot and table of mean size (Francis TA1.8) and the interface of `opal_osa()` | #311 |
| #363 `opal_simulate()`; #403 `simulate()` drops length data | #403 is tested on the new engine in #300; 0.2.x keeps the fault | #312 |
| #433 growth of the Opakapaka example | Decided 2026-12-30: own pull request right after #360 | `issue-draft-04-opaka-growth.md` |
| #360 `min_age` | Decided by the user 2026-12-30: build it, default unchanged. Notes for the brief: `prs/360-min-age/notes.md` | - |
| #380 tails `"truncate"` | Decided and built in the tables (#298). Left: recovery by simulation, message only for legacy | #301 |
| #340 reference results on the 0.2.0 engine | Part A merged (PR 408): the reference fits themselves (penalised, Laplace, MCMC, with SDs, correlations and tolerances). Nothing is left to fit on the old engine. Part B: the new engine compared with them, chains without parameter bounds included | #301, #361; before #309 |
| #309 removal of the 0.2.0 engine, contract v7 | Last | all above, #340 |
| #306 validation and documentation | Last | #309 |
| #316 checks in setup | Merged (422); its gaps are #427, Gemini's findings being fixed | - |
| #305 splines | After stage 1b (user). One signature for forms is to be decided with it and #384 | - |
| #409 `len_mid` taken from the workspace | Merged (420) | - |

Near it, outside the milestone, no date: #406 (starts of `opal_mcmc()`), #365 (sampling without bounds, proper priors).

**Next:** order and dates in `README.md` and `schedule/dates.tsv` (agreed with the user, 2026-12-30).

**By 26 February:** #296 to #300 took four days of work (22 to 25 December), with the engine planned to end on 29 January. So the milestone looks reachable with a month in hand. That is my judgement and not a calculation: the pace was set by reviews and by the user opening and merging, and three things can cost weeks: #301 (first real fits), #309 (old fits must rebuild) and the simulation studies (#377, MCMC of #351, recovery of #380 and #300). If time gets short, I would propose to the user to postpone #362 and #314 first (#377 is decided; not without asking), never #340 or #309. DESIGN section 8.3 says what has to follow by April.

## 4. #299

* **PR 414**, branch `299-engine-core` 38afc87e on dev 62620643, merged as ca85ff29 after the pre-release 0.2.9001. Checked on exactly that content: full suite 44,914 checks, R CMD check without warnings, 9,966 captures identical to dev, memory case `opaka_setup` 0.864 of its baseline.
* Two Gemini reviews and three rounds of a Claude reviewer; no further review.
* The guard 1e-24 in the penalty was kept against a smaller one, by trial (`prs/299-engine-core/notes.md`); ENGINE-SPEC R29 names the limit.
* `opal_setup()` stops, and under the legacy preset warns, when natural mortality by length has ages off the length bins (#412 is the same fault in today's engine).
* After the merge: one refresh of the memory baselines for all (on the parent's close-out list).

## 5. #300

* **Branch `300-likelihoods`**, frozen for Gemini (3db7469e; later news at the end of `STATUS.md`), on 38afc87e (#299). `tmp-300-dev` is the same work rebased on the merged dev ca85ff29, without conflicts. All distributions in fit, simulation and residuals, with and without random effects; equal to 0.2.0 on the four bundled models under the legacy preset. Full suite, R CMD check, captures against #299 and memory: numbers in `prs/300-likelihoods/pr-draft.md`.
* The Claude reviewer checked it four times (`prs/300-likelihoods/review.md`). Found and repaired: a wrong likelihood (indices that share a catchability version); index residuals that were finite and wrong (M2: RTMB's points too far apart; now two fixed step sizes must agree); far Dirichlet outliers shown as ordinary (S8: residuals above 1 are calculated on two scales). The price of both repairs are some blanks with a reason.
* opal 0.2.4 has M2, and false Dirichlet outliers from a concentration of about 1e6 (`checks/dirichlet-024*`), not S8. The parent has the texts for the issue and the release notes; there is no 0.2.5.
* Residuals with random effects (DECISION 2026-12-25): TMB's own means, no sum of our own. `oneStepPredict()` ends its walk at a NaN without a message (reported: kaskr/adcomp issue 428), so `R/engine-predict.R` reads the printed steps (`tra = 2`) and gives a blank with a reason on any doubt. When TMB warns by itself, that part can go. `discreteSupport` was tried: 2.4 to 3.2 times slower.
* New error for today's users: `setup_dirichlet_zero` (Dirichlet, empty bin, constant 0). `setup_share_conflict` is ready but held back until #301.
* Not written: `opal_osa()` itself (expected time, progress, arguments: #312), what needs fits (#301), and texts listed in `prs/300-likelihoods/notes.md`.
* Then: triage of Gemini, fixes on `tmp-*`, reviewer's check, rebase after #299, suite, PR. This session does it.

## 6. Tasks collected for #301

ENGINE-SPEC section 12 has the definition. Beside it: call `.opal_engine_one_biology()` and the check of the youngest class from `opal_setup()`; give the message R53 with `.opal_catch_not_taken()`; remove the handlers for `setup_composition_snapshot` and `setup_composition_outside`, and `.opal_adapter_limits()`; `setup_truncate_tails` for legacy only; message on import for creep out of time order; refuse a prior on random deviations at setup (today only `simulate()` stops); help of `weights()` and `opal_osa()`; let `opal_setup()` stop for `setup_share_conflict` (held back in #300; the message names the differing priors); numbers of effective sample size in the help of `weights()` (left out in #300, true only on the new engine); the warning `setup_mortality_length_bins` just below its limit can say that a class "gets 0.135" when 0.135 was given (three digits); the tests that need fits (rounded against unrounded data, #380 recovery, theta at its bound). Details in the `notes.md` of #298, #299 and #300 (search `#301`).

## 7. Decisions

Two standing rules of the user:
* **Statistical correctness comes before computing time**, unless the user overrules it in a case.
* **Test integrity:** no test is skipped, loosened or rerun to get a pass; a failure is explained first.

Open decisions:

With the user:
1. (answered: #360 is built)
2. A parameter that is estimated although its form does not use it: stop or say (#298 part 1).
3. Default of #362; penalty scale after the MCMC test (#351).

For the next orchestrator to propose: relative constant or setup message for the 1e-6 in the harvest rate when a stock is given in very large units (#351). The rest: ENGINE-SPEC section 13.2, each with its owner.

## 8. Traps

**Process**
* Workers and reviewers here are subagents **inside my session**: they end with it, and a session at nesting depth 8 cannot start sessions. What they know must be in `notes.md`. A session that the user starts can start real sessions; one that we start cannot.
* `gh api` on upstream is refused; read upstream by git. Issue texts come from the drafts or from the parent. A session cannot delete branches on the fork.
* The fork's own workflows can add a commit to a PR branch: `git fetch` before you name a head.
* A frozen branch (somebody reviews it) does not move, also not for a rebase. Fixes go to `tmp-*`; the PR branch moves after the reviewer's check.
* Stacked branches: put the lower one on the real merge commit with `rebase --onto` and compare the trees. Rebased copies of commits conflict.
* `git merge-tree` for each open branch after every merge.
* Next to merge: #300.
* To save a wait: rebase on a local trial merge of the open pull requests and test there. If the real dev then has the same files (`git diff` empty) and the final rebase the same tree, the results count.
* Runs longer than two hours are stopped: save results in blocks.

**Checks that fooled us**
* `expect_equal()` compares absolutely when the expected value is smaller than the tolerance: a variance test could not fail (#300).
* A deliberate error that no test notices is a missing test. Count only hand-worked tests, written by somebody who has not read the code.
* A test that injects a failure may not hit it: a walk with growing steps jumped over the count.
* The reference job of PR 402 failed on one type of processor only (Xeon 8573C), always there: not chance. Rerunning until green would have hidden it.
* A result can be finite, smooth and wrong with nothing failing (M2 of #300, M of 0 in #412). Compare with integration or by hand in the corners: large effects, small errors, narrow curves.
* Changing `dev/DESIGN.md` or CONFIG-SPEC can fail tests that read them.
* Times measured beside other R runs vary by a factor of 2. Final timings need a quiet machine.

**Cost**
* 15 GB of memory: three heavy R runs at once at most.
* `tools/suite.sh`: about 80 min. `tools/touched.sh`: about 60 min. Install of R: a minute (`CLAUDE.md`). Building the 0.2.0 model: 37 to 48 s for the large ones; the new engine 2 to 5 s.
* Residuals with random effects on Opakapaka: 10 to 12 s per call before the first, then seconds each; hours for all.
* Memory gate: a case fails above 1.10 of its baseline. `opaka_setup` was at 1.1007 once; now 0.863 thanks to the last commit of #299 (`.opal_setup_check_shares()`), 1.085 without it. Look at it with every change of setup.

## 9. Branches on the fork

**Keep:** `299-engine-core`, `300-likelihoods` until their pull requests are merged; `tmp-298-spec-tests` until stage 6 (two tests for the `"pope"` rule); everything not named here belongs to other jobs.

**Can go now** (merged or replaced; the user deletes): `296-engine-spec`, `297-form-registry`, `298-engine-inputs`, `298-engine-records`, `307-reference-harness`; all `tmp-296-*`, `tmp-297-*`, `tmp-307-*`, `tmp-402-*`; all `tmp-298-*` except `tmp-298-spec-tests`; `tmp-300-spec-tests`, `tmp-300-spec-tests-2`, `tmp-300-spec-tests-3`, `tmp-300-likelihoods`, `tmp-300-osa-random`, `tmp-300-joined`, `tmp-300-rebased`, `tmp-300-s8` (all contained in `300-likelihoods`, some as rebased copies; the first except for a stand-in helper).

**After #299 is merged:** `299-engine-core` and all `tmp-299-*`.

## 10. Who is running, and what they owe

| Who | What | Owes |
|---|---|---|
| This session | #300 | #300 up to its merge; devlog entry; this file up to date; final message to the parent |
| Its subagents: worker, test author, reviewer of #300 | `300-likelihoods` | Fixes after Gemini and their check |
| Parent | Milestone 1, dev, posts to TMB and GitHub, monitor of the pull requests | Merge order, refresh of the baselines |

**Moment of the handover** (agreed with the parent, which tells the user): at the merge of #299 the user starts the new orchestrator, with #301 (design note and hand-worked tests first), and this session finishes #300 up to its merge, then closes. Reason: the worker, the author and the reviewer of #300 live in this session, and what they know of the code would be lost in the middle of the review fixes. #301 builds on #300, but its design can start from `300-likelihoods`.
* When committing a new folder: `.gitignore` leaves out what it does not list, silently (the brief of the plan check, 2026-12-30). Check with `git ls-files`.
