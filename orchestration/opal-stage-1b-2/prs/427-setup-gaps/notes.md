# #427: gaps in the checks of `opal_setup()`, worker notes

opal branch `427-setup-gaps` (base `upstream/dev` 2085bf64), pushed to the fork
as `tmp-427-setup-gaps`. Decisions marked *(proposed)* are for the project lead.

## The six points: before (on `dev`) and now

| | On `dev` | Now |
|---|---|---|
| 1. Missing or NA-target theta row, Dirichlet(-multinomial) fleet | Passes, theta held at 1. `io_yft_obs`, default preset: 308 free parameters, objective 18218.64; one row dropped: 307, 18217.03; all dropped: 292, 18192.85 | `setup_dispersion_missing` (phase counts), naming the fleets, with two `weights()` commands (both run in a test). A row without a target is `setup_reference` |
| 2. Second set of rows with a `version` on a parameter without versions | Accepted (`opakapaka` with `initial_deviation`, `index_extra_sd`, `length_comp_theta`); the new engine gets twice the values. A single row given a version failed in phase inputs as "missing from the parameters table" | `setup_reference`, one problem per parameter (phase references) |
| 3. Two `timing` rows with one key | Index and composition: the first is used. Catch: `setup_catch_shares` "sum to 2" | `setup_duplicate` (phase structure) for index, composition, movement and catch (catch pulses differ in `fraction`) |
| 4. `length_weight_a`/`b` of 0 or below | `io_yft_obs` passes (unused there: catch in numbers, fecundity given). `wcpo_bet`: a = 0 or b <= 0 gives a non-finite start in `opal_obj()`; a = -1e-5 gives a finite objective from nonsense | `setup_parameter_value` |
| 5. Fleet, index, pool or version name not valid in the session's encoding | Windows-1252 pool name `stock`: unclassed "Character encoding must be UTF-8, Latin-1 or bytes". One renamed fleet, index or version on `opakapaka` passed | `setup_name_text` (phase structure), the check #316 made for partition names, now `.opal_check_names_text()` |
| 6. Observed bins narrower than the model's | 0.2.0 warns without an id; the new engine says nothing | Message `setup_bins_narrow`, same on both engines, naming fleets; 0.2.0's warning is then muffled |

## Differences from the brief and behaviour changes to report

- Point 1: the repair command is `weights()`, not `parameter_values()`, which
  cannot create a missing row (`verb_no_rows`). *(proposed)*
- Point 1, imports: `opal_from_legacy()` of a Dirichlet source without
  `log_lf_tau` or `log_wf_tau` writes no theta rows. The brief says nothing
  opal makes may be refused, and tests of #369 rely on such an import of weight
  data passing with a way out printed. So `setup_dispersion_missing` is not
  raised when the import record shows the source had no such parameter.
  *(proposed)* For these imports theta = 1 therefore still passes setup. With
  length data (`opakapaka`, switch 2 or 3) such an import does not build on
  `dev` or now ("Prior name and parameter index disagree" on 0.2.0, a TMB type
  error on the new engine): an older fault, not changed here.
- Point 1, other writers: the verbs, `opal_config()` and the bundled
  configurations write the rows. The sandbox's SS3 converter writes 0.2.0
  lists with a full `log_lf_tau`.
- Point 3: a duplicated catch row is now `setup_duplicate` instead of
  `setup_catch_shares`. *(proposed)*
- Point 5: names that passed before because nothing sorted them (one fleet,
  index or version of `opakapaka`) are now refused. *(proposed)*
- Point 6: imports that did not warn before now get the message (the weight
  bins of `opal_baseline`, stored prepared).
- Existing tests edited, none skipped or loosened:
  - `test-setup-start-messages.R`: theta rows removed by hand are now refused,
    so those cases assert the refusal; the printed calls are tested on theta
    fixed with the rows there, or on rows added again by `weights()`.
  - `test-opal-setup.R`: a rebinned case expects both messages; a #316 case
    drops its row instead of setting the target to NA (now its own problem).
  - `test-informing-checks.R`: `setup_bins_narrow` added to the expected ids.
  - `test-engine-messages.R`: the "narrow bins" difference between the engines
    is gone, so its row is removed.
- Article `io-yft-new-interface`: the paragraph on the engine warning now
  explains `setup_bins_narrow`.

## Checks

- Whole suite, `NOT_CRAN=true`, one process per file: 184 files, 49,698
  checks, no failure or error, 38 skipped. The first full run showed three
  failing files (the last three above, before their edits, and the import
  exemption); the files touched after it were run again, the rest not.
- Extended tests (`OPAL_EXTENDED_TESTS=true`) of the nine setup, structure,
  fuzz, message and legacy files: all pass.
- `R CMD check --no-manual --ignore-vignettes --no-tests` (tests are the run
  above): 2 notes (`.renvignore`; `head`/`tail` not imported), neither from
  this change. `quarto` not available to the check.
- Article `io-yft-new-interface`: every chunk runs (`knitr::knit`); the HTML
  render stopped at the sass step of this container, not run.
- Base against branch, 7,008 configurations (8 bundled, 4,000 value edits,
  3,000 random edits of the fuzz test; 0.2.0 for all, the new engine for a
  third): wherever both accept, `data`, `inputs` and `engine_inputs` are
  identical (`opal_baseline` and `wcpo_bet` needed a hash that ignores readr's
  `spec` and `problems` attributes, and were run again). Newly refused: 60 runs
  with a duplicated timing row, 2 with a removed theta row. Newly accepted:
  none. Messages differ only where 0.2.0's narrow-bin warning, or nothing on
  the new engine, became `setup_bins_narrow`.
- Fuzz file: now edits `settings` and `partition_groups`, draws wrong options
  and column types, has a weight-composition model and compares the ids of
  each targeted edit; 100 to 126 s here (about 105 s before).
- Mistakes on purpose: 19, each noticed by `test-opal-setup-gaps.R`.
- Memory benchmark cases (base to branch): allocation +0.1% to +0.7% for
  `opaka_setup` and `io_yft_setup`, 0 for the build cases; peak RSS within 1%.
  Times overlap between repeated runs (`opaka_setup` 0.14 to 0.24 s for the
  same library).
