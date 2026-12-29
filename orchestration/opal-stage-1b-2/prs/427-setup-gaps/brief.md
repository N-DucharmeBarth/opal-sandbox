# #427: gaps in the checks of `opal_setup()`, brief for the worker

Orchestrator: opal stage 1b (session_01DnfY2KUwgJr7JGMH87kaQa). You work in a session and on a machine of your own. The project lead said to start this on 2026-12-29.

**Goal.** Close the six points of issue 427 (text: `../../issue-draft-03-setup-gaps.md`) and extend the fuzz test as it says. No result of a sound configuration changes, on either engine and with either preset.

**Read.** `CLAUDE.md`; `opal-patches/ORCHESTRATION.md` (messages, principles); `../316-setup-hardening/` (brief, notes, review, `gemini-review.md`, `gemini-triage.md`: how the checks are built and what went wrong before). In opal: `R/opal-setup*.R`, `R/config-*.R`, `dev/CONFIG-SPEC.md` (phases, table of messages), `dev/DESIGN.md` sections 5 to 7, `.github/CONTRIBUTING.md`.

**Points to watch**
* First reproduce each of the six on `dev`, on a bundled model, and note what happens today.
* **Point 1** (missing or NA theta row, now theta = 1 without a message): the error names the fleet and the command that repairs it (`parameter_values(..., estimate = TRUE)`, or `weights(distribution = "multinomial")`); run that command in a test. It must refuse nothing that opal's own functions make: the verbs, `opal_from_legacy()`, `init_from()`, `opal_update()`, the bundled configurations, and the SS3 converter in this sandbox (read its code; `case-studies/` configurations). If one of them leaves such a row out, tell me before you choose.
  Dropped rows of `initial_f`, `index_creep` and `initial_deviation` mean what a user expects (unfished, no creep, none): leave them.
* One mistake gives one problem, in the phase that checks rows of that kind, and does not hide the others. All problems are still reported at once.
* Every new error has a class and a row in CONFIG-SPEC. Advice in a message can be copied and works.
* Names (point 5): the check of partition names from #316, used for every name that the engine sorts. Test in a session with the "C" locale and with a Windows-1252 string.
* Point 6: one message with an id, from `opal_setup()`, the same on both engines, naming the fleets; not also 0.2.0's own warning for the same thing. Bundled `io_yft` has such bins, so look at which tests, articles and examples then speak, and keep their output sensible.
* Compare accepted configurations before and after: the data and inputs of `opal_setup()` identical for all bundled models and for several thousand random sound edits.
* At least 12 mistakes on purpose in your code, each noticed by a test. No test skipped or loosened; new test files under 60 s.
* Readable code: short functions, plain names and comments. No new exported function.

**Where.** opal: base `upstream/dev` (2085bf64), branch `427-setup-gaps`, pushed to the fork `N-DucharmeBarth/opal` only, as `tmp-427-setup-gaps`. Attach the fork with `add_repo` (access push). **Nothing is ever written to `N-DucharmeBarth-NOAA/opal`**; open no pull request; never push to the fork's `dev` or `main` or to branches of others. Pull request 431 (`301-curves-by-partition`) is open and changes `R/engine-*.R`, `R/opal-setup.R` and `R/opal-setup-stage.R`: keep your changes in those small, and merge `upstream/dev` in once it is merged. Fits (`tmp-301-fits`) change the lifecycle files: stay out of those.
Sandbox: your own branch `claude/opal-427-setup-gaps`, files only in this folder. Commit and push often: the machine can go away.

**At the end:** whole suite with `NOT_CRAN=true` (one process per file, side by side, at most 3 at once), extended tests of the files you touch, `R CMD check`; `notes.md` (what each point did before and does now) and `pr-draft.md` (title on line 1, opal's template, NEWS entry, "What could go wrong"). Then a report to me of at most 15 lines: head, numbers, what differs from this brief, questions. An Opus review follows; keep the session.
New decisions get *(proposed)* and are listed for the project lead. No model names in files or commits, apart from the attribution lines of your own instructions. No personal data of the user to any outside service.
