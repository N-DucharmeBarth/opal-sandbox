# #241 structure tables: worker notes

* Fork branch `241-structure-tables`, head `a55e508`, base upstream `dev`
  `64f8e09` (one commit).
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
