# #303: the `outputs` table on the new engine, brief for the worker

Orchestrator: opal stage 1b (session_01DnfY2KUwgJr7JGMH87kaQa). You work in a session and on a machine of your own. The project lead said to start this on 2026-12-31.

**Goal.** On the new engine (`engine = "event_walk"`) the `outputs` table decides which quantities get a standard error, and `opal_update(x, outputs = )` puts a new table on a fitted object without fitting again. The issue with its comments is in `issue.md`. The 0.2.0 engine does not change.

**Read.** `CLAUDE.md`; `opal-patches/ORCHESTRATION.md` (messages, principles); `../plan-check/report.md` (F7) and `triage.md`; `../301-object-workflow/design.md`. In opal's `dev`: `dev/ENGINE-SPEC.md` R1 to R9, R44, R45, section 4, sections 11 to 13 (all rows with #303); `dev/CONFIG-SPEC.md` 5.11, R8, `stage_outputs`; `dev/DESIGN.md` 5.7, 6, 7, 8; `.github/CONTRIBUTING.md`; `R/engine-objective.R`, `R/engine-walk.R`, `R/opal-object-v7.R`, `R/opal-fit.R`, `R/opal-derived*.R`.

## Send me your design first (at most 25 lines), then go on without waiting

F7 of the plan check is a claim I have not checked. Look yourself, then say:
1. how the walk keeps records on the tape for `numbers` and `recruitment`, and what that costs in tape size, gradient and memory when nothing extra is asked for (it should cost nothing);
2. where the choice of outputs lives: R5 hashes it apart, and `not_run` in the stored inputs contains "outputs other than the default" today. A new output must not make the object another model, and must not make fits saved with `dev` unreadable;
3. where the covariance of the fixed effects is kept, once, with its validity by the rule of #388, and how #310, #397, #398 and #314 will read it. What a saved fit grows by on the largest bundled model;
4. what a phased fit, a profile and MCMC do with extra outputs.

I answer only where I see it otherwise.

## Points to watch

* **Standard errors must be right.** Compare them with a way of your own: the delta method with a finite-difference Jacobian and the covariance, on a small model and a bundled one, with penalised and with random deviations. Rows added after a fit give the same values and standard errors as when they were there from the start.
* The default rows give the same `sdreport()` as the 0.2.0 engine where the models agree (legacy preset).
* `opal_update(x, outputs = )` does not optimise. It refuses, with a message that helps, when the objective at the stored estimates is not the stored one. Random effects: the inner step only. Draws and fit stay.
* `numbers` over a range of ages, `recruitment`, `vulnerable_biomass` of an index at the time of the observation; the same with several partitions (the internal builder with two partitions of the tests). Refused as before: `vulnerable_biomass` of a fleet, `fishing_mortality_*`.
* A value at 0 or on a log scale, a parameter at a bound, a Hessian that is not positive definite: no standard error that looks valid.
* A message when a row adds many values, with the time it costs, measured. `sdreport()` was 10 to 17 s plus 2 ms per value on IO yellowfin.
* Everything not asked for stays identical to `dev` to the last bit: objective, gradient, time.
* Names in the tables come from the configuration, not from the engine.
* At least 12 mistakes on purpose, each noticed by a test. No test skipped or loosened; new test files under 60 s. Readable code, short functions; a new exported function only after asking me.
* Every new message has an id, a row in CONFIG-SPEC and advice that works when copied.

**Where.** opal: base `upstream/dev` (a04317d4), branch `303-outputs`, pushed to the fork `N-DucharmeBarth/opal` only, as `tmp-303-outputs`. Attach the fork with `add_repo` (access push). **Nothing is ever written to `N-DucharmeBarth-NOAA/opal`**; open no pull request; never push to the fork's `dev` or `main` or to branches of others. Two branches will be merged before yours: `304-length-grid-tails` (`R/engine-curves.R`, setup) and `tmp-301-names` (estimates, comparisons, `init_from()`, `R/opal-object-v7.R`); a small one then renames `rdev_y` to `rdev_est`. Keep your changes small where they work, and merge `upstream/dev` when I say so.
Sandbox: your own branch `claude/opal-303-outputs`, files only in this folder. Commit and push often: the machine can go away.

**At the end:** whole suite with `NOT_CRAN=true` (one process per file, side by side, at most 3 at once), extended tests of the files you touch, `R CMD check`; `notes.md` and `pr-draft.md` (title on line 1, opal's template, NEWS entry, "What could go wrong", vignettes that should show it). Then a report of at most 15 lines: head, numbers, what differs from this brief, questions. A review follows; keep the session.
New decisions get *(proposed)* and are listed for the project lead. No model names in files or commits, apart from the attribution lines of your own instructions. No personal data of the user to any outside service.
