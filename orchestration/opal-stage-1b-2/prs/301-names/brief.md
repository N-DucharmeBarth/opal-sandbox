# #301 part B3, `301-names`: worker's brief

Orchestrator: opal stage 1b (session_01DnfY2KUwgJr7JGMH87kaQa). You work in a session and on a machine of your own. The project lead merged part B2 (432) on 2026-12-30 and part B3 follows.

**Goal.** Row B3 of section 8 in `../301-object-workflow/design.md`: a fit of the new engine has its estimates by name, its data weights, can be compared with other fits, and start values can be taken from it. Functions to move in the gate (`R/opal-gate.R`): `opal_estimates`, `opal_data_weights`, `opal_compare`, `init_from`. Nothing of C (profiles, jitter, multistart, grids, MCMC) or D (messages, import).

**Read.** `CLAUDE.md`; `opal-patches/ORCHESTRATION.md`; the design note (sections 2 to 7, 11) and its review; `../301-object-workflow/spec-tests/README.md`; `../301-object/notes.md` and `../301-fits/notes.md` (what is said about B3), `../301-fits/review-design-and-break.md`; the B3 points of `../../OPEN-ITEMS.md`. In opal's `dev`: `dev/ENGINE-SPEC.md` (R5, R33, R49, R51, R59 to R61, section 12), `dev/CONFIG-SPEC.md` 5.12a and 9, `dev/DESIGN.md` 5 to 7, `.github/CONTRIBUTING.md`; `R/opal-names.R`, `R/opal-data-weights.R`, `R/opal-compare.R`, `init_from()` in `R/opal-legacy.R`, `R/opal-values-v7.R`.

**Fixed.**
* The default stays `engine = "0.2.0"`, and with it everything is as today to the last bit. When that changes is the project lead's decision: do not decide or ask.
* Estimates are named from the keys of the configuration's `parameters` table (quantity, parameter, version, target, index, partition or group where there is one). The engine's own names stay in one place. #361 renames `rdev_y` to `rdev_est` and lets deviations be shared or fixed: that must then be a change in that one place, and neither a stored fit nor a user's script may need the engine's name.
* One list of quantities for estimates and comparisons on both engines, as the checks have one: no second set of readers beside it, and no new branch on the engine where a table can do it (`R/opal-object.R` already has many).
* `opal_estimates(fit)` and `opal_data_weights(fit)` work without `cfg` (R5). On the new engine a `cfg` that is given and is not the fit's is the error `opal_config_mismatch`.
* Same label, value on the table's scale, standard error, bounds and flags on both engines for the same model under the legacy preset. Shared parameters: one estimate, all its rows named. A model with partitions and with several versions of a curve: every row has a name of its own.
* `opal_compare()` compares fits of both engines with each other and names the engine and the forms used when they differ. Quantities that one engine does not have are shown as missing, never as 0.
* `init_from()`: values from a fit of either engine into a configuration for either; what cannot be carried over is said. The bias adjustment is #373, not here.
* Statistical correctness before speed. Readability is a goal of its own (R51): short functions, one place per fact, plain comments. No new exported function without asking me.

**To settle with a short proposal in `notes.md`, numbers beside it (I rule; go on with your proposal).**
1. What `opal_compare()` does with fits whose data or default rules differ (default against legacy preset): which rows of the objective may be compared.
2. Which names of `opal_report()` the comparison relies on, since #303 and #311 can still change them.
3. An estimate at a bound: `get_bounds()`, `opal_check()` and `opal_estimates()` should give one name; today the fixed effects at bounds carry the engine's names on the new engine.

**Tests.** `../301-object-workflow/spec-tests/test-spec-301-estimates.R` and, from `test-spec-301-order.R` there, the original of "two indices have each their own q and bounds", with `opal_estimates()`: written from the specification by someone who did not know the code. Never change an expected value to make one pass; if you think one is wrong, leave it failing and say why. Whole fits on Opakapaka, `io_yft`, `opal_baseline`, `wcpo_bet` on both engines; one with random effects; one with two or more partitions; one with late versions of selectivity and catchability. A second calculation of your own for names and standard errors on the table's scale. At least 30 mistakes on purpose, each noticed. No test skipped or loosened; new test files under 60 s, longer ones behind `OPAL_EXTENDED_TESTS`.
`tests/testthat/_test-times.csv`: take in the rows listed under `_test-times.csv` in `../../OPEN-ITEMS.md`, with their run. Two tests of `test-object-v7.R` take 70 of its 90 s (rounding of Dirichlet-multinomial samples; samples without catch): shorten them if a smaller model shows the same, with every expectation kept and the deliberate mistakes noticed before and after.

**Where.** opal: base `upstream/dev` c8b95748, branch `301-names`, pushed to the fork `N-DucharmeBarth/opal` only, as `tmp-301-names`. Attach the fork with `add_repo` (access push). **Nothing is ever written to `N-DucharmeBarth-NOAA/opal`**; open no pull request; never push to the fork's `dev` or `main` or to branches of others.
At work beside you: #377 (`tmp-377-tune-sigma-r`: `R/tune-sigma-r.R`, `R/bias-adjustment.R`), #427 (`tmp-427-setup-gaps`: `R/opal-setup.R`, `R/opal-structure.R`), #304 (`tmp-304-length-grid-tails`: `R/engine-curves.R`, one line of `R/opal-names.R`). Each adds or changes lines of the gate, the names or the specifications: keep yours small there. I tell you when one is merged.
Sandbox: your own branch `claude/opal-301-names`, files only in this folder. Commit and push often: the machine can go away.

**At the end:** whole suite with `NOT_CRAN=true` (one process per file, at most 3 at once), extended tests of the files you touch, `R CMD check`; `notes.md` and `pr-draft.md` (title on line 1, opal's template, NEWS entry, "What could go wrong", vignettes that change). Report of at most 20 lines: head, numbers, failing specification tests with the reason, proposals that need a ruling, questions. Two reviews follow on the frozen head; keep the session. If the design does not work somewhere, stop at that point and say so.
New decisions get *(proposed)*. No model names in files or commits, apart from the attribution lines of your own instructions. No personal data of the user to any outside service.
