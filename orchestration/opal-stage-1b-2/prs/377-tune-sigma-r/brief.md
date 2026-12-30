# #377: `opal_tune_sigma_r()`, brief for the worker

Orchestrator: opal stage 1b (session_01DnfY2KUwgJr7JGMH87kaQa). You work in a session and on a machine of your own.

**Goal.** One exported function beside `opal_bias_adjust()` that finds `sigma_r` for penalised fits, on **today's engine** (0.2.0). opal's objective does not change. Decided by the project lead on 2026-12-23: both methods, `"update"` (default) and `"ss3"`; both return an ordinary fit with `sigma_r` fixed at the answer; a message when a penalised fit estimates `sigma_r` directly.

**Read.** On sandbox `main`: `orchestration/opal-milestone-1/issue-draft-38-sigma-r-penalty.md` (the issue: decision, five points to settle, acceptance; it is binding) and `orchestration/opal-milestone-1/prs/sigma-r-penalty/results.md` with `study/` (the evidence and its scripts). In opal: `R/recruitment.R` and all of `opal_bias_adjust()`, `opal_fit()`, `init_from()`; `dev/DESIGN.md` 5.6, 6, 7 and the decision log; `dev/ENGINE-SPEC.md` 12 (row #377) and R33 to R36; `.github/CONTRIBUTING.md`. In the sandbox: `CLAUDE.md`, `opal-patches/ORCHESTRATION.md` (messages, standing principles).

**First, before the code:** a design note `design.md` in this folder (at most two pages): arguments and return value, stopping rules, what counts as a failure and what the function then returns, how the five points are to be settled and by which runs, what has to change when #361 (deviations shared by steps, b by estimation mode) and the new engine arrive. Send me its main points in at most 15 lines (`send_message`), then go on without waiting; I answer if something must change.

**Rules.**
* Statistical correctness comes before speed. No false answer: a `sigma_r` that collapses, reaches a limit or does not settle is never returned as an estimate, and the function says why.
* Test the two methods on the study's own data sets first (a subset, seeds as in its scripts), then promise in the help only what the runs show. Say in numbers how the results compare with the study's table.
* Point 1 (search over fixed values for `"ss3"`) and point 2 (faster steps) are investigated with a fixed effort: if they do not pay off, say so and keep the simple way.
* Fits that do not call the function stay identical: objective, gradient, results, time. The new message is the only difference, and only for a penalised fit that estimates `sigma_r`.
* Tests: numbers from another route (SS3's formula by hand, a small model), a collapsed case, one that does not settle, a case with initial-age deviations, fixed deviations and bounds. At least 15 mistakes on purpose, each noticed. No test skipped or loosened. Keep the test files short in time (under 60 s each); long runs go into this folder as a study, not into the package.
* Credit in help, NEWS entry, DESIGN and ENGINE-SPEC: Methot and Taylor (2011), Stock Synthesis (Methot and Wetzel 2013) and r4ss, as the issue says.
* Decisions that are new get *(proposed)* in the documents and are listed for the project lead.
* Readable code: short functions, plain names and comments.

**Where.** opal: base `upstream/dev` (07db2d71 now), branch `377-tune-sigma-r`, pushed to the fork `N-DucharmeBarth/opal` only as `tmp-377-tune-sigma-r`. Attach the fork with `add_repo` (access push). **Nothing is ever written to `N-DucharmeBarth-NOAA/opal`**, no pull request is opened; never push to the fork's `dev` or `main` nor to branches of others. opal pull request 428 is open: when it is merged, merge `upstream/dev` in and give the function its row in `.opal_engine_functions` (`R/opal-gate.R`).
Sandbox: your own branch `claude/opal-377-tune-sigma-r`; files only in this folder. Commit and push often: the machine can go away.

**At the end:** whole suite (each test file in its own process, side by side), extended tests, `R CMD check`, one run on R 4.5 if stored files are read; `notes.md`, `pr-draft.md` (title on line 1, opal's template, NEWS entry, a line "what could go wrong"). Then a report to me of at most 15 lines: head, numbers, what differs from this brief, questions that need a ruling. Reviews follow; keep the session.
No model names in files or commits, apart from the attribution lines that your own instructions give. No personal data of the user to any outside service.
