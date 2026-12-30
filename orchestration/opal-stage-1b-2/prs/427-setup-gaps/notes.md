# #427: gaps in the checks of `opal_setup()`, worker notes

opal branch `427-setup-gaps` (base `upstream/dev` 537af4df, with pull request
431 merged in), pushed to the fork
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
- A fleet in the calendar with `use = TRUE` needs its theta row at every
  `lambda`, 0 too, on both engines (second round; ruling 3 withdrawn): data of
  weight 0 are still simulated (ENGINE-SPEC R52). The printed calls add such a
  row fixed and keep the weight at 0. Run on both presets: setup, build and
  `simulate()` work; the only warning is that compositions are simulated
  without the weight. `setup_dispersion_weight_zero` is gone again.
- Messages: one call a line; the legacy preset's calls are said to estimate
  theta from 1 without a prior; the name message says how to keep the name;
  `version` "" is named.
- Nits not changed: one row with both a version and no target gives two
  problems; mixed distributions take two rounds; `log_wf_tau` in the 0.2.0
  data list is still dropped by `opal_from_legacy()`, and "bytes" names still
  end in a plain R error (both older); the fuzz edit `narrow_bins` meets the
  biology-at-length check on `opakapaka` (the gap tests cover narrow bins).

## After the second reviewer (`gemini-review.md`)

All twelve reproduced as reported (1.1 is Windows only; imitated by mocking
`.opal_session_ascii_only()`).

1. Names: "bytes" and invalid UTF-8 are reported; an ASCII-only session is told
   by `l10n_info()`; bytes beyond ASCII are shown from `charToRaw()`.
2. `setup_bins_narrow` does not name fleets of weight 0.
3. `weights(distribution = "multinomial")` without `target` removes orphan theta
   rows. On `dev` an untouched import estimates theta for a fleet without
   compositions (as 0.2.0 does with that map); not changed.
4. An overlap within the edge tolerance does not count, in the message only.
5. An untargeted row of a wrong parameter or quantity is one problem.
6. Narrow bins are judged as pooled or cut, with `.opal_engine_scheme()`.
7. Only likelihood rows in use ask for theta. **For OPEN-ITEMS:** the printed
   calls give no `group` (setup refuses such models until stage 11a).
8. Not followed (ruling): the recomputation is said by `setup_legacy_recomputed`.
9. A movement is one row per step; an untargeted catch or observation row is
   `setup_reference`, once. Timing keys are named with month and season.
10. Fuzz ids are asserted by model and edit; `narrow_bins` splits the observed
    bins and checks its message. It found a crash of the new code (`tails` NA),
    fixed.
11. Fleets are named in sorted order.
12. CONFIG-SPEC text of `setup_dm_integerization`; the `""` hint.

Design: estimated theta at weight 0 unchanged (ruling). **For OPEN-ITEMS:**
several length-weight versions in the bin checks, with stages 8 and 11a.
Third-look nits done.

On Windows, in a checkout of the branch:
`Rscript -e "devtools::test(filter = '^opal-setup-gaps$')"`

## Fourth look

F1: 0.2.0 keeps every bin of samples not on the model's own, so its narrow bins
are said whatever the limits (objective 294.08195 with and without). F2: in the
"C" locale, text marked Latin-1 is converted as before. F3: behaviour kept, said
in NEWS and the PR text. F4: no look at narrow bins with invalid options. End
bins reach the ends of the grid under "accumulate". `.opal_engine_kept_bins()`
is shared with the engine (20,000 random inputs: `.opal_engine_scheme()` as at
69b6ead). **For OPEN-ITEMS:** an extra `timing` row naming an unknown fleet or
index is accepted, as on `dev` (needs more than one line).

## Checks

At head eeb3c4e (`upstream/dev` c8b95748 merged):

- Whole suite, `NOT_CRAN=true`, one process per file: 190 files, 52,077
  checks, no failure or error, 41 skipped (extended tests).
- `R CMD check --no-manual --ignore-vignettes --no-tests`: 2 notes
  (`.renvignore`; `head`/`tail` not imported), neither from this change.
- Mistakes on purpose for the fourth look: 9, all noticed.
- At 69b6ead, not repeated: extended tests (all pass); base against branch,
  7,008 configurations on both engines (identical where both accept, newly
  accepted none).
- Before the first review (heads e3131fa and f90e2b1): article
  `io-yft-new-interface` chunks run with `knitr::knit` (HTML not rendered: sass
  step of this container); memory benchmark setup cases, allocation +0.7% at
  most, peak RSS within 1%.
