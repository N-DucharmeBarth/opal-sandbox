# Notes of part B1 of #301 (`301-object`)

Worktree `/home/user/opal-301b`, base `upstream/dev` 7e3bd0b7, pushed to the fork as `tmp-301-object`.

## What is there

| File | What |
|---|---|
| `R/opal-gate.R` (new) | names of the engines and contract, `.opal_is_v7()`, `.opal_engine_of()`, `.opal_data_of()`, the table `.opal_engine_functions`, `.opal_gate()`, the mark on a runtime |
| `R/opal-object-v7.R` (new) | object from a setup, optimiser's bounds, identity, signature, tape, refusals of `opal_update()` |
| `R/opal-setup.R` | `engine =`; the handlers that hold messages back moved, unchanged, to `.opal_engine_inputs_beside()`, used with `"0.2.0"` only |
| `R/opal-object.R` | branches for v7; `.opal_obj_new()`, `.opal_obj_validate_growth()`, `.opal_b0_start()` and `.opal_build_finish()` cut out so that both engines share them |
| `R/opal-io.R`, `R/opal-lifecycle.R`, `R/opal-fit.R`, `R/plot-meta.R` | save, read, update, metadata, calendar |
| 23 other files of `R/` | a gate line in each refused export, reads of `$data` through `.opal_data_of()` |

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
  this class when the inner optimisation is the cause, on both engines, same text. `opal_read(rebuild = TRUE)` turns
  it into `opal_read_inner_failed` for v7.
* **R9.** The tape uses the constants of the object as stored, whatever the map of the tape.

## Changes for `engine = "0.2.0"`

Setup, object, built object, objective, gradient and report of Opakapaka and `io_yft`, and a whole Opakapaka fit, are
`identical()` to 7e3bd0b7 but for `provenance$updated_at`. What a user can see:

* `print()` of an object's summary has a line "Engine: 0.2.0 (opal_model_contract_v6)", and `summary()` an element `engine`.
* The message, the error and the line in `print()` for a model that 0.2.0 cannot run now name `engine = "event_walk"`,
  as the design says. **Three expectations in `test-engine-inputs.R` hold these texts word for word and were
  changed to the new ones**; the test now also builds that model on the new engine.
* The class `opal_inner_failed` above.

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
  `settings` 3 gives four testthat warnings, "Unused arguments (scale = 1)" (`expect_equal()` of the third edition has no
  `scale`; the comparison is then relative, as in all files of that author). Not changed.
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

* B2: compression of the random-effect Hessian and `TMB` in Imports; terms of the objective in the message of a start that is
  not finite (on v7 it names the start of B0 only); texts of R8 and R9 on phases in ENGINE-SPEC.
* B3: names of parameters from the engine's rows. `x$configuration$setup` of a v7 object has the plot tables, the start of B0 and
  no `sel_versions` (R48) or names record: everything else follows from `x$config`.
* D: a model whose biology differs by partition sets up, and `opal_build()` stops with the internal text;
  `setup_spawning_youngest*` are not given; `opal_setup()` still asks for rows that only the 0.2.0 engine's inputs need (index terms, a
  weight sample out of use); the advice of `opal_read()` for refused `makeadfun_args` says `opal_obj(y$data, ...)`.
* `gate` of D's messages: no test reads the messages for calls that v7 refuses.

## Doubts

1. `opal_inner_failed` is new on the 0.2.0 engine too (class only). `opal_read()` needs to tell this cause from others. If 0.2.0's
   errors must keep their class, it can be limited to v7.
2. The signature changes with any change to the text of a function the engine uses, comments excluded, so also with a rename or a
   new layout of code. During stage 1b, reading a v7 file from an earlier `dev` will therefore often warn. As today
   for `opal_model()`, but there are now about 100 functions.
3. `opal_read(rebuild = TRUE)` of a changed file is an error without a class, as ruled (section 11, 10).
