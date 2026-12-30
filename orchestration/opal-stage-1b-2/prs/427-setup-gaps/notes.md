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
  naming the parameter the list lacks (decided by the orchestrator). On `dev`
  such an import does not build unchanged; after an edit of its parameters
  (B0 times 1.0001, found by the review) it ran on 0.2.0 with theta = 1 and no
  message.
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

## After the review (`review.md`, `triage.md`)

- Narrow bins of fleets that are not fitted: neither engine says anything.
- Observation and catch timing rows without a target are reported as missing
  times, not duplicates (movement rows may have no target).
- A fleet with `lambda` 0 needs no theta row. On the 0.2.0 engine
  `opal_update()` or `opal_grid()` can raise that weight on the object with
  theta held at 1, so setup says so there, with `setup_dispersion_weight_zero`
  (ruling 3; *(proposed)*). The new engine refuses both updates and says
  nothing. The gap ends with the 0.2.0 engine (#309). `R/opal-lifecycle.R` is
  not touched.
- Messages: one call a line; the legacy preset's calls are said to estimate
  theta from 1 without a prior; the name message says how to keep the name;
  `version` "" is named.
- Nits not changed: one row with both a version and no target gives two
  problems; mixed distributions take two rounds; `log_wf_tau` in the 0.2.0
  data list is still dropped by `opal_from_legacy()`, and "bytes" names still
  end in a plain R error (both older); the fuzz edit `narrow_bins` meets the
  biology-at-length check on `opakapaka` (the gap tests cover narrow bins).

## Checks

At head 2650f01 (base 2085bf64; pull request 431 not merged):

- Whole suite, `NOT_CRAN=true`, one process per file: 184 files, 49,781
  checks, no failure or error, 40 skipped (extended tests).
- At 6ff3ce7, before `setup_dispersion_weight_zero` (a message only): the
  next extended tests, comparison and 29 mistakes. Three more mistakes on the
  new message were each noticed.
- Extended tests of the eight setup, structure, fuzz and message files: pass.
- `R CMD check --no-manual --ignore-vignettes --no-tests`: 2 notes
  (`.renvignore`; `head`/`tail` not imported), neither from this change.
- Base against branch, 7,008 configurations: wherever both accept, `data`,
  `inputs` and `engine_inputs` are identical. Newly refused: 60 runs with a
  duplicated timing row, 2 with a removed theta row. Newly accepted: none.
- Mistakes on purpose: 29, 28 noticed by `test-opal-setup-gaps.R`. Dropping the
  `Encoding(x) == "unknown"` condition of the name check changes nothing that
  can be seen (text is marked as UTF-8 before it). An earlier count of 19 of
  19 was wrong on this one. The fuzz file noticed none of the eight the review
  found unnoticed.
- Before the review (heads e3131fa and f90e2b1): article `io-yft-new-interface`
  chunks run with `knitr::knit` (HTML not rendered: sass step of this
  container); memory benchmark setup cases, allocation +0.7% at most, peak RSS
  within 1%.
