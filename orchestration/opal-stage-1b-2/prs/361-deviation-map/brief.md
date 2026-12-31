# #361 with #373: the map of the deviations and their bias adjustment, brief for the worker

Orchestrator: opal stage 1b (session_01DnfY2KUwgJr7JGMH87kaQa). You made the study; now build it. The project lead said to start on 2026-12-31.

**Goal.** On the new engine: deviations by step, by year, fixed and shared through the map of the configuration (R33, R34); one function for "the bias adjustment of this way of estimating" (R35); simulation with shared values; `opal_bias_adjust()`, `methot_taylor_ramp()` and `opal_tune_sigma_r()` on objects of the new engine, writing into the configuration (#373). `init_from()` and the adjustment of a fit.

**Read.** `issues.md` here; `../361-shared-deviations/report.md` and `decisions.md` (the weight is followed, no option; the two plans told to the project lead); `../../OPEN-ITEMS.md`, every line with #361, #373 or #377; `../301-starts-profile/review-b.md` (an estimate for several years: `also`); `../301-mcmc/triage.md` (draws carry their b). In opal: `dev/ENGINE-SPEC.md` section 7, end of 6, 11 to 13; `dev/DESIGN.md` 5.4, 6, 7; `dev/CONFIG-SPEC.md` 5.3, 5.12.

## Points to watch

* **Identity map: nothing changes**, to the last bit, for every bundled model on both presets; the legacy preset keeps the objective of 0.2.0 with fixed and shared deviations (R36).
* The formulas of the report, with its closed cases as tests; mean recruitment on the curve in simulation; the SE of a deviation at a bound as if it were not there *(proposed)*, with shared ones too (not tested in the study).
* **b by estimation mode is one function** of map, random set and mode, called when a tape is made (R9): penalised, Laplace, sampled; phases (#281 will call it), profiles (the pinned element keeps its b), MCMC, projections (#310). Results of Laplace fits and MCMC of models with a ramp change, as decided: list which bundled models and by how much.
* Weights: b follows lambda under the default preset; the message names the implied SD; lambda 0 as decided.
* Names of an estimate for several years: `recruitment_deviation[2003]` for a year; in `opal_estimates()`, `opal_profile()`, `init_from()`, `opal_compare()`, draws and tables all steps are named or found.
* The scale of the deviations under MCMC is one switch in one place (#351).
* `init_from()`: takes the b that the fit used and says when it replaces a ramp *(proposed, R35)*; whether it should leave fixed values of `cfg` alone: say what you would do, with an example, and I ask the project lead.
* The message `fit_sigma_r_estimated` on the new engine. Rows that share a value but have two different `init`.

**Where.** opal: branch `361-deviation-map`, pushed to the fork only, as `tmp-361-deviation-map`, base `tmp-301-mcmc` of the fork (it has the rename, #303, profiles, grid and MCMC; its worker is fixing Gemini's findings there, so merge it again when I say so). Attach the fork with `add_repo` (access push).
**How.** At least 15 mistakes on purpose, each noticed by a test. No test skipped or loosened; new test files under 60 s. Readable code, short functions; a new exported function only after asking me. Every message has an id, a row in CONFIG-SPEC and advice that works when copied. New decisions get *(proposed)* and are listed for the project lead.
Sandbox: files only in this folder, on a branch of your own. Commit and push often: the machine can go away. No model names in files or commits, apart from the attribution lines of your own instructions. No personal data of the user to any outside service.
**Nothing is ever written to `N-DucharmeBarth-NOAA/opal`**; open no pull request; never push to the fork's `dev` or `main` or to branches of others.
**At the end:** whole suite with `NOT_CRAN=true` (one process per file, side by side, at most 3 at once), extended tests concerned, `R CMD check`; `notes.md`, `pr-draft.md` (title on line 1, opal's template, NEWS entry, "What could go wrong", vignettes, the two closing lines); a report of at most 15 lines. A review and Gemini follow; keep the session.

**Send me first** a design of at most 25 lines: tables and functions, what changes for existing models with numbers, and in how many pull requests (I expect two: map and density; adjustment and the three functions). Then go on without waiting unless I object.
