# #301 C3: MCMC on the new engine, brief for the worker

Orchestrator: opal stage 1b (session_01DnfY2KUwgJr7JGMH87kaQa). You work in a session and on a machine of your own. You take over from the worker of the other parts of #301 (session_01DnfY2Gqj1Egw1SmvZ8DR8H), which stays for the fixes of its own pull requests.

**Goal.** On the new engine: `opal_mcmc()`, `opal_attach_mcmc()`, `opal_grid_mcmc()`, `opal_grid_draws()`, `opal_check(scope = "mcmc")`, and `opal_posterior()`. With it issues 410 (warning on a lambda under MCMC) and 411 (memory of the Hessian).

**Read.** `CLAUDE.md`; `opal-patches/ORCHESTRATION.md`; `../301-profiles-mcmc/plan.md` (part C3) and `decisions.md`; `notes.md` in this folder (the trial); `../301-object-workflow/design.md`; the lines on MCMC in `../../OPEN-ITEMS.md`; `../301-starts-profile/review-b.md` (D3: a point of a profile) and `../301-grid/review-b.md` (D4). In opal: `dev/ENGINE-SPEC.md` R1 to R9, R33, R35, R52, R55, R62 (on `tmp-303-outputs`), rows of #301, #410, #411 in 11 to 13; `dev/DESIGN.md` 2, 5 to 8; `.github/CONTRIBUTING.md`; `R/opal-mcmc*.R`, `R/opal-posterior.R`, `R/opal-check*.R`. The text of issues 410 and 411 is on upstream: ask me if you need it, the short form is in the plan.

## Points to watch

* **The draws are of the right density.** Compare the tape for sampling with the objective: same value and gradient up to the documented constants, bounds and transformations included; a small model whose posterior is known by integration on a grid of values; the 0.2.0 engine under the legacy preset with the same seed or within Monte Carlo error.
* **Bias adjustment:** under the default rows b is 1. Sampled deviations with b below 1 give the warning; each draw record keeps the b it was sampled with (R35), so that #361 can tell old draws.
* **What belongs to what:** draws are of one model and one fit (`target_id`); draws attached to another model, map, prior or data are refused; `opal_update(x, outputs = )` keeps them (#303).
* **`opal_check_draws()`** goes through the numeric pass for each draw: measure on `io_yft` and make it as fast as it can be without leaving a draw out. First `.opal_check_engine_inputs()` (Gemini on #304).
* **Processes.** The chains load the installed opal: when the loaded opal is another one (after `load_all()`), parallel chains stop with a clear message *(proposed)*. `cores = 1` works always.
* **#411:** the option in the taped function, as in the trial; put back after use, also after an error. For today's engine too only if the numbers of 0.2.0 stay the same to the last bit; else tell me, the project lead decides that.
* **`opal_mcmc(laplace = TRUE, metric = "unit")` keeps no draws today, on both engines** (`skip_optimization = TRUE`). Fix it on both, with a test and a NEWS entry of its own; check that the chains then start at the fit and how long the extra optimisation takes on a real model, or give SparseNUTS what it misses.
* A point of a profile, a scenario of a grid, a model without random effects, with fixed or shared deviations, with several versions of a curve. A lambda (#410).
* Names of draws are those of `opal_estimates()` where a user sees them; the stored vectors keep the engine's.
* The tests written beforehand by the test author (`tests/testthat/test-spec-301-mcmc.R`, if it is not there: ask me) apply unchanged but for names.
* At least 15 mistakes on purpose, each noticed by a test. No test skipped or loosened; new test files under 60 s; sampling tests with a fixed seed and short chains, and one longer one among the extended tests.
* Readable code, short functions; a new exported function only after asking me. Every message has an id, a row in CONFIG-SPEC and advice that works when copied.

**Where.** opal: base `tmp-301-mcmc` on the fork (4802247b: grid with profiles and rename merged; it changes no more than that), your work on the same branch. Attach the fork with `add_repo` (access push). **Nothing is ever written to `N-DucharmeBarth-NOAA/opal`**; open no pull request; never push to the fork's `dev` or `main` or to branches of others. The rename, profiles and the grid are in review: their fixes come to you by merges when I say so.
Sandbox: your own branch `claude/opal-301-mcmc`, files only in this folder. Commit and push often: the machine can go away.

**Send me** a short design first (at most 20 lines: the form of the draw record, the tape, the processes, what changes on today's engine), then go on without waiting unless I object.
**At the end:** whole suite with `NOT_CRAN=true` (one process per file, side by side, at most 3 at once), extended tests concerned, `R CMD check`; `notes.md`, `pr-draft.md` (title on line 1, opal's template, NEWS entries, "What could go wrong", vignettes); a report of at most 15 lines. Two reviews and Gemini follow; keep the session.
New decisions get *(proposed)* and are listed for the project lead. No model names in files or commits, apart from the attribution lines of your own instructions. No personal data of the user to any outside service.
