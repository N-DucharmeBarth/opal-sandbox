# #301: readable and internal names of parameters, brief for the worker

Orchestrator: opal stage 1b (session_01DnfY2KUwgJr7JGMH87kaQa). You work in a session and on a machine of your own. The project lead decided this on 2026-12-31 and asked for it as soon as possible: `decisions.md` in this folder is the task.

**Goal.** On the new engine, `opal_profile()`, `opal_phases()` and `opal_jitter()` take and show readable names by default (`"B0"`, `"recruitment_deviation[2003]"`, `"a:l50"`), and internal names (`"log_B0"`, `"rdev_est"`) as an option; and documentation, with a table, that maps one to the other. One small pull request.

**Read.** `CLAUDE.md`; `opal-patches/ORCHESTRATION.md`; `decisions.md` here; `../301-starts-profile/` (`triage.md` with the first decision, `notes.md` with the table of what the other functions need, `gemini-review.md` S2 and N3); `../301-names/notes.md` (how names are made). In opal: `R/opal-names-v7.R`, `R/opal-estimates.R`, `R/opal-sensitivity.R`, `R/opal-multistart.R`, `R/opal-phases.R`, `R/config-parameters.R` (`.opal_parameter_spec`), `opal_par_index()`; `dev/CONFIG-SPEC.md` 5.12, `dev/ENGINE-SPEC.md` R33, R48, `dev/DESIGN.md` 2; `.github/CONTRIBUTING.md`.

## Points to watch

* One argument with the same name and meaning in all three functions. It holds for what is given and what is shown (tables, print, plot, messages), and for the scale of the values: a name and its number always belong together. `scale` of `opal_jitter()` is internal in both cases, and the help says so.
* The present behaviour of `opal_profile()` is the default and stays; a stored profile is shown either way without a new one: `plot_opal_profile()` and the table of `opal_derived()` or a small argument there. Say what you chose.
* `opal_phases()`: `recruitment_deviation = 2` for all of a parameter; a vector by element as today; two quantities in one internal vector (`par_sel` has length and age). What is stored stays in internal names. The phases of a configuration (`parameter_values(phase = )`) have readable names already: the same words in both.
* `opal_jitter(parameters = )`: a parameter for all its estimates, or one label.
* **The table.** A help page made from `.opal_parameter_spec`, so that it cannot go out of date (a test compares them): readable name, meaning in a few plain words, internal name on each engine (`rdev_y`, `rdev_est`), scale (log, logit, none), unit. And `opal_parameter_names()` *(working name; a new exported function, agreed)*: without an argument that table; with a configuration, an object or a fit every element of that model, with its label, year or age, estimated or fixed, shared with what, internal name and place. Look first whether `opal_par_index()` and `opal_estimates()$engine_name` can share its code, and whether it can be the base of #398's complete parameter table: no second way to the same thing.
* A wrong name gives the nearest right one, in the form that was asked for, and how to ask for the other.
* Today's engine keeps its names in the three functions; `opal_parameter_names()` works for its objects too when that is cheap.
* Examples in the help are minimal and run. The page is linked from the three functions, `opal_estimates()` and `parameter_values()`, and stands in `_pkgdown.yml`.
* No result changes.

**How.** At least 12 mistakes on purpose, each noticed by a test. No test skipped or loosened; new test files under 60 s. Readable code, short functions. Every message has an id, a row in CONFIG-SPEC and advice that works when copied. New decisions get *(proposed)*.

**Where.** opal: base `tmp-301-mcmc` of the fork at 8f3582cd (profiles, grid, MCMC, rename, #303); branch `301-parameter-names`, pushed to the fork `N-DucharmeBarth/opal` only, as `tmp-301-parameter-names`. Attach the fork with `add_repo` (access push). **Nothing is ever written to `N-DucharmeBarth-NOAA/opal`**; open no pull request; never push to the fork's `dev` or `main` or to branches of others. Beside you: `tmp-361-deviation-map` (labels of a year, `also`), `tmp-301-import`.
Sandbox: your own branch `claude/opal-301-parameter-names`, files only in this folder. Commit and push often: the machine can go away. No model names in files or commits, apart from the attribution lines of your own instructions. No personal data of the user to any outside service.

**Send me first** at most 15 lines: name and values of the argument, the columns of the table, what a user types and sees in the three functions, then go on without waiting unless I object.
**At the end:** whole suite with `NOT_CRAN=true` (one process per file, side by side, at most 3 at once), extended tests concerned, `R CMD check`; `notes.md`, `pr-draft.md` (title on line 1, opal's template, NEWS entry, "What could go wrong", vignettes, the two closing lines); a report of at most 12 lines. A review and Gemini follow; keep the session.
