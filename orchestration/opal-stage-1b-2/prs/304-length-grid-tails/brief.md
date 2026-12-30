# #304: fish beyond the length grid, brief for the worker

Orchestrator: opal stage 1b (session_01DnfY2KUwgJr7JGMH87kaQa). You work in a session and on a machine of your own. The project lead said to start this on 2026-12-30.

**Goal.** The setting `length_grid_tails` (issue 304; text: `../../../opal-stage-1b/issue-draft-12-length-grid-tails.md`) on the new engine: `"renormalise"` (0.2.0: each age's length distribution is cut at the grid and rescaled) or `"accumulate"` (fish beyond the grid go in the first and last bin, as Stock Synthesis does). And numbers from which the project lead chooses the value of the **default** preset. **That choice is open:** the *(proposed)* in ENGINE-SPEC is a proposal, not a decision. Until it is made, both presets give `"renormalise"`, set in one place, so that no result changes. The legacy preset stays there in any case.

**Read.** `CLAUDE.md`; `opal-patches/ORCHESTRATION.md` (messages, principles); `../417-length-within-age/` (the last rule of this kind in `R/engine-curves.R`; it follows from the preset alone, whereas this one is a setting that a user can give). In opal's `dev`: `dev/ENGINE-SPEC.md` sections 9, 11, 13 (all rows with #304), R49, R58 to R61; `dev/CONFIG-SPEC.md` (settings, messages, section 10); `dev/DESIGN.md` sections 5 to 8; `.github/CONTRIBUTING.md`; `R/engine-curves.R`, `get_pla()` in `R/selectivity.R` and every function that calls it.

## Points to watch

* First find every place that uses the distribution of length at age: predicted compositions, selectivity, weight, maturity and M at length turned into values at age, tables and starts made at setup, messages. The setting acts on all of them alike, or you say why not. Both values work with estimated growth (values and gradients on the tape) and by partition (R59 to R61).
* `"accumulate"`: the shares of an age sum to 1 without the division and without the 1e-12. No NA and no jump in value or gradient when nearly all fish of an age lie beyond one end, or none do.
* The first and last bin then hold smaller and larger fish than their limits say, but weight, maturity and selectivity are read at the bin's middle, as in Stock Synthesis. Say what that does and when it matters; propose no more than the setting.
* Look in Stock Synthesis' own documentation or source for how it treats both ends (population bins against data bins), and give the source. Do not state it from memory.
* `"renormalise"` stays identical to today to the last bit, on both engines. The 0.2.0 engine does not learn `"accumulate"`: `opal_setup()` must not run it in silence with the other rule; use the ways that `dev` already has for what only the new engine can do (`.opal_setup_message_new_engine_only()`, the stage checks), and tell me which you chose. A stored configuration without the setting: `"renormalise"`.
* `setup_bins_grid_short` and `setup_mortality_length_bins` are reworded where they are not true for one of the values. A message has an id, a row in CONFIG-SPEC and advice that works when copied.
* Reference: a length-at-age matrix of Stock Synthesis from a case study of this sandbox, equal to 1e-8 or to the digits that the file has (say which). Store only the small part that the test needs. Write a second calculation of your own by plain loops.
* At least 12 mistakes on purpose, each noticed by a test. No test skipped or loosened; new test files under 60 s; tests on short grids at both ends.
* Readable code, short functions, no new exported function. Credit where an idea or code is taken from.

## The numbers for the choice

For the bundled models and those case studies here that convert without new work: how much of each age lies beyond the grid, at each end; then fits on the new engine under the default preset with each value, all else equal: B0, spawning biomass over time, depletion, the parameters that move most (in standard errors), the likelihood by component, convergence, time of a fit and of a gradient. Also a case with a grid that ends too low (cut the grid of one bundled model by some bins) and one that starts too high, because there the two should differ. Compare with Stock Synthesis where the case study has its result. If the bundled models hardly differ, say so plainly. Check that both fits converged before you compare them, and start each from the other's result once when they differ. Scripts and tables go in `study/`; end with one short table and a recommendation with its reasons, in `study/README.md`.

**Where.** opal: base `upstream/dev` (537af4df), branch `304-length-grid-tails`, pushed to the fork `N-DucharmeBarth/opal` only, as `tmp-304-length-grid-tails`. Attach the fork with `add_repo` (access push). **Nothing is ever written to `N-DucharmeBarth-NOAA/opal`**; open no pull request; never push to the fork's `dev` or `main` or to branches of others.
Fitting on the new engine is in pull request 432 (branch `301-fits`, head 9992dbe1), not merged yet. Build on `dev`; for the fits merge your branch and `301-fits` in a local branch that you do not push. When 432 is merged I tell you, and you merge `upstream/dev`. 432 changes the lifecycle files, `R/lambdas.R` and `R/opal-values-v7.R`; #427 (`tmp-427-setup-gaps`) changes `R/opal-setup.R` and `R/opal-structure.R`: keep your changes in those small.
Sandbox: your own branch `claude/opal-304-length-grid-tails`, files only in this folder. Commit and push often: the machine can go away.

**Send me the numbers first**, as soon as you trust them (at most 15 lines): the project lead can then choose while you finish.

**At the end:** whole suite with `NOT_CRAN=true` (one process per file, side by side, at most 3 at once), extended tests of the files you touch, `R CMD check`; `notes.md` and `pr-draft.md` (title on line 1, opal's template, NEWS entry, "What could go wrong", which vignettes and articles change with each choice). Then a report of at most 15 lines: head, numbers, what differs from this brief, questions. An Opus review follows; keep the session.
New decisions get *(proposed)* and are listed for the project lead. No model names in files or commits, apart from the attribution lines of your own instructions. No personal data of the user to any outside service.
