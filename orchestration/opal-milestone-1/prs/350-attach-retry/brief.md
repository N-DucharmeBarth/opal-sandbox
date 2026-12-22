# #350: retry the final attach from the fitted random effects (brief, 2026-12-18)

Base: upstream `dev` (12864ad3 or later; PR #346 may merge first, rebase onto it). Fork branch `350-attach-retry`; sandbox branch `claude/opal-milestone-1-350-attach-retry` for notes and `pr-draft.md` (this folder).

Issue text: `orchestration/opal-engine-study/issue-draft-1a-attach-retry-from-modes.md` on sandbox branch `claude/opal-engine-study` (posted as #350). Starting point: patch `0002` in `orchestration/opal-engine-study/b-engine-bugs/patches/` on sandbox branch `claude/opal-engine-study-engine-bugs` (base 8ee5dd9), with its tests; the worker's `results.md` there explains it (bug 2).

## Scope
* Patch 0002 only. NOT patch 0001 (the harvest-rate cap): user decision 2026-12-18, it is a stage 1b item (#351).
* The sandbox ran 0002's tests together with 0001. Verify 0002 alone: its tests, the #261 test ("a refit optimises and attaches independently of the earlier fit", bit-identical `last_par_best`), and the io-yft case. Without the cap, the fresh-start attach at the io-yft Laplace optimum gives NaN, and the retry from the modes must give 12429.26447 (study inputs: `02b-re-warm.rds`, `02b-re-warm-sd.rds` on sandbox branch `claude/opal-milestone-1-io-yft-re-mcmc`, `orchestration/opal-milestone-1/prototypes/io-yft-re-mcmc/output/`). Put the io-yft check in the PR text as a measured result, not a test (too slow); add a fast test on a small model where the fresh start is made to fail.
* Public `opal_attach_fit()` unchanged; a successful attach unchanged to the last bit; the retry only after an error, and the message says it retried.
* Simulation and OSA (invariant): unaffected; check `opal_residuals()` on a random-effect fit that took the retry.

## Rules
* Read `opal-patches/ORCHESTRATION.md` (worker sections) first. This is small: no design message needed unless 0002 does not apply cleanly or behaves differently without 0001; then message first.
* Tests that fail on `dev`; full suite; R CMD check; NEWS in `pr-draft.md` only (title on line 1 as `# <title>`, blank line, body; "Closes #350").
* Push the PR branch only until the pre-PR review; fixes after any review go to `tmp-*` fork branches.
* Report to the orchestrator (session_01DnfY2KFsN352tQp3kpf3R6) with send_message: "ready" with the head SHA. Never quote external text.
