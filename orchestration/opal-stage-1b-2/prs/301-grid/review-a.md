# #301 C2: review A, right and complete

Head 077c860d against `dev` 925b6f48, without the rename. R 4.6.2, report only. All findings were found by running; the snippets use the helpers of `tests/testthat/`.

**Result: no blocking finding, 2 should fix, 7 nits.** Every scenario's fit is that of its configuration alone, and I found no way in ordinary use to get a result that belongs to something else.

## Should fix

**A1. A `directory` that cannot be written is noticed only after each fit, and the fits are lost.**
`R/opal-sensitivity.R`, `opal_grid()`: `dir.create(..., showWarnings = FALSE)` hides the failure. With `directory` a path that is a file, every scenario is fitted, then `saveRDS()` stops, and the row is `NA` with "cannot open the connection"; `models` is empty. For a grid of large models that is hours. 0.2.0's grid does the same, so the fault is older than this change.
Fix: check before the first scenario that the directory exists and takes a file. A checkpoint that cannot be written later should be a warning, with the fit kept.

**A2. Configurations given to a grid of 0.2.0's engine: an error of 4,231 characters in each row.**
That is the form that the help and NEWS now show, and 0.2.0's engine is still the default, so forgetting `engine = "event_walk"` leads here. `opal_grid(o, list(a = cfg))` with `o` of 0.2.0's engine passes the tables of the configuration to `opal_update()`: "unused arguments (calendar = list(1:5, 2001:2005, ...". No error, only a row.
Fix: the check of the scenarios in the other direction, before the first fit, with a sentence that names `opal_setup(cfg, engine = "event_walk")`.

## Nits

* **N1.** A damaged checkpoint never gives a result, but the text does not help: "error reading from connection", "$ operator is invalid for atomic vectors" or "Invalid grid checkpoint.", without the file and without the way out. The row fails at every further run. Name the file and say to delete it or to use `resume = FALSE`, which writes it again (tried).
* **N2.** A checkpoint is not compared with the scenario itself, only its key and its checksum. A file whose model was replaced and whose `key` and `payload_id` were renewed by hand is taken: scenario `a` then has the fit of `low`. That needs intent. `identical(saved$model$identity$target, candidate$identity$target)` would close it.
* **N3.** A reused model keeps the metadata and the `origin` of the run that made it: after `opal_update(x, metadata = list(label = "new"))` the models have the old label. The help says that the metadata of `x` are used.
* **N4.** `fit_args` with an unknown name is an error for a fitted scenario and ignored for one with nothing to estimate.
* **N5.** `opal_compare(grid$models)`, the next step of a user, stops when one scenario failed: "`b1` is NULL (a failed opal_multistart() start?)". It should name the grid too.
* **N6.** `opal_compare(parameters = TRUE)` with a scenario in which nothing is estimated stops with "non-character argument". Fixed in C1; to check after the merge.
* **N7.** `print()` of a grid prints whole lists (68 lines for three small scenarios). Not new.

## 1. Each scenario against the same configuration alone

Twelve scenarios in one grid, with `control` and `n_passes = 3`: base, steepness 0.7, M 0.25, recruitment deviations in phase 2, an upper bound on B0, a deviation fixed, random deviations, a length composition weight of 0.3, a double normal, half the catch, the default preset, a model at age.
For all twelve `identical()` is TRUE for the estimates and objective, the identity, the configuration, phases, bounds, random set, the result of the check and the record of the setup (with the id of the outputs). A second run in another order takes all twelve from the checkpoints, each with its own fit.

## 2. Against 0.2.0's engine, legacy preset

Opakapaka from `opal_from_legacy()`, `newton_steps = 5`: base, steepness 0.6, 80% of the catch, a composition weight of 0.5, M times 1.1. The objectives differ by at most 3e-12, and all pass on both engines.
The estimates of the base agree to 1e-15; for the others I compared only the objectives.

**A grid of 0.2.0's engine is unchanged:** the same script on ec643924 and here (a plain, a changed, an invalid scenario and one with wrong phases, and a resume) gives `identical()` summaries, file names, estimates and check results.

## 3. Checkpoints

| Tried | What happens |
|---|---|
| another scenario, control, `fit_args`, start, engine signature, version of the checks | fitted again |
| phases, outputs | fitted again (the test file's cases; I ran the mistakes against them) |
| metadata, `origin` | reused (N3) |
| rows of `parameters` in another order | fitted again, same objective |
| the file of one scenario copied over that of another | error in the row |
| truncated, empty, another R object | error in the row (N1) |
| interrupted during the second scenario | the first is reused, no file is left over |
| `resume = FALSE` over a damaged file | written again, reused afterwards |

## 4. Failures, models without estimates, texts

* A scenario that cannot be set up is a row with its error, and the others go on, also when two fail with the same text.
* Refused before the first fit, with the names: a plain list, NULL, a function, a table, a setup, an object, and a configuration given in place of the list. The example in the message runs when copied.
* `opal_check()` of a model without estimates passes on the new engine, also after saving and reading. 0.2.0's engine is as before: such a scenario is a row with "'d' must be a nonempty numeric (double) vector".
* The help, the draft and NEWS say what the code does, except N3. The help has no example; the one in the error text would do.
* `opal_grid_mcmc()` and `opal_grid_draws()` stop with the usual text.

## 5. Tests: 20 mistakes made on purpose

17 are noticed, two of them by other files: `length_grid_tails` in `opal_compare()` by `test-compare-v7.R`, and the version of the checks missing in the key by `test-random-effect-validation.R` (on 0.2.0's engine). Three are not:

| Mistake | |
|---|---|
| the key in the file is not compared with the scenario's | a copied file would give another scenario's fit |
| the model that was read is not validated | the checksum catches the usual damage |
| with `options(warn = 2)` a repeated warning of the setup is held back | the later scenarios would pass where the first fails |

The three were put into one copy, with the missing version, and run against the older test files that call `opal_grid()` (assessment-tools, converged-at-bounds, fit-start-warnings, random-effect-validation): only the missing version is noticed.
Suggested: copy one checkpoint over another and expect the error; it takes seconds.

Noticed: outputs, phases, identity and `fit_args` in the key; control, `makeadfun_args`, metadata; arguments of the check; checksum; every message held back; no check of the scenarios; `reused`; status without a Hessian; `opal_attach_fit()` of a model without estimates; `passes`.

Without a mistake all pass: `test-grid-v7.R` 66, `test-spec-301-grid.R` 19, and six touched or related files (gate, compare, object, assessment-tools, opal-object, converged-at-bounds) with 1,825 expectations and one skip.

## Not checked

The large bundled models, memory and disk (reviewer B), partitions and several versions (setup refuses them at this stage), tables of outputs (#303), a hard kill of R while a file is written, the whole suite and `R CMD check`.

---

# Check of the fixes: e74f125d against 077c860d

**Result: A1, A2 and the nits are fixed, the new key is right, old checkpoints are found on both engines. No blocking and no should fix; 2 nits.**

## Nits

* **G1** (read in the code, not run). `.opal_grid_read()` turns every error into "Invalid grid checkpoint ... Delete the file". A good file that cannot be read at that moment, for lack of memory or of permission, gets the same advice, and the cause is lost. Add the message of the error to the text.
* **G2.** `directory = NA`, `""`, a number or two paths stop with R's "invalid 'path' argument". As before; no fit is lost.

## The findings

| Finding | Checked |
|---|---|
| A1 | a file as `directory`, a path below a file and one below `/proc` are refused before the first fit; the file is refused for 0.2.0's engine too. A checkpoint lost later: a warning, and the fit is kept (test file, both engines) |
| A2, S2b | configurations for 0.2.0's engine, also mixed with other scenarios: one sentence that names `engine = "event_walk"` |
| S2a | one configuration in place of the list, on both engines: "is one configuration. Give a named list" |
| S1 | "opal_grid(): scenario 'low' (2 of 3)" comes before what the scenario says, also when it is reused |
| N1 | the file and both ways out are named; `resume = FALSE` writes it again |
| N2, N3 | the target is compared; a reused model has the metadata and `origin` of this run and is still valid when saved and read |
| N4, N5, N7 | an unknown name in `fit_args` stops at once; `opal_compare()` names `opal_grid()`; print is a short table |
| N6 | fixed in C1, not in this branch |

The example in the help runs, with its loop and `do.call(opal_compare, grid$models)`.

## The key without building

* **The identity is the same before and after `opal_build()`,** and so are phases and bounds, for twelve different scenarios: a phase, bounds, a fixed, a shared and random deviations, weights, a double normal, the default preset, a model at age, one without estimates; with `makeadfun_args`.
* **Two scenarios that differ get two keys.** I changed one value at a time in every column of every table of a configuration (up to three rows each): 234 changes, of which setup refused 167. Of the other 67 none had the key of the base while anything that the fit reads was another (inputs, start, map, random set, bounds, phases, outputs, control). The same key came only with the same inputs: `origin`, and bounds or a phase of a row that is not estimated.
* **The same scenario under other settings:** another control, `makeadfun_args`, `fit_args`, arguments of the check, engine signature or version of the checks gives another key. Another id of the outputs does too (test file). Metadata, and phases given to `x`, do not, and should not.
* **0.2.0's engine** still builds before the key, and the key is the same.

**Old checkpoints:** those of a grid of 0.2.0's engine made at ec643924 are all reused, with the same objectives. So are the twelve of the new engine made at 077c860d.

## Tests

13 mistakes made on purpose, among them the three that were not noticed: all noticed, 12 by `test-grid-v7.R`, one (0.2.0's engine without the build before the key) by `test-assessment-tools.R`.
Without a mistake all pass: `test-grid-v7.R` 109, `test-spec-301-grid.R` 19, and seven related files with 958 expectations.

## Not checked

The large bundled models and the time saved there, a full disk, a directory without write permission (the session runs as root), the whole suite, `R CMD check`.
