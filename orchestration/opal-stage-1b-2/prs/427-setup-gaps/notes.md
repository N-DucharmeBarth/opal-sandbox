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
  cannot create a missing row (`verb_no_rows`). Agreed by the orchestrator.
  Under the legacy preset `weights()` adds the row fixed, so the message adds
  `parameter_values(..., estimate = TRUE)` for the same fleets. There is one
  `weights()` call per distribution, so none is overwritten. Tested: the calls
  for one fleet change no other row (start values, bounds, priors, estimate),
  no likelihood value but that fleet's `origin` mark, no data and no setting.
  A theta row with target NA is `setup_reference`, and the message gives the
  call that removes it; no NA or double row is left.
- Point 1, imports: `opal_from_legacy()` of a Dirichlet source without
  `log_lf_tau` or `log_wf_tau` writes no theta rows, and setup now refuses it,
  naming the parameter the list lacks (decided by the orchestrator). No such
  model built on `dev` on either engine (tried with `opakapaka` length data and
  with weight data: "object 'log_wf_tau' not found" or "Prior name and
  parameter index disagree" on 0.2.0, a TMB type error on the new engine), so
  no model that ran is refused.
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
  - `test-setup-start-messages.R`: theta rows removed by hand, and an import
    without `log_wf_tau`, are now refused, so those cases assert the refusal;
    the printed calls are tested on theta fixed with the rows there, or on rows
    added again by `weights()`.
  - `test-spec-369-dm-rounding.R`: its imports with weight data now give the
    source a fixed `log_wf_tau`.
  - `test-opal-setup.R`: a rebinned case expects both messages; a #316 case
    drops its row instead of setting the target to NA (now its own problem).
  - `test-informing-checks.R`: `setup_bins_narrow` added to the expected ids.
  - `test-engine-messages.R`: the "narrow bins" difference between the engines
    is gone, so its row is removed.
- Article `io-yft-new-interface`: the paragraph on the engine warning now
  explains `setup_bins_narrow`.

## Checks

- Whole suite, `NOT_CRAN=true`, one process per file, at head 227eea4: 184
  files, 49,736 checks, one failure (`test-opal-gate.R` read a `$engine` of the
  parameter registry as an object's), fixed in the head; that file and the two
  message files were run again and pass. 40 skipped (extended tests).
- Extended tests (`OPAL_EXTENDED_TESTS=true`) of the nine setup, structure,
  fuzz, message and legacy files: all pass (run before the change to imports).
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
  with a duplicated timing row, 2 with a removed theta row. (Run before imports
  without theta were refused; the bundled imports have their theta.) Newly accepted:
  none. Messages differ only where 0.2.0's narrow-bin warning, or nothing on
  the new engine, became `setup_bins_narrow`.
- Fuzz file: now edits `settings` and `partition_groups`, draws wrong options
  and column types, has a weight-composition model and compares the ids of
  each targeted edit; 100 to 126 s here (about 105 s before).
- Mistakes on purpose: 19, each noticed by `test-opal-setup-gaps.R` (made
  before the advice for theta rows was rewritten; its new tests were not
  mutated).
- Memory benchmark cases (base to branch): allocation +0.1% to +0.7% for
  `opaka_setup` and `io_yft_setup`, 0 for the build cases; peak RSS within 1%.
  Times overlap between repeated runs (`opaka_setup` 0.14 to 0.24 s for the
  same library).
