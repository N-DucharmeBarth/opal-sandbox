# #302, `catchability_unit`: notes of the worker

Base: `upstream/dev` 925b6f48 with `301-rdev-est` 4baf5353 of the fork. Branch `302-catchability-unit`, pushed to the
fork as `tmp-302-catchability-unit`, head b5ec33b9 (`dev` 23ffc0f1 merged). The prior: `study/README.md`.

## How it is built

`R/config-catchability.R` has the unit, the start, the conversion, the messages and the migration.
* One calculation of the centre, `.opal_catchability_centres()`, from the engine's own prediction of the index, for the
  start, the conversion, `opal_catchability()` and `init_from()`.
* The unfished stock is the walk itself without catch, initial fishing and deviations: no second set of rules.
* The engine reads `options$catchability_unit`, as before; a missing or unknown one stops.

## *(proposed)*, for the project lead

1. **A configuration of format 2 always becomes `"centred"`**, with a message, also under the default preset and after the
   change of default. The issue and R41 would have converted those of the default preset at their starting values, and so
   moved their results through the prior.
2. The default start is a number in the table, over the unfished stock. Not NA and calculated at setup, as the default
   fecundity of #435: the bounds and the prior go with the start, so a refit after `init_from()` would be another model.
3. Upper bound of a default row 1000 times the start (10 for the centred unit).
4. `setting()`: a default start becomes that of the other unit; any other value is converted at the starting
   values; a fixed one is refused; a shared one is converted at the mean over its rows, with a message; it stops where
   the catches leave less than 1% of the stock.
5. `setup_catchability_start` at more than 10 times beyond the level, or bounds that leave it out.
6. `init_from()` converts at the estimates of the fit, also a shared q, at the mean (the design said an error: it is only a
   start); a bare list is refused under `"uncentred"`.
7. The default preset gets `"uncentred"` with the new engine as the default (`.opal_preset_catchability_unit`).

Decided by the project lead on 2026-12-31, after the study: SD 5 for the default prior is final.

## Points of the brief

* A default configuration changed to `"uncentred"` does not have the same objective at the start: its q is a new start. A value
  that a user or a fit gave does, to 1e-12.
* The 0.2.0 engine refuses `"uncentred"` through `setup_new_engine_only`, as `length_grid_tails`.
* Time of `setting()`: 1.5 to 4 s on `io_yft`, 7 s on `opal_baseline` (one setup and two passes of the model). `opal_setup()` does the two passes under
  `"uncentred"` only.
* A model that is not complete: `setting()` stops with the reason; `form()`, and `opal_config()` after the change of default, go on
  with q = 1 and a message.
* `.opal_engine_options()` had a local function `setting`, the name of a verb. The signature of the engine follows names, so
  it took in all of `opal_setup()` once the verb called it. It is `set_to` now; `tmp-360-min-age` changes a line beside it.
* After the change of default, `vary()` by season copies the start of q; `form()` again gives each season its own.
* Not done: the change of default itself, vignettes, MCMC with the prior.

* Stock Synthesis has a power form too (option 3, `SS_expval.tpl` of nmfs-ost/ss3-source-code, read by the orchestrator):
  `pow(vbio, 1.0 + Q_parm)`, without a reference, then times q. So its q is per V^(1 + p); the converter has to know that.

## Verified

All on ddce3b13; what came after is in the last section:
* Whole suite, `NOT_CRAN=true`, one process per file: 205 files, 54,281 checks, 0 failures, 43 skipped.
  `test-catchability-unit.R`: 283 checks, about 36 s here.
* Extended tests of the 12 files concerned: 5,412 checks, 0 failures, 9 skipped (they need opal 0.2.1's own library, not installed here).
* `R CMD check` without tests, vignettes and manual: 2 notes, neither from this change (`.git` and `.renvignore` of the
  worktree; `head`/`tail`). `quarto` is not installed here, so with `_R_CHECK_FORCE_SUGGESTS_=false`.
* `"centred"`: Opakapaka, `io_yft`, `wcpo_bet` and `opal_baseline`, on both engines under both presets, are identical to the base
  4baf5353 to the last bit: objective and gradient at two points, report, inputs, parameters, bounds, parameter table and messages.
* 55 mistakes on purpose in 12 files, each noticed by `test-catchability-unit.R`. Four were not at first; the test was extended.
  One more pointed to a condition that was not needed; it is gone. Most were tried before the upper bound changed.
* Tests of others that changed: `test-opal-structure.R` expects format 3, not 2; the lists of messages and of functions; the reference
  of 1 in those of #300.
* The first push was followed by a commit of the fork's `document.yaml` (help of `opal_catchability()`, not yet made then).

## Review of 2e08abaf (2026-12-31), as ruled

* S1 default prior and bounds become those of the new unit also when `init` has moved: known by the lower bound, 0.001 times the
  start they were written around. S3 a tied version without observations takes the shift of its label. S4 the message gives
  `parameter_values()` calls, which keep a label, a user's prior and fitting bounds. S5, S6 draft and study corrected. D2 an error
  (`setup_catchability_mixed`). The two missing tests, the nits and the three cuts: there and back is now right to rounding, not to
  the last digit, and the tests of that say 1e-14.
* 18 more mistakes on purpose, all noticed.
* S2, D1: decided on 2026-12-31, relative to the unfished stock, if the estimated results do not change. Built:
  `.opal_vulnerable_unfished()` in the walk, one number for each index, and `(1 - omega) log(V0)` in the prediction, exactly 0 at
  omega 1. The condition: `study/05-condition.R`, `condition-*.csv`, and two tests. 8 more mistakes on purpose, all noticed.
  * Two real models have several optima when omega is estimated, and the search from the model's start ends at another one in
    another unit; at the same estimates the objectives are the same number.
  * The tests of #300 that give the engine a vulnerable stock by hand now give it a reference of 1, which leaves their numbers as they
    were.
  * `init_from()` does not carry over the q of a 0.2.0 fit with omega other than 1 to `"uncentred"`.

## Check of ddce3b13 (2026-12-31)

F1 a default prior is also known by its centre, and the message names a prior that keeps its SD. F2 the advice for an index in weight and
one in numbers says which rows to write, and gives the call back to `"centred"`, which now works from there. F3 the calls of
`setup_catchability_start` take in every row of a label, and one version of two indices gets one call. A 0.2.0 fit with an
exponent: the message gives the reason and the exact way. Not found: a default prior whose value was converted (not a default start), then given
another lower bound and another `init`; the message names it.
7 mistakes on purpose, all noticed (88 in all). The 25 test files concerned pass: 7,482 checks, 4 skipped; `test-catchability-unit.R` has 308.
The whole suite, extended tests, `R CMD check` and the comparison to the last bit were not run again. Head 9c4168d6 is frozen for Gemini.

## Gemini's review of 9c4168d6 (2027-01-01), as ruled

* 1, 4 to 17 done as ruled, with the refactoring of 16 (`.opal_catchability_value()`, `.opal_version_centres()`). 2: `init_from()` places the
  other values first and converts the centred q in `cfg`; no advice is needed. 3: help, ENGINE-SPEC R41, draft and NEWS; numbers in the study.
  Question 1 (a message, or q integrated with the random effects) is decided (2026-12-31): integrated by default, with a setting, in an issue of its own after #302.
* One thing that changes beyond `"uncentred"`: `form()` starts the q of a block or season from its own years in the centred unit too.
* 16 more mistakes on purpose, all noticed (104 in all).
* All checks on the head b5ec33b9: whole suite 205 files, 54,343 checks, 0 failures, 43 skipped (`test-catchability-unit.R`: 345);
  extended tests of 12 files, 5,412 checks, 0 failures, 9 skipped; `R CMD check` as before, the same 2 notes; `"centred"` on the four
  bundled models, both engines and presets, identical to 4baf5353 to the last bit.

## Last check of b5ec33b9 (2027-01-01)

* L1: `form()` after `vary()` changes starts, and through the default prior fits, in both units and on both engines. Named in the draft (top, "Other functions", "Numerical impact"), a NEWS line of its own, and the help of `form()`. The "now" numbers of the table run again on both engines: the same.
* The line that compared the rows of one label in `.opal_setup_message_catchability_start()` is gone.
* `0d78cec3` (#441) merged in: head 1c0b6fcf. But for the three files of these corrections the tree is that of the merge in #444 (98fd6590).
* On 1c0b6fcf: whole suite 216 files, 55,511 checks, 0 failures, 44 skipped. From source `test-mcmc-processes-v7.R` has one error, because it needs the loaded version installed; with it installed 48 checks pass, and the count has those. Extended 5,402 checks, 0 failures, 9 skipped. `R CMD check` without tests, vignettes and manual: 2 NOTEs that are not of this branch. The four bundled models identical to 4baf5353 to the last bit.
