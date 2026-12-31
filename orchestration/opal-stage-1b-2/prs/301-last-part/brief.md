# #301, last part: benchmarks on the new engine, import and clean-up, brief for the worker

Orchestrator: opal stage 1b (session_01DnfY2KUwgJr7JGMH87kaQa). You work in a session and on a machine of your own. The project lead said to start on 2026-12-31. With this #301 is finished, and the pre-release 0.2.9003 follows.

**Goal.** Two pull requests.
1. **Benchmarks:** the harness (`tests/testthat/helper-benchmark*.R`, `dev/`, `benchmark.yaml`) measures the new engine beside the 0.2.0 engine: build, objective, gradient, fit, set-up, memory; with one small model with random recruitment deviations (comment on issue 306, 2026-12-23). `io_yft_makeadfun` goes into the timing check of pull requests only if equal code passes several hosted runs (its build takes one of two times, about 12% apart): measure that first.
2. **Import and clean-up:** every open line of `../../OPEN-ITEMS.md` that names #301 and is not done by the parts B3 and C: go through them one by one and say for each: done where, to do here, or belongs elsewhere. Known: `random = character()` costs a second tape (`.opal_make_tape()`); remove `.opal_adapter_dirichlet_zero()` with its handler; the message for a model with weight at age only and selectivity by length (R58); `opal_from_legacy()` drops a catch of -1 without a message; section 6 of `../../HANDOVER.md` and the corrections at its head; the wording on the Dirichlet-multinomial in the guide to the converter; the labels of the gate.

**Read.** `CLAUDE.md` (the part on benchmarks); `opal-patches/ORCHESTRATION.md`; `../301-object-workflow/design.md` sections 3, 7 (messages: what is not done yet of its table and list belongs to your second pull request) and 8; `../301-profiles-mcmc/decisions.md` (point 4). In opal: `.github/CONTRIBUTING.md`, `.github/workflows/benchmark.yaml`, `dev/ENGINE-SPEC.md` 11 to 13 (rows of #301).

## Points to watch

* The gate must stay meaningful: a pull request is compared with `dev` on the same runner; a deliberate slow-down in a throwaway branch is noticed for the new engine too (see `opal-patches/174-multistart-count-gate/`). The time of the whole check may grow by a third at most: say what you leave out.
* Hosted runs only on `tmp-*` branches of the fork with a temporary push-triggered workflow, never part of a pull request.
* No result of any model changes.

**Where.** opal: base `tmp-301-mcmc` of the fork (rename, #303, profiles, grid, MCMC; its worker is fixing Gemini's findings there: merge it again when I say so); branches `301-benchmarks` and `301-import`, pushed to the fork only, as `tmp-301-benchmarks` and `tmp-301-import`. Attach the fork with `add_repo` (access push).
**How.** At least 15 mistakes on purpose, each noticed by a test. No test skipped or loosened; new test files under 60 s. Readable code, short functions; a new exported function only after asking me. Every message has an id, a row in CONFIG-SPEC and advice that works when copied. New decisions get *(proposed)* and are listed for the project lead.
Sandbox: files only in this folder, on a branch of your own. Commit and push often: the machine can go away. No model names in files or commits, apart from the attribution lines of your own instructions. No personal data of the user to any outside service.
**Nothing is ever written to `N-DucharmeBarth-NOAA/opal`**; open no pull request; never push to the fork's `dev` or `main` or to branches of others.
**At the end:** whole suite with `NOT_CRAN=true` (one process per file, side by side, at most 3 at once), extended tests concerned, `R CMD check`; `notes.md`, `pr-draft.md` (title on line 1, opal's template, NEWS entry, "What could go wrong", vignettes, the two closing lines); a report of at most 15 lines. A review and Gemini follow; keep the session.

**Send me first** at most 20 lines: the plan of the benchmarks with their expected time, and your list of the open lines. Then go on without waiting unless I object.
