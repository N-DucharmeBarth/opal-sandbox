Title: Structure tables and the model length grid (opal_config())

## What this changes

Closes #241 (milestone "Configuration contract and stage 1a").

`opal_config()` now fills the structure tables of `dev/CONFIG-SPEC.md`
(§5.3-5.8, 5.11) and the model length grid (§5.2). The defaults describe
what today's engine runs (§5.13) and are the same for both presets. The
code is in a new file, `R/opal-structure.R`, which `opal_config()` calls
once.

* **Partitions** (§5.3): one partition `"all"` (sex, area, morph and natal
  origin NA) and the group `"all"` holding it.
* **Spawning and settlement** (§5.4, 5.7, 5.8): one pool, `"stock"`, fed by
  every fish (`spawning`: `"all"`, `"stock"`, `"spawning_potential"`, 1).
  Spawning is at the step boundary after ageing: a `timing` row with
  `process = "spawning"`, `fraction = 1`, origin `"default"`, or
  `"preset"` under the legacy preset. Recruits settle at that boundary in
  age class 1 (`recruitment`: `"stock"`, 0, 1, `"all"`, 1, `"per_step"`).
* **Versions and their map** (§5.5, 5.6). Each fleet has a length
  selectivity version named after the fleet (`"logistic"`) and an age
  selectivity version (`"none"`, switched off). Each index has a
  catchability version named after the index (`"estimated"`), and each pool
  a stock-recruit version (`"beverton_holt"`). Each version applies to its
  target at every step: one `version_map` row with `step = NA` and group
  `"all"`. An index uses its fleet's selectivity. Growth and the other
  biology versions come with `biology()` (#246).
* **Outputs** (§5.11): the six quantities, the first four reported with
  standard errors (opal 0.2.0's four series).
* **Model length grid** (§5.2; the bins decisions of the design note):
  * the settings `length_bin_start`, `length_bin_width`,
    `length_bin_count` and `length_edge_tol` (1e-8 x width);
  * by default derived from the length compositions, with edges converted
    to `length_units` and message `config_default_derived`. The width is
    the largest of the samples' most common bin widths whose bins, in
    every sample, fall on one grid (their phase sets the grid's). The start
    is the grid point at or below the smallest lower edge, and the count
    reaches the largest upper edge. An odd first or last bin shifts
    neither width nor phase.
  * `io_yft_obs` gives 10-205 cm by 5 cm. Its 195-198 and 198-205 cm bins
    are rebinned in setup; they do not set a 1 cm grid.
  * Samples with no common grid (cm and inch, or one width on different
    offsets) get the narrowest width (`config_bins_no_common_width`).
  * `print()` shows the grid ("Length bins: 10-205 cm by 5 (39)").
  * The new argument `opal_config(length_bins = c(start = , width = , count = ))`
    sets the grid instead.
  * Without length compositions no grid is written (#246 derives one from
    growth).
* **`composition_require_aligned`** (FALSE) replaces
  `composition_allow_misaligned`. A sample whose edges are off the grid is
  rebinned by fractional overlap by default; set it to TRUE to make that
  an error.

* **Origin**: each row of these tables carries `origin` ("default", or
  "preset" under the legacy preset; "data" and "user" for other writers),
  as `timing` does.

Internal helpers for `opal_setup()` (#243), tested here:

* `.opal_composition_mapping(cfg, length_weight)`: each sample's bins onto
  the grid. Edges within the tolerance are snapped. A sample on the grid
  sums whole model bins (the identity for the model's own bins); any other
  is rebinned by fractional overlap (`setup_bins_rebinned`: the samples,
  the largest split share and the number of distinct mappings). Edges
  outside the grid, or off it under `composition_require_aligned = TRUE`,
  are `setup_bins`. Weight samples map the converted length grid onto
  their own weight edges. One mapping is built per distinct edge set
  (io_yft_obs: 2 for 1241 samples).
* `.opal_check_structure(cfg)`: references, options, keys, fractions and
  shares of the structure tables (§9.4 ids). In stage 1a every spawning
  pool needs a recruitment row. Rows the engine cannot run yet
  are valid content; rejecting them with their stage (§9.5) stays with #243.
* `.opal_version_lookup(cfg, quantity, target)`: the version at every step
  and partition. Time-invariant, mirror, block, season (io_yft's quarterly
  `llcpue` catchability) and sex-partition patterns are tested as rows.

`dev/CONFIG-SPEC.md`:

* §3.4: data bin edges are finite; plus and minus groups are `tails`.
* §5.2: the grid settings, the default rule and the mapping rule. The
  0.2.0 tape can run non-uniform edges (with the selectivity-scaling
  caveat), but the grid stays uniform in 1a.
* §5.3-5.8 and §5.11: the defaults and the `origin` column; version-map resolution; the io_yft
  season example. The map stays one row per step (verbs expand patterns
  into rows), and an index uses its fleet's selectivity.
* §6.1: `length_bins`.
* §9.2 and §9.4: new ids and texts.
* §10: open question 6 (plus group of the model length grid).
* §11: #241's scope.

`dev/DESIGN.md` §11: the composition-bins question now points to the spec;
new question on the grid's plus group.

New condition ids:

* `config_bins_no_common_width` (M)
* `setup_bins_rebinned` (M)
* `setup_duplicate` (E)
* `setup_version_overlap` (E)
* `setup_bins_grid_short` (M; in the catalogue only, raised by #243/#246,
  which have growth)

Implemented from the spec: `config_default_derived` (the grid),
`setup_bins`, `setup_reference`, `setup_option`, `setup_partition_group`,
`setup_pool_share`, `setup_fraction`, `setup_no_version`,
`setup_timing_missing` (spawning) and `config_argument` (`length_bins`).

No numbers change: the engine, the model contract (v6) and every bundled
fit are untouched.

## Verification

See the worker notes (sandbox
`orchestration/opal-milestone-1/prs/241-structure-tables/notes.md`): full
test suite, `R CMD check`, `pkgdown::check_pkgdown()`.

## NEWS entry

```
* `opal_config()` fills the structure tables with defaults that describe
  this version of the engine: one partition, one spawning pool with
  spawning and settlement at the step boundary, one time-invariant version
  of each fleet's selectivity (length, logistic; age switched off) and of
  each index's catchability, and the reported quantities. Blocks, seasons,
  mirrors and partition-specific versions are rows of `cfg$version_map`
  (#241).
* `opal_config()` sets the model's length bins from the length compositions
  (from the smallest lower edge, at the width the samples' bins share, to
  the largest upper edge), or from the new argument `length_bins`.
  Composition samples whose edges are off the grid are rebinned when the
  model is set up; the setting `composition_require_aligned = TRUE` makes
  that an error (#241).
```

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2FcHLkQT6qQe5NgNYL
