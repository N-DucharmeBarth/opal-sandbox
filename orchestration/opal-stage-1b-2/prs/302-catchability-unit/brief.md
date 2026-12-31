# #302: uncentred catchability, brief for the worker

Orchestrator: opal stage 1b (session_01DnfY2KUwgJr7JGMH87kaQa). You work in a session and on a machine of your own. The project lead said to start on 2026-12-31.

**Goal.** The setting `catchability_unit` (`"centred"`, `"uncentred"`) with start values, bounds, prior, migration (`config_format` 3), `opal_catchability()` on the new engine, and messages. The engine calculates both already (`.opal_engine_index_mean()` or its neighbour in `R/engine-objective.R`). Both presets keep `"centred"` until the new engine is the default (as `length_grid_tails`, #304: one place to change).

**Read.** `CLAUDE.md`; `opal-patches/ORCHESTRATION.md`; `issue.md` here; `../304-length-grid-tails/` (the last setting of this kind: how it was built, and what the reviews found); `../plan-check/report.md` F1, F8, F11. In opal: `dev/ENGINE-SPEC.md` section 8, 9.1, 9.2, 11 to 13 (rows of #302); `dev/CONFIG-SPEC.md` 5.2, 5.12 "Catchability unit"; `dev/DESIGN.md` 5 to 8; `.github/CONTRIBUTING.md`.

## Points to watch

* **Where the start is calculated** (F11): in `opal_config()` it is out of date after an edit of B0, growth or selectivity; in `opal_setup()` the table does not show it. #435 (`tmp-360-min-age`) has just solved the same question for the default fecundity: no value in the table (NA), calculated at setup, said in print and summary. See whether that form fits here too, and say what a user sees.
* The prior on the uncentred q: lognormal, SD 5 (decided 2026-12-22), to be tried on real models with several indices **before it is final**: B0, depletion and their SEs with SD 5, 1.5 and no prior, on the bundled models and the case studies here that convert; in `study/`, with a short table for the project lead.
* One estimated q for each index: both units give the same fit without prior and bounds. Shared q, q in blocks, fixed q, creep, hyperstability, index in numbers, extra SD.
* Migration of format 2: rules of R41, never silent; what a stored fit of either format gives; `init_from()`, `opal_compare()` and `opal_estimates()` between the two units (another unit is another scale: refuse, convert or name; see how B3 of #301 did it).
* The 0.2.0 engine cannot run `"uncentred"`: say so as for `length_grid_tails = "accumulate"`.
* No result of an existing model changes, to the last bit, on both engines.

**Where.** opal: base `upstream/dev` (925b6f48) with branch `301-rdev-est` of the fork merged in; branch `302-catchability-unit`, pushed to the fork only, as `tmp-302-catchability-unit`. Attach the fork with `add_repo` (access push). Beside you: `tmp-360-min-age` (setup, default fecundity), `tmp-301-mcmc`, `tmp-361-deviation-map`: keep your changes small where they work.
**How.** At least 15 mistakes on purpose, each noticed by a test. No test skipped or loosened; new test files under 60 s. Readable code, short functions; a new exported function only after asking me. Every message has an id, a row in CONFIG-SPEC and advice that works when copied. New decisions get *(proposed)* and are listed for the project lead.
Sandbox: files only in this folder, on a branch of your own. Commit and push often: the machine can go away. No model names in files or commits, apart from the attribution lines of your own instructions. No personal data of the user to any outside service.
**Nothing is ever written to `N-DucharmeBarth-NOAA/opal`**; open no pull request; never push to the fork's `dev` or `main` or to branches of others.
**At the end:** whole suite with `NOT_CRAN=true` (one process per file, side by side, at most 3 at once), extended tests concerned, `R CMD check`; `notes.md`, `pr-draft.md` (title on line 1, opal's template, NEWS entry, "What could go wrong", vignettes, the two closing lines); a report of at most 15 lines. A review and Gemini follow; keep the session.

**Send me first** a design of at most 20 lines with your choice on the start values, then go on without waiting unless I object. Send the table on the prior as soon as you trust it.
