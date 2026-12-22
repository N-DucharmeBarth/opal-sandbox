# #241 structure tables: worker notes

* Fork branch `241-structure-tables`, head `3d161d7` (PR #268; six
  commits: `3d161d7` the Gemini fixes, `ca1e83d` the Copilot fixes, and
  before them four: `3faefea`
  main, `0b47c5e` review fixes, `f18fcaa` origin column, `11f3303` muffled
  test messages), base upstream `dev` `0d4fc8a` (#240 merged as PR #264).
  Earlier heads: `a55e508` (on `64f8e09`), then `4901acc` stacked on #240's
  `8f95028`.
* Brief: `brief.md`. The early design message (7 points) was accepted in
  full by the orchestrator: a uniform grid only in 1a, and `"logistic"` as
  the default length selectivity form.

## Files

| File | Change |
| --- | --- |
| `R/opal-structure.R` (new) | `.opal_structure_tables()` (the one call from `opal_config()`): partitions, groups, spawning timing row, versions, version_map, recruitment, spawning, outputs, length-grid settings. `.opal_length_grid()` / `.opal_length_grid_default()`, `.opal_length_bins_argument()`. For #243: `.opal_composition_mapping()`, `.opal_check_structure()`, `.opal_version_lookup()`. Option lists `.opal_quantities`, `.opal_structure_options`. |
| `R/opal-config.R` (shared) | header comment; `.opal_settings_spec`: `composition_require_aligned` replaces `composition_allow_misaligned`; the default value; argument `length_bins = NULL` and its roxygen; the one call (`structure_tables <- .opal_structure_tables(...)`), settings appended and put in spec order, spawning row appended to `timing`, tables put in place; roxygen "Structure" and "Length bins" paragraphs. |
| `tests/testthat/test-opal-structure.R` (new) | defaults; all four bundled data sets; the grid (io_yft_obs 10-205 by 5; 2 cm with 10 cm samples; mm; cm+inch); `length_bins`; rebinning, strict, relabelled identity; snapping, shared mappings, weight samples; version_map patterns; every check message. |
| `tests/testthat/test-opal-config.R` | the zero-row table list is now parameters, likelihood and phases; four timing expectations ignore the spawning row. |
| `dev/CONFIG-SPEC.md` | §3.4, §5.2, §5.3-5.8, §5.11, §6.1, §9.2, §9.4, §10 (question 5), §11. |
| `dev/DESIGN.md` | §11: the bins question points to the spec; new question on the grid's plus group. |
| `man/opal_config.Rd` | roxygen output. |

## Decisions and defaults

* The engine can run non-uniform grids. `opal_model()` reads only
  `len_lower/len_upper/len_mid`, and `get_pla()` takes any edges. The
  uniform grid is built in data prep only, and length selectivity is scaled
  by the mean and SD of `len_mid`. The grid stays uniform in 1a (in the
  spec).
* Default grid width: the largest of the samples' most common widths on
  which every sample's bins of its own most common width fall (the brief's
  "width most sample edges fall on"). If there is none, the narrowest
  width, with `config_bins_no_common_width`.
* No length compositions: no grid rows (the settings stay `write = FALSE`).
  #246 adds the grid from growth. `weight_bin_*` are not written (#242).
* Mapping matrices are observed bins x model bins
  (`rebin_matrix(model_edges, obs_edges)`), as in 0.2.0's `lf_rebin_s`.
* `.opal_composition_mapping()` does not pool tails or apply `tails`:
  that needs #240's likelihood rows, so it goes to #243 on top (spec §5.2
  says so).
* `.opal_check_structure()` requires every versioned quantity in
  `versions` to resolve for all its targets (fleets, indices or pools, or
  NA for population quantities). #246's biology versions therefore need
  `version_map` rows with target NA.
* The spawning `share` check is per group over pools; the recruitment
  check is per pool over its entries.

## Verification (R 4.6.2, this container)

* `devtools::test()`: the first run had one failure, in a new test (the
  number format in `config_bins_no_common_width`). After the fix,
  `test-opal-structure.R` and `test-opal-config.R` pass. The warnings come
  from `test-prep-wf.R` (also on `dev`).
* `R CMD check --no-manual --ignore-vignettes` on the fixed head (it runs
  the full suite, no failures): 0
  errors, 0 warnings, 2 NOTEs (`.renvignore`; `head`/`tail` globals in the
  composition-scheme code), the same as `dev`, and they name no function
  from this branch.
* `pkgdown::check_pkgdown()`: no problems (needs the `quarto` R package:
  `install-from-mirrors.R <renv.lock> quarto`).

## New condition ids

`config_bins_no_common_width` (M), `setup_bins_rebinned` (M),
`setup_duplicate` (E), `setup_version_overlap` (E); `setup_bins_grid_short`
(M) is in the catalogue only.

## Open questions

* #243: wire `.opal_composition_mapping()` (with `min_size`/`max_size`
  pooling and `tails`) and `.opal_check_structure()` into `opal_setup()`,
  and raise `setup_bins_grid_short` once growth is known.
* #246: write the grid from growth when there are no length compositions;
  biology versions need `version_map` rows (target NA).
* #242: the legacy adapter writes 0.2.0's `len_bin_*` from these settings
  and the `weight_bin_*` settings for weight compositions.

## Review fixes (review.md, sandbox branch claude/opal-milestone-1-241-review a7fb3a3)

Commit `cbd3874` on `241-structure-tables` (on top of `a55e508`).

* S1: for each candidate width, the grid's phase comes from the samples'
  modal bins (taken from the first sample whose modal width is a multiple
  of it). The start is the grid point at or below the smallest lower edge,
  or the smallest lower edge if that point would be negative. The fallback
  is the narrowest width on the phase of the first sample with that width.
  `config_bins_no_common_width` has two texts: different widths, or one
  width on different offsets. Tests: the 8-10 minus bin gives a grid from
  5 by 5 with only `ll` rebinned and `ps` the identity; offsets 10/12 give
  the offsets message; and a negative start. Spec §5.2 and the
  `config_default_derived` text were updated.
* N1: a negative or missing share is its own `setup_pool_share` text.
* N2: spawning `timing` rows are keyed on (process, target, step);
  duplicates give `setup_duplicate`.
* N3: `.opal_version_lookup()` checks the map's steps (`setup_reference`).
* N4: `setup_bins_rebinned` says "(first: length bins of ...)".
* N5: one tolerance in the grid search and the setting, 1e-8 x the
  candidate width.
* D1, D3: spec §5.6 says the table stays one row per step and verbs
  (#244) expand patterns to rows, and that an index uses its fleet's
  selectivity (its own curve needs its own fleet).
* D2: a `spawning` pool without a `recruitment` row is `setup_reference`
  in stage 1a (spec §5.7, §9.4), with a test.
* D4: `print()` shows "Length bins: 10-205 cm by 5 (39)" when the grid is
  set, with a test.

Verification: `test-opal-structure.R` and `test-opal-config.R` pass.
`R CMD check --no-manual --ignore-vignettes` (full suite, no failures)
gives 2 NOTEs, the same as `dev`.

## Origin column and stacking on #240 (orchestrator, user decision)

* Commit `a246509`: `origin` (chr, not NA; "data", "default", "preset",
  "user") on `partitions`, `partition_groups`, `versions`, `version_map`,
  `recruitment`, `spawning` and `outputs`. Rows get "default", or
  "preset" under the legacy preset. `.opal_check_structure()` checks the
  names (with `timing`'s) and gives `setup_option`. Spec tables §5.3-5.8
  and §5.11 have the column, plus one paragraph in §5.3. Tested.
* Rebased onto `240-parameters-likelihood` `8f95028`, with the review's
  resolution of the conflicts:
  * `R/opal-config.R`: both header notes; roxygen is #240's "Parameters
    and likelihood" paragraph plus #241's "Structure" and "Length bins"
    paragraphs, with both "no rows" sentences dropped; code is both
    lines; schema is #240's `origin` on parameters/likelihood plus
    #241's.
  * `test-opal-config.R`: the zero-row list is `phases` only.
  * Spec §6.1: both sentences. §10: #240's question 5 (index_creep)
    stays; the plus group is now question 6 (DESIGN §11 cites §10 with
    no number).
  * `man/` re-documented.
* #240's tests print no grid messages. Two #239 tests in
  `test-opal-config.R` did; commit `4901acc` muffles
  `config_default_derived` there (`quiet_grid()`).
* Verification at `4901acc`: full `devtools::test()` with 0 failures;
  `R CMD check --no-manual --ignore-vignettes` gives 2 NOTEs, as on `dev`;
  `pkgdown::check_pkgdown()` found no problems.

## Rebase onto upstream dev after #240 merged

The branch was rebased from `8f95028` onto `upstream/dev` `0d4fc8a` with
no conflicts; it now holds only #241's four commits. Verification at
`11f3303`:
* full `devtools::test()`: 0 failures, 2 skips (benchmark and
  installed-package load, both gated), and no length-grid messages
  printed;
* `R CMD check --no-manual --ignore-vignettes`: 2 NOTEs, as on `dev`;
* `pkgdown::check_pkgdown()`: no problems.

Articles were not rendered, so the intermittent pkgdown CI failure in the
phased-estimation article was not seen locally.

## Copilot review fixes (PR #268; orchestrator accepted all four)

Commit `ca1e83d` on top of `11f3303`. Each fix has a test, and each test
fails on `11f3303` (checked by running the new test against the old
`R/opal-structure.R`).
1. The default grid counts each sample's most common width within 1e-8 x
   width, not after `signif(, 12)`, so rounding noise cannot split a width
   and let tail bins be the mode.
2. The no-common-width fallback takes its phase from the sample the message
   names. For 10 cm bins from 12 and 5 cm bins from 10 the grid starts at
   10, not 7.
3. A spawning `timing` row with a step outside the calendar gives
   `setup_reference`. A pool needs a `step = NA` row or rows for every
   step; otherwise `setup_timing_missing` names the uncovered years.
4. `selectivity_length` and `selectivity_age` per fleet, `catchability` per
   index and `stock_recruit` per pool are required even with no `versions`
   rows (`setup_no_version`). Biology quantities are checked once they have
   versions.

Spec §9.4: the conditions of `setup_no_version` and `setup_timing_missing`
were updated. Verification: `test-opal-structure.R` and
`test-opal-config.R` pass, and `R CMD check` (full suite) gives 2 NOTEs,
as on `dev`.

## Gemini review fixes (PR #268, review of 11f3303; items the orchestrator accepted)

Commit `3d161d7` on top of `ca1e83d`. Every item was reproduced on
`ca1e83d` first: none was already covered by the Copilot fixes. Copilot 1
changed how the mode is counted, but the modal width was still the first
modal bin's raw width, so B2 still applied.

* B1: a phase-derived start within the tolerance of 0 is 0. Test: edges
  0.1, 0.6, 0.8, ... by 0.2 used to start at 0.1; they now start at 0.
* B2: a sample's width is the median of its modal bins, and candidates are
  de-duplicated within 1e-8 x width. Test: a 5 cm sample with one bin off
  by 4e-9 gave the no-common-width fallback; it now gives 5 cm.
* S1: when the grid point below the smallest edge is negative, the grid
  starts at 0 with the same width. The samples are then off phase and
  rebinned, and `config_default_derived` says "from 0 ... would be
  negative". The end reads "to X, the grid point above the largest upper
  edge, Y" when it overshoots, and start and end are compared within the
  tolerance. Spec §9.2 text.
* B3: `.opal_comps_in_calendar()` keeps only composition rows whose time
  falls in a calendar step (as `.opal_config_timing()` does). It feeds both
  the default grid and `.opal_composition_mapping()`.
  `.opal_structure_tables()` now takes `years`, `dt` and
  `year_start_month` (one call from `opal_config()`, which passes them).
* B4:
  1. `global = TRUE` for `length_bin_*`, `weight_bin_*`, the two edge
     tolerances and `composition_require_aligned`.
  2. `.opal_check_settings()`: the three settings of a grid come together;
     start >= 0, width > 0, count >= 1, and 0 <= tolerance < width / 2
     (`setup_setting`). `.opal_grid_edges()` names the missing setting, and
     `print()` shows the grid only when all three are present.
  3. A bin of no width after snapping is `setup_bins`, not a base R error.
* B5: `setup_reference` for NA or "" in `partition_groups$group`,
  `spawning$pool`, `recruitment$pool` or `versions$version`, and for no
  `spawning` rows. `setup_option` for "" in partitions area, morph or
  natal_origin, and for NA in `outputs` adreport or by_partition. (The
  "all" group lookup is now NA-safe.)
* S2: `.opal_check_fraction()` says "[0, 1)" when f = 1 is not allowed.
* S3: new test on `opaka_quickstart_inputs()$data`: 5-90 by 5 (17 bins),
  one identity mapping. Tests for the surviving mutants: modal tie-break,
  versions basis and effect options, version_map quantity option, the
  population target (NA) in `.opal_version_lookup()`, and weight
  `bin_units` conversion (t and kg give one mapping).
* N1: `.opal_enumerate(conjunction = "or")` (R/conditions.R, a
  backward-compatible argument) for option lists; "Settlement of ..." in
  the delay message; "gives target 'x' for growth, a population quantity;
  its target must be NA".
* N2.2: a test checks that `names(.opal_quantities)` equals #240's
  `.opal_versioned_quantities`.
* Not done (orchestrator): N2.1 and the four design questions.

Tests are now one block per item. Run against `ca1e83d`'s R code, every
fix block fails (B1, B2, B3, B4, B5, S2, S3/N1), as do the updated S1 and
"or" expectations in two earlier tests. The mutant, opakapaka and N2.2
tests pass there too; they guard behaviour, not a fix.

Verification at `3d161d7`: full `devtools::test()` 0 failures, with no
grid messages printed; `R CMD check` 2 NOTEs, as on `dev`;
`pkgdown::check_pkgdown()` no problems.
