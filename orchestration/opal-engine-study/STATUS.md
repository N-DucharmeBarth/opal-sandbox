# opal engine study: status

Brief: `README.md`. Branch `claude/opal-engine-study` (this file). Parent: session_01DnfY2KFsN352tQp3kpf3R6.

## Plan

| Track | Session | Branch | Task | State |
| --- | --- | --- | --- | --- |
| V (validation, existing, Sonnet) | session_01DnfY2JeAHcsgtKNMgd4Dmu | `claude/opal-milestone-1-engine-validation` | narrowed to task 1 (diagonal scaling + warm start of fixed effects and penalised rdev modes, TMB's inner solver; io-yft, opaka, npo-swo, epo-bet) and task 3 (MCMC, fisheries 14-15 fixed, widths bounded, no bounds in SparseNUTS); tasks 2 and 4 already done, written up as is | running |
| A (bias adjustment, Sonnet) | in-process subagent (this container, worktree /home/user/wt-a) | `claude/opal-engine-study-bias-adj` | `brief-a-bias-adjustment.md` | running |
| B (engine bugs, Sonnet) | in-process subagent (this container, worktree /home/user/wt-b) | `claude/opal-engine-study-engine-bugs` | `brief-b-engine-bugs.md` | running |
| R (independent review, Opus, required) | fresh session created by the parent from my brief file | own branch | after A, B, V: raw material only (scripts, outputs, opal 361e3e9, Methot-Taylor 2011, questions), not engine-review.md or the Gemini triage; reproduce every claim with a snippet; statistics as much as code | later |
| O (this session) | - | this branch | `report-revision.md`, `issue-draft-*.md` (5), `stage-1b-notes.md` | after workers |

Design note (DESIGN.md §2, 6, 7): sandbox measurements and drafts only; the fixes they lead to (posfun cap = model change at binding points; attach keeps modes; mode-aware bias adjustment = default change) are checked against §6-7 when the issue drafts are written.

Budget: three Sonnet workers (V continuing, A, B) and one Opus review, as in the brief.

## Log

* 2026-12-18 20:10: job created by the milestone 1 orchestrator (brief: README.md). Sub-orchestrator to be started.
* 2026-12-18 20:30: sub-orchestrator started; branch created; briefs A and B written. V's state at hand-over: tasks 1 (old variants a/b/c: Cholesky outer scaling, chord solver), 2 and 4 done; task 3 MCMC and a wcpo-bet task-1 run in progress.
* 2026-12-18 20:40: create_session refused (lineage depth 8 = limit): this session cannot start sessions. A and B run as background Sonnet subagents in this container (R installed here, 4 cores shared; separate worktrees and branches; they report by their final reply). The Opus review (R) will also be a subagent. V narrowed by message (task 1 variant d: diagonal scaling + warm start, TMB inner solver; task 3 with 14-15 fixed, sub-bin widths bounded, no sampler bounds; wcpo-bet dropped) and told to report here.
* 2026-12-18 20:55: read the shared report (Claude Doc DJynK3sh5pAgAshVnr2wyb, rev 13) for the revision's section map. Drafted issue-draft-5 (zero-count cells) from V's task-4 table; numbers to recheck against V's results.md.
* 2026-12-18 21:00: parent (user decision): the Opus review is required, fresh session, unanchored brief; run after A, B, V and before report-revision.md goes to the parent; disagreements with V that change a conclusion go to the parent (user may run a Gemini tie-break). Parent will create the session from my brief file path.
* 21:04 Parent relays a user principle for report-revision.md and figures:
  diagnostics first (model fit, convergence and MCMC diagnostics,
  bias-adjustment and estimation-mode checks), then management quantities
  (B0, depletion, MSY) as the comparison across estimation modes. Section
  order of the revision changes accordingly.
* 2026-12-18 21:20: parent asks for the zero-cell draft: (1) verify OSA (`opal_residuals()`) and opal's simulation path are identical with and without the patch on a DM and a multinomial bundled model; (2) state the constraint (zero cells off the tape, so tape-based Gaussian OSA cannot be used on compositions); (3) always on except OSA/simulation, with an equality test against `RTMBdist::ddirmult` and the multinomial density. Draft updated for (2) and (3); (1) given to worker Z (Sonnet subagent, worktree /home/user/wt-z, branch claude/opal-engine-study-zero-cell; brief-z-zero-cell-osa-sim.md). Workers: A, B, V, Z plus the review: at the top of the budget.
* 2026-12-18 21:25: parent (user requirement, hard): simulation and OSA must work for any opal model and any OSA method, tape-based Gaussian included; the zero-cell shortcut applies to estimation builds only, with tests that simulation and `opal_residuals()` are identical with and without it. Draft 5 rewritten accordingly (the earlier "constraint" section removed); worker Z asked whether the class guard covers tape-based OSA builds and, if not, to propose an explicit switch set by `opal_residuals()` and the simulation path.
* 2026-12-18 21:28: parent (user design): fit skips zero cells; `opal_residuals()` and simulation always use a full-likelihood build at the fitted parameters inside those functions, no user step, no re-optimisation; draft 5 updated; Z asked for how they build today, whether the guard suffices, the rebuild spec and its cost.
* 2026-12-18 21:32: V done (summary went to the parent): results.md on claude/opal-milestone-1-engine-validation. Attach step confirmed as the 3.8 h failure (penalised rdev must become the RE starting values); outer scaling transfers with smaller gains (opaka 60->14, EPO 131+->68, NPO 153->134 iterations) and must respect bounds (unbounded: NPO sigma_R 3e-7); reused-factor inner solve 1.06-2.1x but not robust (WCPO bigeye fits did not finish); dense NUTS, no bounds, 14-15 fixed: R-hat 1.042, 0.95% divergences, 22.7% of draws outside opal's bounds; stan metric with bounds ~8 h; zero cells exact on all models (draft 5 table matches). V idle; kept until the review is done, then archived.
* 2026-12-18 21:36: parent (user direction) for draft 4 and the report's MCMC section: no bounds in MCMC (bounds are an optimiser device). opal_mcmc() drops optimiser bounds by default (resolves the dense-metric conflict); requires a proper prior on every sampled parameter (classed error naming those without; explicit opt-in to keep bounds as a truncated prior); bounds only where declared as part of the prior in the configuration; share of draws outside the fit's bounds reported as a diagnostic (22.7% in V). Dependencies: posfun cap fix first (unbounded draws reach the NaN region); bin-scale prior on logistic widths. Evidence: V's dense, unbounded, 14-15 fixed run (R-hat 1.042, 0.95% divergences). Draft 4 to be written after B reports.
* 2026-12-18 22:25: Z done (branch claude/opal-engine-study-zero-cell f1b9421): opal_osa() (no opal_residuals() at 361e3e9) and simulate() identical with and without the shortcut (DM, multinomial, multinomial with exact zeros); opal_osa() already rebuilds fresh; class guard holds in oneStepPredict's re-tape but the initial build takes the shortcut, so the draft proposes a build-purpose flag (prototype patch, 0 of 2228 shortcut calls); full build 12.7 s on io-yft. Multinomial refuses no OSA method. Draft 5 complete. Worktree removed.
