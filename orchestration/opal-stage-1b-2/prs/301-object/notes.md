# Notes of part B1 of #301 (`301-object`)

Worktree `/home/user/opal-301b`, base `upstream/dev` 7e3bd0b7, pushed to the fork as `tmp-301-object`.

## What is there

| File | What |
|---|---|
| `R/opal-gate.R` (new) | names of the engines and contract, `.opal_is_v7()`, `.opal_engine_of()`, `.opal_data_of()`, the table `.opal_engine_functions`, `.opal_gate(fn, objects)` (objects as one list), the mark on a runtime (in its `env`, so that copies keep it) |
| `R/opal-object-v7.R` (new) | object from a setup, optimiser's bounds, identity, signature, tape, refusals of `opal_update()` |
| `R/opal-setup.R` | `engine =`; the handlers that hold messages back moved, unchanged, to `.opal_engine_inputs_beside()`, used with `"0.2.0"` only |
| `R/opal-object.R` | branches for v7; `.opal_obj_new()`, `.opal_obj_validate_growth()`, `.opal_b0_start()` and `.opal_build_finish()` cut out so that both engines share them |
| `R/opal-io.R`, `R/opal-lifecycle.R`, `R/opal-fit.R`, `R/plot-meta.R` | save, read, update, metadata, calendar |
| 24 other files of `R/` | a gate line in each refused export, reads of `$data` through `.opal_data_of()` |
| `R/engine-inputs.R`, `R/engine-walk.R` | comments only |
| `R/engine-records.R` | the message on rounded Dirichlet-multinomial samples (after the reviews) |

`rebuild_opal_object()` got the gate line only.

## Choices inside the design

* **Bounds.** `x$bounds` holds the optimiser's bounds from construction on (first element of each map level, in the
  order of the tape), not the table of the engine. With the table, `opal_build()` would change the identity.
  `opal_build()` still compares names and length with the tape.
* **Hash.** Stored as a hash of parts: `config` and `engine_inputs` go in as their own hashes. These are kept for the
  session (last four values, compared with `identical()`).
  `identical()` calls some values equal that serialise differently (row names 1, 2, ... in two forms; latin1 and
  UTF-8 text), so a kept hash could have differed from the one of a new session. `.opal_one_form()` brings both to
  one form first; there is a test.
* **Signature.** Functions are found from the code by name (codetools is only suggested, a test compares with it:
  same set). The functions of the forms and the densities in `.opal_composition_likelihoods` are added, because the
  engine takes them from a table and does not name them. R 4.6.2 and 4.5.3 give the same signature and identity. A
  future table with functions needs a line there; the codetools test fails until it is known.
* **An import with a pointer.** `cfg$legacy` of `opal_baseline` and `wcpo_bet` holds readr's external pointer
  (attribute `problems`), and an object with one cannot be saved. `.opal_drop_nonportable()` takes it out of `legacy`,
  which the engine does not read. 0.2.0's `opal_obj()` already drops it from its data.
* **`opal_inner_failed`.** The start check of a runtime with random effects had an error without a class. It now has
  this class when the inner optimisation is the cause, for v7 only; on 0.2.0 it stays a plain error with the same text.
  `opal_read(rebuild = TRUE)` turns it into `opal_read_inner_failed`.
* **R9.** The tape uses the constants of the object as stored, whatever the map of the tape.

## Changes for `engine = "0.2.0"`

Setup, object, built object, objective, gradient and report of Opakapaka and `io_yft`, and a whole Opakapaka fit, are
`identical()` to 7e3bd0b7 but for `provenance$updated_at`. What a user can see:

* `print()` of an object's summary has a line "Engine: 0.2.0 (opal_model_contract_v6)", and `summary()` an element `engine`.
* The message, the error and the line in `print()` for a model that 0.2.0 cannot run now name `engine = "event_walk"`,
  as the design says. **Three expectations in `test-engine-inputs.R` hold these texts word for word and were
  changed to the new ones**; the test now also builds that model on the new engine.

Compared with 7e3bd0b7 at 2a8dac7d as well: the 57 gated exports called without an argument, with `1`, with `NULL` and
with a list; `opal_compare()` with eight pairs of odd labels (`f`, `fn`, `status`, `x`, empty, equal, ...); a start that is not finite and a
failed inner optimisation: class, text, call, warnings and messages are the same (238 of 240 comparisons; the other two are the
`print()` and `summary()` above).

## Hash and size (design 4)

One R process; machine shared with another suite. "Kept" is the identity when the two hashes are kept.

| Model | Identity, first | kept | 0.2.0 | Build new | Build 0.2.0 | `config` | `engine_inputs` | v6 `data` |
|---|---|---|---|---|---|---|---|---|
| Opakapaka | 0.007 s | 0.0005 | 0.002 | 0.34 s | 0.42 s | 0.5 MB | 0.1 | 0.1 |
| `io_yft` | 0.032 | 0.0006 | 0.010 | 2.4 | 18.2 | 4.9 | 1.1 | 1.7 |
| `opal_baseline` | 0.15 | 0.0006 | 0.059 | 4.6 | 19.7 | 29.4 | 4.4 | 11.1 |
| `wcpo_bet` | 0.018 | 0.0005 | 0.005 | 1.3 | 21.2 | 2.5 | 0.6 | 0.9 |

A whole fit makes 17 identities (counted on a 0.2.0 fit of Opakapaka and `io_yft`; the new engine cannot fit yet, so this
is to be checked in B2). Without keeping, that is about 2.5 s for `opal_baseline`, above the design's 1 s, so the hashes
are kept.

The objective at the start equals 0.2.0's in all four models to 13 digits or more.

## Readers of `$data`

All read through `.opal_data_of()`, which stops on v7. "Reached from" are the exported functions that call it, at any
depth, by name in the code: some paths cannot happen. On v7: every export in the last column but those of B1
(`opal_build`, `opal_rtmb`, `opal_update`, `opal_save`, `opal_read`, `validate_opal_obj`, `opal_obj`, `opal_setup`) stops at the
gate first. The readers that B1's functions do reach have a branch for v7 before the read: `.opal_build`,
`.opal_make_tape`, `.opal_obj_identity`, `.opal_obj_make_runtime`, `.opal_start_report`, `validate_opal_obj`,
`opal_read`, `.opal_plot_meta`. `.opal_from_fit` is not called for v7. The `.opal_bias_*` functions are called by
`opal_setup()` with 0.2.0's inputs or its own list, not with an object.

| Function | File | Elements read directly (empty: passes the list on) | Reached from |
|---|---|---|---|
| `.opal_bias_below_one` | bias-adjustment.R | by name | opal_fit, opal_mcmc, opal_multistart |
| `.opal_bias_has_prior` | bias-adjustment.R | priors | opal_bias_adjust, opal_setup |
| `.opal_bias_refusals` | bias-adjustment.R |  | opal_bias_adjust, opal_setup |
| `.opal_bias_values` | bias-adjustment.R | by name | methot_taylor_ramp, opal_bias_adjust, opal_fit, opal_mcmc, opal_multistart, opal_setup |
| `.opal_bias_vectors` | bias-adjustment.R | by name | opal_bias_adjust |
| `.opal_warn_fit_start` | bias-adjustment.R |  | opal_fit, opal_multistart |
| `opal_bias_adjust` | bias-adjustment.R | bias_adj_y, init_bias_adj_a | itself: #361, #373 |
| `.opal_inform_init_bias_adj` | lambdas.R | init_bias_adj_a | opal_check |
| `opal_set_prior_lambda` | lambdas.R | priors | itself: never |
| `opal_catchability` | opal-catchability.R | cpue_data | itself: #302 |
| `opal_data_weights` | opal-data-weights.R |  | itself: #301 B3 |
| `.opal_estimates_check` | opal-estimates.R |  | opal_estimates |
| `.opal_sel_fit_context` | opal-estimates.R |  | opal_check, opal_compare, opal_estimates, opal_mcmc |
| `.opal_from_fit` | opal-io.R |  | opal_from_fit, opal_read |
| `opal_read` | opal-io.R |  | itself: works |
| `init_from` | opal-legacy.R |  | itself: #301 B3 |
| `.opal_attach_fit` | opal-lifecycle.R |  | opal_attach_fit, opal_fit |
| `opal_check` | opal-lifecycle.R |  | itself: #301 B2 |
| `opal_mcmc` | opal-mcmc.R |  | itself: #301 C |
| `.opal_names_context` | opal-names.R | min_age, k_mult_ages | opal_check, opal_compare, opal_estimates, opal_mcmc |
| `.opal_build` | opal-object.R |  | opal_bias_adjust, opal_build, opal_project, plot_biomass_spawning, plot_catch, plot_cpue, plot_hrate, plot_initial_numbers, plot_recruitment, project_dynamics, project_rec_devs, project_selectivity |
| `.opal_make_tape` | opal-object.R |  | opal_attach_fit, opal_bias_adjust, opal_build, opal_diagnose, opal_fit, opal_jitter, opal_mcmc, opal_project, opal_rtmb, plot_biomass_spawning, plot_catch, plot_cpue, plot_hrate, plot_initial_numbers, plot_recruitment, project_dynamics, project_rec_devs, project_selectivity |
| `.opal_obj_identity` | opal-object.R |  | opal_attach_fit, opal_attach_mcmc, opal_bias_adjust, opal_build, opal_check, opal_fit, opal_from_fit, opal_mcmc, opal_msy, opal_obj, opal_osa, opal_posterior, opal_profile, opal_project, opal_read, opal_save, opal_update, plot_biomass_spawning, plot_catch, plot_cpue, plot_hrate, plot_initial_numbers, plot_recruitment, project_dynamics, project_rec_devs, project_selectivity, validate_opal_obj |
| `.opal_obj_make_runtime` | opal-object.R |  | opal_attach_fit, opal_bias_adjust, opal_build, opal_diagnose, opal_fit, opal_jitter, opal_project, opal_rtmb, plot_biomass_spawning, plot_catch, plot_cpue, plot_hrate, plot_initial_numbers, plot_recruitment, project_dynamics, project_rec_devs, project_selectivity |
| `.opal_start_report` | opal-object.R | lf_switch, wf_switch | opal_diagnose |
| `validate_opal_obj` | opal-object.R |  | itself: works |
| `plot_composition` | opal-posterior.R | n_fishery | itself: #312 |
| `plot_prior_posterior` | opal-posterior.R | priors | itself: #312 |
| `opal_msy` | opal-reference-points.R |  | itself: #312 |
| `.opal_osa_warn_lambdas` | opal-residuals.R | priors | opal_osa |
| `.opal_residual_result` | opal-residuals.R |  | opal_osa |
| `opal_profile` | opal-sensitivity.R | priors | itself: #301 C |
| `.opal_check_draws` | opal-validation.R | catch_obs_ysf | opal_check |
| `.opal_diagnose_start` | opal-validation.R | catch_obs_ysf | opal_diagnose |
| `opal_diagnose` | opal-validation.R |  | itself: #301 B2 |
| `.opal_plot_meta` | plot-meta.R | n_year | opal_attach_fit, opal_bias_adjust, opal_build, opal_catchability, opal_check, opal_compare, opal_diagnose, opal_estimates, opal_fit, opal_jitter, opal_mcmc, opal_osa, opal_project, opal_rtmb, plot_biomass_spawning, plot_catch, plot_composition, plot_cpue, plot_hrate, plot_initial_numbers, plot_osa_residuals, plot_recruitment, project_dynamics, project_rec_devs, project_selectivity |
| `.opal_model_input` | plots.R |  | opal_project, plot_biomass_spawning, plot_catch, plot_cpue, plot_hrate, plot_initial_numbers, plot_recruitment, project_dynamics, project_rec_devs, project_selectivity |

Direct reads that stay, each in the list of the scan test (`test-opal-gate.R`): writes in `.opal_build`,
`.opal_start_report`, `.opal_bias_in_use` and `.opal_bias_refit`; `opal_update()` (NULL on v7, where nothing of the data can be
given); the default `year = x$data$n_year` of `opal_msy()` (the gate comes first); `validate_opal_fit` and
`rebuild_opal_object` (old class). The scan leaves out reads from a configuration and from variables named `input`,
`inputs` or `in_j`: a reader that gives an object such a name is not seen.

## Tests

* From the specification, unchanged: `engine` (7), `object` (8), `update` (1 to 3), `save` (all but the second), `gate` (the
  one that lists the exports), `settings` (the third). All pass. One is skipped by its own condition: "the table of outputs is
  hashed apart" needs another `outputs` table, which does not set up before #303; an own test covers the hash.
  `settings` 3 now compares each number in absolute terms (it gave four warnings, "Unused arguments (scale = 1)").
  **For B2:** that the compression cannot be switched off (section 5, R8) is in none of its checks.
* Left out, with the part they need:
  * B2: `update` 4 and 5, `save` 2, `settings` 1 and 2; files `fit`, `order` (its last test B3), `phases-profile` (profiles C), `check`.
  * B3: `estimates`. C: `grid`, `mcmc`, `gate` (the other seven). D: `messages`.
* Own: `test-object-v7.R`, `test-opal-gate.R` (each refused export stops, names itself, and is in the table; runtimes and
  lists; 0.2.0 passes; the scan).

* Whole suite at 78edb413, `NOT_CRAN=true`: 180 files, 48,259 checks, 0 failures, 0 errors, 38 skipped (extended tests, no opal 0.2.1
  library, #303). The extended tests were not run.
* R 4.5.3: `object-v7`, `opal-gate` and `spec-301-*` as of a9a434d0, 629 checks, 0 failures. A file saved with R 4.6.2 is read
  there with `rebuild = TRUE`, with the same signature and identity.
* `R CMD check` without tests and vignettes: 2 notes (`.renvignore`; `head`/`tail` not imported in the composition code), neither
  from this branch.

### Deliberate errors

Each was put into a copy of the branch, installed, and the files `object-v7`, `opal-gate` and `spec-301-*` run (control
without an error: 0 failures).

| Error | Noticed by |
|---|---|
| hash without `engine_inputs` | `spec-301-object` 103, `spec-301-save` 43 |
| `outputs` in the target hash | `object-v7`, "the table of outputs, the phases ..." |
| gate line missing in `opal_msy()` | `opal-gate`, "each refused function stops ..." |
| row missing in the table | **not at first**; now `opal-gate`, "the table and the functions that ask it are the same" |
| a row says "works" too early | `opal-gate`, "the functions that work ..." |
| signature without the forms / without the composition densities | `object-v7`, "a change of any function ..." |
| bounds not in the order of the levels / with fixed elements | `object-v7`, "the bounds are those of the first element ..." |
| constants from the map of the tape (priors of held elements dropped) | `object-v7`, "a tape with another map ..." |
| tape with the object's map | same |
| a direct read of `$data` | `opal-gate`, the scan |
| `opal_update(map = )` let through | `spec-301-update`, `object-v7` |
| failed inner optimisation not named on reading | `spec-301-save` 68 |

The compression that is not put back after an error belongs to B2.

## Not done, by part

* B2: compression of the random-effect Hessian and `TMB` in Imports; texts of R8 and R9 on phases in ENGINE-SPEC.
* B3: names of parameters from the engine's rows. `x$configuration$setup` of a v7 object has the plot tables, the start of B0 and
  no `sel_versions` (R48) or names record: everything else follows from `x$config`.
* D: texts that a v7 user can meet and that say what fits 0.2.0 only: `init_from()`, `opal_fit()` and `opal_bias_adjust()` on wrong
  arguments. The legacy preset's messages about 0.2.0's data list (`setup_dm_integerization`) go with that preset.
* D: the message for a fleet with selectivity at length in a model with weight at age only (R58, ENGINE-SPEC 5, came with #417).
* D: a model whose biology differs by partition sets up, and `opal_build()` stops with the internal text;
  `setup_spawning_youngest*` are not given; `opal_setup()` still asks for rows that only the 0.2.0 engine's inputs need (index terms, a
  weight sample out of use).
* `gate` of D's messages: no test reads the messages for calls that v7 refuses.

## Doubts

1. (Settled: `opal_inner_failed` is for v7 only.)
2. The signature changes with any change to the text of a function the engine uses, comments excluded, so also with a rename or a
   new layout of code. During stage 1b, reading a v7 file from an earlier `dev` will therefore often warn. As today
   for `opal_model()`, but there are now about 100 functions.
3. `opal_read(rebuild = TRUE)` of a changed file is an error without a class, as ruled (section 11, 10).

## After the two reviews (on top of 78edb413)

Rulings in `triage.md`. Commits: f96f94af tests first, dc52f6a7 gate, 9f98e4bc v7 objects, 695c8d6b two set-up messages, 982d4d13 texts, 090531c2 and
6e48c542 corrections of the rounding message, last 2a8dac7d.

* **F1.** `.opal_check_engine_inputs()` runs before any tape of a v7 object whose signature differs. It compares, to a relative
  1e-12, `engine_inputs`, `parameters`, `map`, `random` and `bounds` with those made from `config` (`.opal_model_from_inputs()`, the
  function that also makes the object). Phases are left out, because `opal_update()` can change them. Messages of
  the set-up are not repeated.
* **F4.** `.opal_is_v7()` is true for contract v7 and later, so an object of v8 meets the gate and the error that names both contracts,
  never 0.2.0's code. The name is then a little narrow; its comment says so.
* **`setup_dm_integerization` on the new engine.** 0.2.0's text is written from its data list. `.opal_engine_message_rounding()` makes the few fields it
  reads from the engine's own samples, before and after rounding, so nothing of the adapter runs. Compared with the text of 0.2.0 on Opakapaka,
  `opal_baseline` and `io_yft` with 18 sets each of caps, `var_adjust`, unused and unweighted fleets: 54 of 54 identical. Two differences
  found on the way were corrected, each with a test: the order of length and weight, and the words on combining bins for a changed import. Only under the legacy preset: the default one does not round (R56).
* **Left as it is.**
  * The checksum warning can come more than once from one call: `opal_read()`, `opal_build()` and the tape each check, for v6 objects too, and
    a single warning is more than one line.
  * `opal_update()` has no early return for v7: the reset of build and fit at its end would then stand twice.
  * An added element `data` passes `validate_opal_obj()`; nothing can read it.

### Checks

* Whole suite at 2a8dac7d, `NOT_CRAN=true`: 180 files, 48,364 checks, 0 failures, 0 errors, 38 skipped. A first run at 982d4d13 had one failure, in
  `spec-300-likelihoods` (`.opal_engine_observed()` no longer gave NULL for a sample rounded to 0); the code was corrected, not the test.
* Extended tests of the files that have some (`OPAL_EXTENDED_TESTS=true`): 18 files, 7,690 checks, 0 failures, 0 errors, 9 skipped (no opal 0.2.1 library).
* R 4.5.3: new test files at cc92b30a, 737 checks; the one error was a wrong expectation in a new test, corrected in 2a8dac7d and rerun:
  738 checks, 0 failures. Same signature and identity as R 4.6.2; a file of 4.6.2 is rebuilt.
* `R CMD check` without tests and vignettes at 6e48c542: the same 2 notes.
* Deliberate errors: the reviewer's 64 and 16 for the new code, in the loaded namespace, `object-v7`, `opal-gate` and `spec-301-*`. All eleven that
  the review names (`j`, `j2`, `k`, `n`, `o`, `o2`, `aw`, `w`, `s24`, `s15`, `ay`) are noticed. Three are not: `av` (changes nothing on v7), `bb` (a report that
  is no list, which the new engine does not give), `s23` (only the trace that is printed). `bc` is noticed by `spec-338-catch`, `as` since cc92b30a.

## After the check of the fixes (on top of 2a8dac7d)

a87aeed5 and f2556b7f, then `upstream/dev` 96d9bf53 (with #417) merged in 2c275395, without a conflict.

* **V1, V2.** The signature starts from `.opal_engine_inputs()` and `.opal_model_from_inputs()` as well, and has the values of the tables
  that the code reads (`.opal_parameter_spec`, units, order of events, `counts` and `weighted` of the likelihoods, ...; 17 of them), without
  functions in them. A corrected table is thus noticed like corrected code. 234 functions. 0.10 s once per session (0.05 before).
  Price: an edit of a message of the builder also changes it.
* **V3.** `.opal_engine_inputs()` gives the message on bounds of random effects itself, before that on rounding. With the 0.2.0 engine it is held back.
* **G3.** `.opal_same_values()`: each number by itself, to 1e-12 times the largest of its vector (corrected by the orchestrator in 643c1c17: rounding of 0 differs between computers); NA, NaN, Inf and -Inf only as themselves; everything that is no double
  (integers, factors, text) and all attributes exactly. The reviewer's 38 changed vectors of Opakapaka are all refused (36 before), and all
  objects that they found sound still pass, the four imports among them. Since Gemini's review the largest counts as at least 0.01, so a vector that is all rounding of 0 is the same too (W1).
* **G4.** Tests for a contract v10, for a check that is quiet, and for the advice when a 0.2.0 object comes first.
* Deliberate errors in the new code: 9 of 9 noticed (one, `all.equal()` put back, only after a test was added).
* Checks at 2c275395 (after it only a sentence of ENGINE-SPEC changed, e8f50b43): whole suite 182 files, 48,993 checks, 0 failures, 0 errors, 38 skipped.
  R 4.5.3: 781 checks of the new test files, 0 failures; signature and identity as in R 4.6.2, also in a new session and with `LC_ALL=C`.
  `R CMD check` without tests: the same 2 notes. Default engine against `dev` 96d9bf53: identical but for `updated_at`; of 244 calls and outputs 242
  are the same, the other two are the known `print()` and `summary()`. The extended tests were not run again.

## After Gemini's review (on top of 643c1c17)

Rulings in `triage-gemini.md`. All findings reproduced first. Commits 342d80a0 (gate: 1, 3, 4), 08dd0d7c (2), ff080141 (9, comments), 4f73c5c1
(5 to 8, D3, W1) and 680575d5 (two tests).

* **1, 3, 4.** `.opal_find_new_engine()` collects the new objects and runtimes in any list, at any depth; opal's own objects and tables are closed,
  environments are never asked. The advice looks at all of them. Whether 0.2.0 can run a model is found by running its adapter, quietly, only for the text of the
  error (0.1 s for Opakapaka, some seconds for `opal_baseline`).
* **2.** The two warnings come from the texts of 0.2.0, whose functions were split into "find" and "write": the new engine finds the samples in its own
  records. They are raised while its inputs are made (phase "inputs"); 0.2.0's `composition_no_catch` has the phase "diagnostics" in `setup$messages`.
  With `engine = "0.2.0"` both are held back, also for a model that only the new engine runs, where setup said nothing of them before.
* **5.** Not with `.opal_sanitize_tables()`: it changes the order of the attributes of every table, and an import then no longer knows its
  unchanged compositions by their hash (found by the comparison below: another text on rounding). `.opal_drop_readr()` touches only the tables concerned. Only with the new
  engine, so the setup for 0.2.0 is as before.
* **D3.** `setup_config_format` stops there, with the text of `opal_setup()`.

### The messages of both engines

Compared, id by id and text by text: every configuration that any test file which sets a model up gives to `opal_setup()`
(recorded during a run of the tests; 1,447 different ones, the four bundled models among them), each under both presets.
`test-engine-messages.R` keeps this for 18 models, with the table of the reasons; a difference without a row fails, and a row that no model needs too.

| Message | Only with | Preset | Why |
|---|---|---|---|
| `setup_legacy_recomputed` | 0.2.0 | both | Says which of the stored inputs of an import are made again; the new engine uses none |
| `setup_new_engine_only` | 0.2.0 | both | Names the new engine as the way out |
| `composition_no_catch`, `setup_truncate_tails`, `setup_dm_integerization` | 0.2.0 | default | The new engine does not do this under the default preset (R18, #380, R56); 0.2.0 does it under both |
| `setup_composition_snapshot` | new | default | What the new engine does instead of the flat composition |
| `setup_composition_outside` | new | both | A fleet and type without any fish in its size range; 0.2.0 has no message |
| `setup_dirichlet_empty` | new | both | New advice (#300); 0.2.0's messages stay as they are |
| warning without id, "LF/WF scheme n has observed bins narrower than ..." | 0.2.0 | both | **A gap.** The new engine shares the fish predicted in a model bin among narrower bins by width as well, and does not say so. See below |
| errors `setup_dirichlet_zero`, `setup_share_conflict` | new | default | Held back for 0.2.0, which runs these models (#300, R57) |
| error `setup_bins` (no weight grid) | 0.2.0 | legacy | Only 0.2.0 needs that grid |

* Where one engine stops with an error, the messages of its later checks (`setup_bias_adjustment`, `setup_bins_grid_short`, `setup_defaults`) come from the other only.
* `composition_no_catch` differs for 7 configurations of `test-informing-checks.R`: imports whose stored fields were damaged on purpose. 0.2.0 reads these
  fields, the new engine the tables. For one more, 0.2.0 cannot run the model.
* **Finding 11.** Of the two messages that are held back without a condition no model loses one: `setup_legacy_random_bounds` is the same on both
  engines in all configurations, and so is `setup_dm_integerization` under the legacy preset. For a model that 0.2.0 cannot run, `opal_setup()` with that engine gives neither,
  as before; it names the new engine, which gives them.

**Open: narrow bins.** 42 of the 1,447 configurations, among them those of the `io_yft` articles (weight samples), have the warning on 0.2.0 only. Not added:
its text numbers the schemes of 0.2.0's data and has no id, and `opal_baseline` (weights) would get it on the new engine but not on 0.2.0, which does not prepare an
import again. Suggested: an issue for a message with an id that names the fleets, on the new engine.

### Checks

* Whole suite at 4f73c5c1, `NOT_CRAN=true`: 183 files, 49,144 checks, 0 failures, 0 errors, 38 skipped. After it only two tests grew (680575d5); their files were rerun.
* Extended tests at 4f73c5c1: 18 files, 7,715 checks, 0 failures, 0 errors, 9 skipped (no opal 0.2.1 library).
* R 4.5.3 at 680575d5: `object-v7`, `opal-gate`, `engine-messages`, `spec-301-*`: 932 checks, 0 failures, 1 skipped (#303). Same signature and identity as R 4.6.2.
* `R CMD check` without tests and vignettes: the same 2 notes.
* Default engine against `dev` 96d9bf53: Opakapaka and `io_yft` (setup, objects, objective, gradient, report, one fit) identical but for `updated_at`; of 248 calls 246 the same, the
  other two are the known `print()` and `summary()`. New: `opal_setup()` on the 1,447 recorded configurations gives the same messages, errors and results but for the
  text that names the new engine (40). (25 more had another hash only because they hold a pointer or a function; compared by value they are equal.)
* Deliberate errors in the new code: 29 of 29 noticed, two of them (a gate whose try-out is not quiet, samples with lambda 0) only after a test was added.

## After the check of those fixes (on top of cc06414a: 680575d5 with dev 07db2d71)

14650333 and e7564735. `opal-structure`, set-up, object, gate, compare, messages and `spec-301-*` tests at e7564735: 7,967 checks, 0 failures, 2 skipped. The whole suite was not run again by the worker.

* **X1.** `.opal_old_engine_runs(objects)`: first the quick limits of all, then the adapter for at most three different configurations, none after a refusal.
  TRUE, FALSE or NA (not known). `opal_baseline` with a changed `n_cap`: one object 2.6 s, 50 with the same configuration 3.8 s, 8 different ones 10 s, which is about the
  longest it can take for that model.
* **X2.** A runtime gives NA, and the advice is then "If the engine of opal 0.2.0 can run the model, ...". With an object beside it that 0.2.0 cannot run, it says so.
* **X3.** `.opal_plain_tables()` (was `.opal_drop_row_names()`): each table enters the hash of the configuration, and that of the outputs, as a plain data frame. Any other
  attribute of a table is left out too; the engine reads none. Tibble, readr and plain tables: one identity. Column type, a value changed by 1e-15, order and names
  of columns and a missing row: all different. R 4.6.2 and 4.5.3 agree on the signature (unchanged) and on the identities of Opakapaka and `opal_baseline`, plain and with
  tibbles, and of a saved file. Identities of v7 objects saved before have changed.
* The new tests fail on cc06414a.
