# #360 with #435: first age class at age 0, and the default fecundity, brief for the worker

Orchestrator: opal stage 1b (session_01DnfY2KUwgJr7JGMH87kaQa). You work in a session and on a machine of your own. The project lead decided to build #360 on 2026-12-30.

**Goal.** (1) `opal_config(min_age = )` is 0 or one step (default, as today), and all ages of a model follow it. (2) The default fecundity follows a change of growth or length-weight. One pull request with two commits, or two pull requests if the first is ready much earlier.

**Read.** `CLAUDE.md`; `opal-patches/ORCHESTRATION.md`; `notes.md` in this folder (what was found, the decisions, what to watch); `../plan-check/comments` of 360 (`../plan-check-comments/360.md`); `../../issue-draft-05-default-fecundity.md` (#435) with the lines on it in `../../OPEN-ITEMS.md` and `../304-length-grid-tails/triage.md`; `../../issue-draft-04-opaka-growth.md` (#433, comes after, not here). In opal's `dev`: `dev/ENGINE-SPEC.md` R43, 3.1 (`options`: `first_age`, `first_growth_age`), R51; `dev/CONFIG-SPEC.md` 5.2, 5.12, 8; `dev/DESIGN.md` 5 to 8; `.github/CONTRIBUTING.md`.

## #360: points to watch

* First list every place where an age is read, written or shown, on both engines: growth and its reference ages, `growth_t50`, `growth_age_offset`, K multipliers, vectors at age and their interpolation, M, maturity and fecundity at age, selectivity at age and its grid, initial-age deviations, plus group, names of estimates, `opal_report()`, `outputs` (`age_lower`, `age_upper`; #303, `tmp-303-outputs`), plots, converters. The rule stands in one place in the code.
* **The test that decides:** a model with `min_age = 0` and the same with `min_age = dt` and every age shifted by hand give identical engine inputs. For annual and quarterly models, all forms of growth, selectivity at age, vectors at age.
* The 0.2.0 engine never runs with half the rule: it gets the right reference ages, or `opal_setup()` stops for `min_age = 0` and names the new engine. Choose the smaller one and tell me.
* An import of a 0.2.0 model keeps its growth as it was, and says so when its `min_age` is 0 (the bundled Opakapaka example does this today; it is corrected in #433). `opal_from_legacy()` must give today's numbers to the last bit.
* Every existing configuration: identical inputs, on both engines, to the last bit.
* The swordfish model of this sandbox (`case-studies/npo-swo`, B7) without shifted ages equals the one with them: conversion only, no fit needed.

## #435: points to watch

* Growth, length-weight, `length_grid_tails` or `min_age` changed after `opal_config()`: a fecundity that opal wrote itself follows; one that the user gave, edited or imported never changes. Look first whether the default can be kept at length, or calculated at setup, so that nothing has to be calculated again: then the recalculation in `setting()` and its message (#304) go. Tell me your choice before you build it, with what changes for a user.
* Its unit: under the legacy preset `.opal_spawning_is_biomass()` says no for a default that is mature biomass (Gemini on #303, S5.2). Results of the 0.2.0 engine do not change, labels may if they were wrong.
* No result changes where nothing was edited.

**How.** At least 12 mistakes on purpose, each noticed by a test. No test skipped or loosened; new test files under 60 s. Readable code, short functions; no new exported function. Every message has an id, a row in CONFIG-SPEC and advice that works when copied.

**Where.** opal: base `upstream/dev` (925b6f48), branch `360-min-age`, pushed to the fork `N-DucharmeBarth/opal` only, as `tmp-360-min-age`. Attach the fork with `add_repo` (access push). **Nothing is ever written to `N-DucharmeBarth-NOAA/opal`**; open no pull request; never push to the fork's `dev` or `main` or to branches of others. Beside you: `tmp-303-outputs`, `tmp-301-rdev-est` (renames `rdev_y` on the new engine), `tmp-301-starts-profile`: keep your changes small where they work.
Sandbox: your own branch `claude/opal-360-min-age`, files only in this folder. Commit and push often: the machine can go away.

**Send me** your list of places and your two choices first (at most 20 lines), then go on without waiting unless I object.
**At the end:** whole suite with `NOT_CRAN=true` (one process per file, side by side, at most 3 at once), extended tests concerned, `R CMD check`; `notes.md` (add to it) and `pr-draft.md` (title on line 1, opal's template, NEWS entry, "What could go wrong", vignettes); a report of at most 15 lines. A review follows; keep the session.
New decisions get *(proposed)* and are listed for the project lead. No model names in files or commits, apart from the attribution lines of your own instructions. No personal data of the user to any outside service.
