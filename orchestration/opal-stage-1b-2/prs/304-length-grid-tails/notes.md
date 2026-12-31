# #304, `length_grid_tails`: notes of the worker

Base `upstream/dev` 537af4df, branch `304-length-grid-tails`, pushed to the fork as
`tmp-304-length-grid-tails`. The numbers and the recommendation are in `study/README.md`.

## Where length at age is used, and that all of it goes by the setting

| Place | Uses |
|---|---|
| `.opal_engine_key()` (`R/engine-curves.R`), once per growth curve | on the tape: selectivity, selected weight, weight, maturity, fecundity, M at length, both kinds of composition, by partition |
| `.opal_weight_at_age()` (`R/config-biology.R`) | fecundity from the weight at length, when a model has as many bins as ages |
| `.opal_per_recruit()` (`R/config-defaults.R`) | the start of B0 |
| `.opal_spawning_is_biomass()` (`R/opal-names.R`) | the unit in which B0 is shown |
| `.opal_engine_share_on_bins()` | the share within the bins, for the check of M by length; the same under both values |

All call `.opal_length_key()`. `get_pla()` itself, which 0.2.0 uses, is as it was.

## Choices *(proposed)*, for the project lead

1. **Decided on 2026-12-30:** the default preset uses `"accumulate"`, the legacy preset `"renormalise"`; the value
   changes together with the default engine (#301, part D). Until then `.opal_preset_length_grid_tails` in
   `R/opal-config.R`, the only place, has `"renormalise"` for both.
2. **0.2.0 refuses `"accumulate"` through `setup_new_engine_only`**, not by a stage check: `opal_setup()`
   accepts the configuration with `inputs` NULL and names the setting and the new engine; `opal_obj()` stops.
   A stage check would say that a later version of opal has it, which is not so.
3. **Message `setup_length_grid_tails`** when the value is not the preset's, as ENGINE-SPEC 9.1 asks.
4. **M by length and an age off the bins** (`setup_mortality_length_bins`): under `"accumulate"` a message, not
   an error, under both presets, and none when M is the same in every bin. The M is that of the end bin, by the rule, and not near 0. All ages concerned are named.
5. **`opal_config()` always writes the setting**, so that a later change of a preset does not change a written
   configuration. A configuration without it means `"renormalise"`. Saved objects of the new engine without it
   have to be set up again (`engine_inputs_changed`).
6. **The SD counts without its sign.** The CV line can make it negative (`npo-bsh`: -1.2 at the first age);
   `get_pla()` cancels the sign by its division.
7. **Default fecundity at age follows the setting.** It is fixed input made with the key, so the old one would give a
   wrong spawning output. `setting()` calculates it again when it is still opal's default, and message
   `setup_fecundity_length_grid_tails` covers a direct edit of `cfg$settings`. opal had no way for defaults that depend
   on a setting: the others are read-only and ask for a new `opal_config()`. Of the four places that make a key at
   setup, fecundity is the only fixed input; B0 is a start and stays.
8. **No message for a grid that starts too high.** `setup_bins_grid_short` looks at the upper end only. The
   two values hardly differ there: with `io_yft` cut at 35 cm the last year's spawning biomass is about 6% too low with
   both. Accepted on 2026-12-30: no message.

## Middle of the end bin

A fish beyond the grid has the weight, maturity, selectivity and M of the middle of the end bin, as in SS3
(manual, chapter on the data file: "population length bins"; `calc_ALK()` in `SS_ALK.tpl`,
nmfs-ost/ss3-source-code b2b0b034). It matters when an end bin holds much of an age: with `io_yft` cut at
150 cm (mean of the oldest age 144 cm) SB comes out 33% too high (76% with `"renormalise"`). A longer grid is
the remedy, and the message says so. I propose no further setting.

SS3's data bins are a second matter: they may be fewer than the population bins and pool the rest at both ends
(`SS_readdata_330.tpl`). opal's samples have bins of their own and their own setting (`tails` of a composition).

## Reference

SS3's printed matrix has 6 digits and is made with ADMB's `cumd_norm()` (Abramowitz and Stegun 26.2.17, error up
to 7.5e-8). So 1e-8 cannot be reached with the exact curve. The test holds 12 and 8 values from the matrices of
`npo-bsh` 02e and `npo-swo` 07: a calculation by loops with that formula gives all 6 digits, opal is within 1e-6.
The study has all 1401 values.

## Verified

* `"renormalise"`: objective, gradient, every result and every message identical to the base to the last bit, for
  Opakapaka, `io_yft`, `wcpo_bet` and `opal_baseline` under both presets on the new engine, and on 0.2.0.
* Tape of the curves: 23,180 operations with `"renormalise"`, 21,332 with `"accumulate"` (Opakapaka); 91,217
  and 88,809 (`io_yft`).
* 34 mistakes on purpose (below), each noticed, 33 by `test-length-grid-tails.R` and one by `test-engine-inputs.R`.
  Three were not at first (the unit of B0; the message without length bins; the other checks of M); the test was extended.
* The walk, the index, the harvest rate and both kinds of composition against the count by loops of
  `helper-spec-length-within-age.R`, which got the second rule, on bins that miss much of the ages at both ends.
* Whole suite, `NOT_CRAN=true`, one process per file, on 858c2fc4: 185 files, 50,579 checks, 38 skipped, 1 failure in
  `test-spec-299-engine.R`: the hand-written tables lacked the new option (`helper-spec-299.R`). Corrected in b86dcda9;
  the 21 files that use that helper were run again, all pass. The only other changes since are comments, help and one check.
* Extended tests: `test-length-grid-tails`, `test-opal-setup-catalogue`, `test-spec-length-within-age`, and, though not
  touched, `test-engine-objective`, `test-io-yft-new-interface-part1`, `test-reference-0.2.1`, `test-reference-harness`:
  all pass. Opal 0.2.1's own library was not installed here, so the last two compare with stored values only.
* `R CMD check` without tests, vignettes and manual: 2 notes, neither from this change (`.renvignore`; `head`/`tail`).
* The row of `test-length-grid-tails.R` in `_test-times.csv` has to come from the CI run of the pull request (6 s here).
* `dev` e0d3c1b2 is merged; `301-fits` (9992dbe1) merges without conflict.

### The mistakes

Last or first bin ending at its edge; edges off by one bin; the sign of the SD kept; a grid of one bin empty; shares
that sum to less than 1; the engine, the B0 start, the unit of B0 or fecundity at setup ignoring the setting; the
option not passed on; 0.2.0 running `"accumulate"`; no setting read as `"accumulate"`;
each preset changed; a third value accepted; old configurations refused; `"renormalise"` changed by 1e-15; the texts
of `setup_bins_grid_short` swapped; the message at the preset's value, or without bins; M by length refused, only one
age named, the wrong end named, the other checks of M skipped, a warning under the legacy preset, a message at constant M; the summary silent, or
stopping at an unknown preset; fecundity left by `setting()`, an edited one overwritten, that of the legacy preset left, no
message after an edit; the legacy text on M lost.

## What changes with each choice of the default

* `"renormalise"`: nothing.
* `"accumulate"`: only models of `opal_config()` with the default preset. Of the vignettes that is
  `io-yft-new-interface.qmd`: its fit should move by about 0.001% (`io_yft` in the study; the vignette itself was not rerun), but with the 0.2.0 engine as
  the default its `opal_setup()` would refuse the model, so the engine has to change first. `quickstart.qmd` and the
  others use the 0.2.0 lists or the legacy preset: no change. Fits with the default preset in the tests would move in the
  digits the study shows.

## Review of b86dcda9 (2026-12-30)

1 texts on saved objects corrected, no default in the key; 2 fecundity follows the setting; 3 sentence on the lower end;
4 test of M by length under the legacy preset; 5 no message at constant M; 6 `summary()` with an unknown preset; 7 nothing.
Head 1c8fdd0a, with `dev` c8b95748 (432) merged.
Whole suite: 190 files, 51,260 checks, 0 failures, 39 skipped; the extended tests pass; `R CMD check`: the same 2 notes;
`"renormalise"` identical to `dev` c8b95748 to the last bit.

Check of 1c8fdd0a: help and ENGINE-SPEC 9.1 say when fecundity does not follow the setting (growth or length-weight changed
since; its own issue). Two tests added, each noticing its own mistake (36 in all). Head fda19068: the 23 test files concerned
pass; the whole suite was not run again (texts and tests only since 1c8fdd0a). The count in the draft is that suite plus the two checks.

## Second review, of fda19068 (2026-12-30)

1 only the default fecundity that `opal_config()` wrote follows the setting: no imports, and as many bins as ages; 2 the plus
group adjustment and k multipliers count as changed growth; 3 the row filter is shared with `.opal_spawning_is_biomass()`
(`.opal_rows_in_use()`), and nothing with a spawning potential; 4 a floor of 1e-30 under the SD, every SD above about 1e-14
exact to the last bit; 6 text "with the values at length of its middle"; 7 both tests; 10 checked in `.opal_engine_check()`.
Not done, as ruled: 5, 8, 9. 11 more mistakes on purpose (47 in all), each noticed. Head 0fc571fe. "renormalise" identical
to `dev` c8b95748 to the last bit; `R CMD check`: the same 2 notes. Whole suite: 190 files, 51,294 checks,
0 failures, 39 skipped; the extended tests pass.

`dev` 4310f807 (#377) merged: head ad202c61. One conflict, in ENGINE-SPEC's list of decisions; both texts kept. Whole suite: 196
files, 51,672 checks, 0 failures, 39 skipped; `R CMD check`: the same 2 notes; "renormalise" as before to the last bit.

`dev` a04317d4 (#427) merged: head 3d7396dc, on `tmp-304-length-grid-tails` and `304-length-grid-tails`. One conflict, in the
catalogue of CONFIG-SPEC; rows of both sides kept. Whole suite: 197 files, 52,642 checks, 0 failures, 39 skipped; extended tests
of 8 files pass; `R CMD check`: the same 2 notes; "renormalise" identical to a04317d4 to the last bit. The 88 targeted edits of
#427's fuzz test were also tried with "accumulate" on three models: a classed error or a model that runs, each time.
No test file of this change takes over 8 s.
