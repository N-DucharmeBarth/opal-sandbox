# Handover: opal stage 1b

For the next orchestrator of stage 1b: a **top-level session, started by the user** (not a child of ours, see section 8), who knows none of our messages. State of 2026-12-28, 03:10Z, final: #300 is merged (PR 419), and so is the small pull request that shortens its tests (PR 424, dev ae560b07). The session that wrote this is closed. #301 has its own orchestrator (branch `claude/opal-1b-orchestrator-2`, `orchestration/opal-stage-1b-2/`), and what is there is newer than this file. Read the end of `STATUS.md` for anything later. Written by the present orchestrator (session_01DnfY2HxAj7oAisPXT19tb8), whose parent is the milestone 1 orchestrator (session_01DnfY2KFsN352tQp3kpf3R6).

## 1. In one paragraph

Stage 1b replaces opal's 0.2.0 engine by a new one, built beside it: setup makes tables (events, removals, records, parameters), one loop walks them, and one function per likelihood serves fit, simulation and residuals. Specification, form registry, reference harness, tables, the engine core (#299, PR 414) and the likelihoods (#300, PR 419) are merged. No user runs the new engine before #301. The 0.2.0 engine goes last (#309).

## 2. Read, in this order

1. `/CLAUDE.md` and `opal-patches/ORCHESTRATION.md` (sandbox).
2. opal `dev/ENGINE-SPEC.md` on `dev`. **It is the truth about the engine.** Section 12: order of work and "done when" for every issue. Section 13.2: open questions with their owner.
3. opal `dev/CONFIG-SPEC.md` (settings, tables, messages) and `dev/DESIGN.md` (goals, stages, decisions in section 9). Where DESIGN and ENGINE-SPEC differ on the engine, ENGINE-SPEC is newer.
4. `STATUS.md` here, from the bottom up. Every choice of the user has the word DECISION.
5. `prs/<issue>/`: `pr-draft.md`, `notes.md` (choices and why), `review.md`, `design.md` (#300).

Out of date, for history only: `proposal.md`, `spec-outline.md`, `issue-draft-01` to `-21`, the two schedules in `STATUS.md`, `README.md` (the planning job). DESIGN section 9 says "open until a prototype" for exact residuals (decided since, section 5); #300 corrects the row.

## 3. Where each issue stands

Merged: #293 to #300, #307. (#313, #315 are merged pull requests, not issues.)

| Issue | State | Needs first |
|---|---|---|
| #299 engine core, with the cap of #351 | Merged 2026-12-25 (PR 414, dev ca85ff29; section 4) | - |
| #300 likelihoods, with #352, #364 | Merged 2026-12-27 (PR 419, dev c71174c9; section 5) | #299 |
| #301 `opal_obj()` and fits on the new engine | Under way with the second orchestrator. The large one: first fits, contract v7, messages. Collected tasks: section 6 | #300 |
| #312, first part (`opal_check()`, `opal_diagnose()`, `opal_profile()`) | Not started | with #301 |
| #361 map of deviations, with #373 (adjustment after a refit) | Not started. #361 lifts the stop in `simulate()` for shared deviations | #301 |
| #377 sigma_R between refits | Decided (user): `opal_tune_sigma_r()`, both methods of the engine study, the objective unchanged | - (0.2.9001 is out) |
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
| #340 reference results on the 0.2.0 engine | Part A merged (PR 408): the reference fits themselves (penalised, Laplace, MCMC, with SDs, correlations and tolerances). Nothing is left to fit on the old engine. Part B: the new engine compared with them, chains without parameter bounds included | #301, #361; before #309 |
| #309 removal of the 0.2.0 engine, contract v7 | Last | all above, #340 |
| #306 validation and documentation | Last | #309 |
| #316 checks in setup | One rule in ENGINE-SPEC section 12, no dependency known | - |
| #305 splines | After stage 1b (user). One signature for forms is to be decided with it and #384 | - |
| #409 `len_mid` taken from the workspace | Not started, small. A data list without `len_mid` and with a damaged `n_len` reads it from the user's workspace, without a message, and the objective is wrong. Remedy: stop with `opal_data_length_grid` when the model needs lengths; a model with weight and selectivity at age must still build. Text: `orchestration/opal-milestone-1/issue-draft-46-len-mid-workspace.md` on `claude/opal-milestone-1-orchestrator` | - |

Near it, outside the milestone, no date: #406 (starts of `opal_mcmc()`), #365 (sampling without bounds, proper priors).

**Next:** #301. #302, #304, #308, #311 can run side by side after it; #316, #360 and #409 at any time, #377 after 0.2.9001.

**By 26 February:** #296 to #300 took four days of work (22 to 25 December), with the engine planned to end on 29 January. So the milestone looks reachable with a month in hand. That is my judgement and not a calculation: the pace was set by reviews and by the user opening and merging, and three things can cost weeks: #301 (first real fits), #309 (old fits must rebuild) and the simulation studies (#377, MCMC of #351, recovery of #380 and #300). If time gets short, I would propose to the user to postpone #362 and #314 first (#377 is decided; not without asking), never #340 or #309. DESIGN section 8.3 says what has to follow by April.

## 4. #299

* **PR 414**, branch `299-engine-core` 38afc87e on dev 62620643, merged as ca85ff29 after the pre-release 0.2.9001. Checked on exactly that content: full suite 44,914 checks, R CMD check without warnings, 9,966 captures identical to dev, memory case `opaka_setup` 0.864 of its baseline.
* Two Gemini reviews and three rounds of a Claude reviewer; no further review.
* The guard 1e-24 in the penalty was kept against a smaller one, by trial (`prs/299-engine-core/notes.md`); ENGINE-SPEC R29 names the limit.
* `opal_setup()` stops, and under the legacy preset warns, when natural mortality by length has ages off the length bins (#412 is the same fault in today's engine).
* After the merge: one refresh of the memory baselines for all (on the parent's close-out list).

## 5. #300

* **PR 419**, branch `300-likelihoods` d8becfe0, merged as c71174c9 after Gemini's review (3db7469e was the reviewed head). All distributions in fit, simulation and residuals, with and without random effects; equal to 0.2.0 on the four bundled models under the legacy preset. Full suite, R CMD check, captures against #299 and memory: numbers in `prs/300-likelihoods/pr-draft.md`.
* The Claude reviewer checked it four times (`prs/300-likelihoods/review.md`). Found and repaired: a wrong likelihood (indices that share a catchability version); index residuals that were finite and wrong (M2: RTMB's points too far apart; now two fixed step sizes must agree); far Dirichlet outliers shown as ordinary (S8: residuals above 1 are calculated on two scales). The price of both repairs are some blanks with a reason.
* opal 0.2.4 has M2, and false Dirichlet outliers from a concentration of about 1e6 (`checks/dirichlet-024*`), not S8. The parent has the texts for the issue and the release notes; there is no 0.2.5.
* Residuals with random effects (DECISION 2026-12-25): TMB's own means, no sum of our own. `oneStepPredict()` ends its walk at a NaN without a message (reported: kaskr/adcomp issue 428), so `R/engine-predict.R` reads the printed steps (`tra = 2`) and gives a blank with a reason on any doubt. When TMB warns by itself, that part can go. `discreteSupport` was tried: 2.4 to 3.2 times slower.
* New error for today's users: `setup_dirichlet_zero` (Dirichlet, empty bin, constant 0). `setup_share_conflict` is ready but held back until #301.
* Not written: `opal_osa()` itself (expected time, progress, arguments: #312), what needs fits (#301), and texts listed in `prs/300-likelihoods/notes.md`.
* Gemini (27 December): nothing blocking. Repaired: with random effects, the shapes that decide on blanks, sums and scales come from the observations before the bin, not from the fit to all data (SF-1); `setup_dirichlet_zero` no longer stops `"truncate"` models that run on 0.2.0 (SF-2). Known limit (S9): two values of the random effects that fit equally well can give a wrong residual that is shown; in ENGINE-SPEC R7, for the help in #312.
* **PR 424**, `300-test-times` 151a2887, merged as ae560b07 (tests and NEWS only): five slow tests shorter, about 300 s less per normal run; two stay long. The five-year version of the test of the start runs with `OPAL_EXTENDED_TESTS`. `prs/300-test-times/`.
* `.opal_residual_data()` copies its table once per sample: time grows with the square (21 s for 20,000 samples). For #312.

## 6. Tasks collected for #301

ENGINE-SPEC section 12 has the definition. Beside it: call `.opal_engine_one_biology()` and the check of the youngest class from `opal_setup()`; give the message R53 with `.opal_catch_not_taken()`; remove the handlers for `setup_composition_snapshot` and `setup_composition_outside`, and `.opal_adapter_limits()`; `setup_truncate_tails` for legacy only; message on import for creep out of time order; refuse a prior on random deviations at setup (today only `simulate()` stops); help of `weights()` and `opal_osa()`; let `opal_setup()` stop for `setup_share_conflict` (held back in #300; the message names the differing priors); numbers of effective sample size in the help of `weights()` (left out in #300, true only on the new engine); the warning `setup_mortality_length_bins` just below its limit can say that a class "gets 0.135" when 0.135 was given (three digits); remove what holds `setup_dirichlet_zero` back (`.opal_adapter_dirichlet_zero()` in `R/opal-setup.R`, the restart in `R/engine-records.R`); the tests that need fits (rounded against unrounded data, #380 recovery, theta at its bound). Details in the `notes.md` of #298, #299 and #300 (search `#301`).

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
* To save a wait: rebase on a local trial merge of the open pull requests and test there. If the real dev then has the same files (`git diff` empty) and the final rebase the same tree, the results count.
* Runs longer than two hours are stopped: save results in blocks.

**Checks that fooled us**
* `expect_equal()` compares absolutely when the expected value is smaller than the tolerance: a variance test could not fail (#300).
* A deliberate error that no test notices is a missing test. Count only hand-worked tests, written by somebody who has not read the code.
* Equal numbers with the same seed do not show that a shorter test is as strict: they hold for right code only. Five of six shortened tests of #300 had lost errors, seen only with deliberate errors in old and new version (`prs/300-test-times/review.md`, scripts beside it).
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

**Keep:** `301-*` and `tmp-301*` (second orchestrator); `tmp-298-spec-tests` until stage 6 (two tests for the `"pope"` rule); everything not in the command below belongs to other jobs.

**Can go now**: 69 branches, all merged or replaced (checked 2026-12-28 against dev ae560b07: the pull request branches are contained in it; of the `tmp-*` ones many are rebased copies or trials, not contained by commit). Only the user can delete them, with the `N-DucharmeBarth` account:

```bash
git push https://github.com/N-DucharmeBarth/opal --delete \
  296-engine-spec \
  297-form-registry \
  298-engine-inputs \
  298-engine-records \
  299-engine-core \
  300-likelihoods \
  300-test-times \
  307-reference-harness \
  tmp-296-followup \
  tmp-296-gemini-fixes \
  tmp-296-review-fixes \
  tmp-297-gemini-fixes \
  tmp-297-reconcile \
  tmp-297-review-fixes \
  tmp-297-spec-tests \
  tmp-298-engine-spec \
  tmp-298-gemini-fixes \
  tmp-298-gemini-rebase \
  tmp-298-gemini-tests \
  tmp-298-min-age \
  tmp-298-part1-final \
  tmp-298-rebase \
  tmp-298-records-final \
  tmp-298-records-fixes \
  tmp-298-records-gemini \
  tmp-298-records-gemini-tests \
  tmp-298-records-rebase \
  tmp-298-records-stack \
  tmp-298-records-stack2 \
  tmp-298-review-fixes \
  tmp-299-combined \
  tmp-299-final \
  tmp-299-gemini-b \
  tmp-299-gemini-b-tests \
  tmp-299-gemini-fixes \
  tmp-299-gemini-tests \
  tmp-299-lost-catch \
  tmp-299-lost-catch-tests \
  tmp-299-lost-catch-tests-2 \
  tmp-299-lost-catch-tests-3 \
  tmp-299-rebase \
  tmp-299-rebased \
  tmp-299-reconcile \
  tmp-299-review-fixes \
  tmp-299-spec-tests \
  tmp-299-stack \
  tmp-299-stack2 \
  tmp-299-wip \
  tmp-300-dev \
  tmp-300-final \
  tmp-300-gemini \
  tmp-300-joined \
  tmp-300-likelihoods \
  tmp-300-osa-random \
  tmp-300-rebased \
  tmp-300-s8 \
  tmp-300-spec-tests \
  tmp-300-spec-tests-2 \
  tmp-300-spec-tests-3 \
  tmp-300-spec-tests-4 \
  tmp-300-spec-tests-5 \
  tmp-300-test-times \
  tmp-300-test-times-spec \
  tmp-307-gemini-fixes \
  tmp-307-review-fixes \
  tmp-307-spec-tests \
  tmp-402-reference \
  tmp-402-repair \
  tmp-402-repair-check
```

## 10. Who is running, and what they owe

| Who | What | Owes |
|---|---|---|
| This session | - | Nothing, closed |
| Second orchestrator | #301 and later | See `orchestration/opal-stage-1b-2/` |
| Parent | Milestone 1, dev, posts to TMB and GitHub, monitor of the pull requests | Merge order, refresh of the baselines |
