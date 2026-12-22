# Narrow fact-check G: phase 3 revision of engine-study-plan.md

Check the phase 3 revision of `orchestration/opal-engine-study/engine-study-plan.md` (branch `claude/opal-engine-study-plan`: before 5f97599b, after bf23379c). **Scope: only new and changed text**: `git -C /home/user/opal-sandbox diff 5f97599b bf23379c -- orchestration/opal-engine-study/engine-study-plan.md` (fetch first). Do not re-run fits; recompute only from stored outputs where a number is not in a source text.

Sources: `sources-index.md` §13 and `factual-notes.md` (sections "Binding user decisions…" and "Phase 3") on `origin/claude/opal-engine-study`, and the workers' `phase3/<x>/results.md` (k, a, b, c, e, d, t, f) with their outputs (also on disk at `/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/`). Form your own reading; the revision is the claim under test.

## Checks

1. Every new or changed number: present in its source with the same value, units, model (phase 3's io-yft is the bundled `io_yft_data`, not the study model), configuration and condition (load, cap, stopped or unconverged); estimates labelled "(e)".
2. Stopped, capped or unconverged runs are not presented as results (no Laplace fit in T reached max |gradient| < 1e-3; the Baranov Laplace fit was stopped at 45 min; WCPO converged in no phase 3 configuration; A's state-space runs beyond T = 192 ran out of memory).
3. Conclusions that phase 3 changes are said to change; nothing in phase 1-2 text was altered without cause.
4. The writer flagged these for you specifically: D's inconsistent count of state-space operator-walk cells (16 vs 24); `simulate()` failing for random-effect models on dev (milestone-1 draft 35) against D's simulate at a random-effect fit giving identical data; "load 5" for the 1.20 exponent (D: 4.7-5.9); the "3-line" unfished-trajectory fix (F: +3/-3); "roughly halve the cost per call" on WCPO (D: "about half of dev's"); the qualification that WCPO with one deviation per year is "a stable stopping point, not yet a verified optimum" (phase 3 rerun: indefinite finite-difference Hessian, eigenvalue -167, vs phase 2's positive-definite Schur Hessian): is that reading of D right?
5. Work plan items 22 and 23 and the rewritten items 5, 10-13 and 19: each supported by the cited evidence and consistent with the binding decisions (time-varying selectivity allowed; unfished trajectory kept; Baranov as well as Pope).
6. Fork branch ids in section 8 match the sources.

## Output

Write your review (not in the plan branch) to `/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/g-fact-check/review.md` (do not commit; the orchestrator commits it): a numbered list of corrections, each with section and short quote, what the source says (path, value), corrected text, and severity (changes a conclusion / wrong number / missing label or condition / wording); then the flagged items confirmed or corrected; then anything you could not check. Final reply: the number of corrections by severity and the most serious ones.
