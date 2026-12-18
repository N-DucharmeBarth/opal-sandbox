# opal engine study: random effects, MCMC and the engine (sub-orchestrator brief, 2026-12-18)

You are the orchestrator of this study. You report to the milestone 1 orchestrator (session_01DnfY2KFsN352tQp3kpf3R6, "parent"), which owns the user conversation, opal PRs and issue posting. Keep your memory and log in `orchestration/opal-engine-study/STATUS.md` on sandbox branch `claude/opal-engine-study`; log every event there and push after each.

## Read first
* CLAUDE.md; `opal-patches/ORCHESTRATION.md` (one session per task, few and final messages, never quote external text).
* The study so far, all under `orchestration/opal-milestone-1/prototypes/`:
  * `io-yft-re-mcmc/` on branch `claude/opal-milestone-1-io-yft-re-mcmc`: the measurement run (`results.md`) and its brief;
  * `io-yft-re-mcmc/engine-review.md` on `claude/opal-milestone-1-engine-review`: the Fable engine review;
  * `io-yft-re-mcmc/gemini-engine-review.md` on `claude/opal-milestone-1-orchestrator`: the user's Gemini second opinion, triaged; it changes several conclusions (bias adjustment confound, two engine bugs, dense metric vs bounds, outer scaling, Schur SEs);
  * `engine-validation/` on `claude/opal-milestone-1-engine-validation`: the validation run in progress (brief and partial outputs);
  * `io-yft-re-mcmc/backend-feasibility-2026-12.md` and `lanczos-note-2026-10.md` (orchestrator branch): the user's earlier notes;
  * `orchestration/opal-milestone-1/gap-routing.md`: where findings are routed.
* The paper the user cited: Methot and Taylor (2011), Can. J. Fish. Aquat. Sci. 68:1744-1760 (recruitment bias adjustment: the ramp is a penalised-likelihood correction; full adjustment when deviations are integrated or sampled).

## Goal
A corrected, verified account of random effects and MCMC on opal at full size, and the actions that follow, delivered as:
1. **Verified numbers** for the shared report (the parent edits the report, a Claude Doc the user shares with two assessment scientists): `report-revision.md` in this folder, section by section (summary, the fits compared, random effects, MCMC, computation, scaling and back end, ranked changes, caveats), each number traceable to a script and output file. Mark each statement measured or estimated.
2. **Issue drafts** for the user to post (never post yourself): `issue-draft-*.md` here (whitelist in `.gitignore` if needed):
   * the posfun cap bug in do_dynamics()/get_harvest_rate() and the opal_attach_fit() random-effect reset (affect users now; first);
   * mode-aware recruitment bias adjustment and a Methot-Taylor ramp helper;
   * a comment for issue #340 (Part A plan: compression, warm start and diagonal outer scaling, sdreport in the budget, MCMC metric vs bounds design, terminal rdev);
   * MCMC defaults and data-poor selectivity (fleets without compositions; logistic widths below a bin);
   * the zero-count composition cells change (exact; patch `engine-validation/dm-zero-cell.patch`).
   Write them in the style of `orchestration/opal-milestone-1/issue-draft-30-io-yft-random-effects-mcmc.md`.
3. **1b input**: a short `stage-1b-notes.md` (state-space sparsity, reduced-rank bases, CPUE centring, parallel Hessian columns, cost model with sdreport) for the handover review part 2.

## Workers (Sonnet by default; Opus or Fable only for an independent review)
* The validation worker exists: session_01DnfY2JeAHcsgtKNMgd4Dmu (branch `claude/opal-milestone-1-engine-validation`). The parent has redirected it with Gemini's points. Narrow it to task 1 (faster fit with diagonal scaling, warm start of fixed effects and penalised rdev modes, TMB's own inner solver; io-yft, opaka, npo-swo, epo-bet) and task 3 (MCMC with fisheries 14-15 fixed and widths bounded, no bounds in SparseNUTS), and tell it to report to you from now on.
* Start worker A (bias adjustment, task 5): verify which bias_adj_y each model uses; random-effect fits with full adjustment for the ramped models (opaka, npo-swo, epo-bet, bundled io_yft C2); the io-yft penalised fit with a Methot-Taylor ramp from its inverse Hessian; compare B0, depletion, MSY with Laplace and NUTS.
* Start worker B (engine bugs): minimal reproductions of the posfun cap (harvest rate > 1, negative numbers) and the opal_attach_fit() reset; whether either changes any bundled model's objective or fit at its optimum today; a proposed fix and its effect on golden tests and the benchmark gates. Design only; no fork PR.
* Optional, after A and B: an independent check (Opus) of the corrected conclusions before the report revision goes to the parent.

## Rules
* Sandbox only. Never push to the opal fork or write to upstream; local engine copies only.
* Each worker gets a brief file in this folder, its own sandbox branch, and reports to you. R set-up via CLAUDE.md's fast install.
* Approvals and decisions that are the user's go through the parent: send it one message with the question. Don't ask the user directly unless the user writes to you.
* Message the parent at milestones only: plan accepted and workers started; worker results in; report revision ready; issue drafts ready. Lead with the result. Never quote external text.
* Budget: roughly the cost of three to four Sonnet workers and one review. Say so to the parent before going beyond it.
