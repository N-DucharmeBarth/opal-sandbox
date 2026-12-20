# Fable revision of the plan-first engine report with phase 3 (brief)

You are revising `orchestration/opal-engine-study/engine-study-plan.md` (branch `claude/opal-engine-study-plan`, 5f97599b; about 10,400 words). It is the source of the shared document "opal's estimation engine: findings and work plan", written for stock-assessment colleagues: plan first (summary, work plan now / 1b / later, two design questions), then evidence by question, caveats, figures, where the files are. Keep its voice, structure and rules: diagnostics before management quantities; every number as in its source, measured vs estimated "(e)" kept; no shorthand worker letters in the reader-facing text except in the files section; no branch or commit ids outside the files section.

Work in the worktree you are given (branch `claude/opal-engine-study-plan`); commit once with message "Engine study plan: phase 3 compatibility revision" and the attribution lines below; push to `origin claude/opal-engine-study-plan` (fetch and fast-forward first; never force).

## Sources (read these; do not re-run anything)

On `origin/claude/opal-engine-study` (e0860058 or later; read with `git -C /home/user/opal-sandbox show origin/claude/opal-engine-study:<path>`):
* `orchestration/opal-engine-study/sources-index.md` §13 and `factual-notes.md` (sections "Binding user decisions for the production lean population loop" and "Phase 3"): the index of every phase 3 result and its caveats. Read the notes before quoting any number.
* `orchestration/opal-engine-study/phase-3-plan.md` and `phase3/README.md` (the interface contract), then each worker's `phase3/<x>/results.md`: `k` (base and identity), `a` (state-space states), `b` (catch and cap), `c` (lean likelihoods and dynamics), `e` (operator walk), `d` (integration and compatibility matrix, recommendation; `d/output/matrix.md`, `matrix-summary.md`), `t` (end-to-end timings), `f` (lean Baranov, unfished trajectory, per-step cap bound).
* opal's `dev/DESIGN.md` §2 principle 2 and §5 (5.1-5.3, 5.8): clone `https://github.com/N-DucharmeBarth-NOAA/opal` read-only if you need it (do not write to it).

## What to change

1. **New section "Compatibility with the stage 1b design"** (place it after the work plan and design questions, before the evidence, or as the first evidence question; your call, stated in the summary). Content:
   * what was tested and how: opal itself with option-gated changes, options off bit-identical to the current development version on three models; the compatibility matrix (dimensions, 116 + 5 cells, 79 work, 37 work with caveat, 0 conflict after fixes), with a compact version of D's table (grouped rows, not all 121) and the recurring caveats;
   * the six failures before fixes: two real design conflicts (Baranov under the operator walk applied M twice, fixed by a design rule: a removal declares whether it owns an interval; the deviation map was inert under random states) and four patch artefacts; what each teaches for the 1b contract (row-local observation operators; lean outputs as the operator walk's own taping mode; the terminal state as an explicit record);
   * the operator walk (`ops`) as the 1b event architecture: exact, same tape as the lean walk, reads like the model's timeline;
   * the DESIGN §5.1 row (no time dimension on the state vs the N history as the random effect under state-space) and the readability column (lines changed; does the code read like the model);
   * **F's points, which the revision must carry**: the D3 x unfished-trajectory bug (a Baranov removal owning its interval skipped M on the unfished numbers; invisible to objective-exactness tests, caught only by comparing the reported quantities; fixed by applying survival to the unfished numbers when they are not part of the removal), so **comparison of reported quantities (ADREPORT) belongs in the 1b reference harness**; the unfished trajectory costs nothing on the tape, so **dropping it (skip0) is removed from the plan**; the cap's extra cost with per-step selectivity falls to +3.2% (io-yft) and +0.7% (WCPO) with a precomputed data bound; lean Baranov is exact but its inner Hessian is 5.1x lean Pope's, so a Baranov Laplace fit on io-yft stopped unconverged at 45 min (penalised fits are fine); this bears on the Baranov design question;
   * **T's end-to-end times** (with the binding settings: unfished trajectory kept): io-yft Laplace 96.8 -> 13.1 min (7.4x; tape savings 3.0x and driver 3.1x, sub-multiplicative), WCPO with the per-year deviation map 75.8 -> 19.9 min; penalised fits 1.7x and 1.9x; **no Laplace fit reached max |gradient| < 1e-3**; with T's caveats (concurrent jobs, the fast driver stops at a different point).
2. **Update what phase 3 changes elsewhere**, and say so where a conclusion changes:
   * the work plan (§2): the recommended 1b combination (deterministic state by default; scalar cap on F with the data bound; lean multinomial, Dirichlet-multinomial kept plain; the operator walk; the tape diet; state-space as an option), the binding decisions (time-varying selectivity allowed; unfished trajectory kept; Baranov as well as Pope), ADREPORT comparison in the reference harness, and anything now done or no longer needed;
   * design question 3.1 (the cap, #351): the scalar cap's measured cost and behaviour (exact when slack, finite where the current code gives NaN; +0.5-2.6% tape; the infeasible-catch penalty scale as an open item);
   * design question 3.2 (state-space): it works inside opal with the known-catch cap and stays sparse (nnz linear in T), outer iteration about T^1.2-1.46 against T^2.1-2.2, but memory limits it (12.3 GB at T = 192, out of memory at io-yft's 256 on 15 GB; about 16 MB per composition in the Hessian build, estimated); it needs row-local observation operators;
   * Baranov: catch equation, exact lean form, expensive under Laplace;
   * WCPO (§4.3): no phase 3 configuration converged; it remains a property of the model and its information;
   * untested items and caveats (§5), figures (§6, add any phase 3 figures that exist; list paths), files (§7: add phase 3 folders and fork branches).
3. Keep the length in check: the new section about 1,200-1,800 words; elsewhere replace rather than append where phase 3 supersedes.

## Output

The revised `engine-study-plan.md`, pushed. Then a short final reply: the commit SHA, the section you added and where, the conclusions phase 3 changed, and every new or changed number with its source file (a list the fact-check will use).

Attribution lines for the commit message:

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01DnfY2J5J6dvSoQcfPPtUSm
