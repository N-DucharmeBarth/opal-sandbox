# #241 structure tables: worker brief (wave 2 orchestrator, 2026-12-12)

Start when #239 (`opal_config()`) has merged and the bins design note
(`../../prototypes/bins-mapping/`) has the user's decision. Issue draft:
`../../issue-draft-09-structure-tables.md`. Spec: opal `dev/CONFIG-SPEC.md`
§4.4-4.6, §5.3-5.8 (`partitions`, `timing`, `versions`, `version_map`,
`recruitment`, `spawning`), §5.13, §8.3, §9. DESIGN.md §5.4, §5.5, §5-7.

## Scope
* Fill the zero-row structure slots #239 creates (spawning/settlement rows of
  `timing`, `partitions`, `partition_groups`, `versions`, `version_map`,
  `recruitment`, `spawning`) with defaults that describe today's engine
  (spec §5.13: catch and observations f = 0 in 1a, spawning and settlement
  f = 1), in own file(s) with one call each from `opal_config()` (#240 runs in
  parallel on the parameters/likelihood slots).
* `version_map` expresses time-invariant, mirror, block, season and
  partition patterns as rows (tested as table content even where the engine
  cannot run them), so stage 5 adds no columns. Season pattern example:
  io_yft's quarterly q (one `llcpue` series, #247).
* Model length/weight bins and the mapping of data composition bins onto
  them, as the user decides from the bins design note (settings #239 left
  out: bin settings and edge tolerances).

## Carry-overs
* #239's timing rules (season midpoints, year-crossing seasons, split shares)
  and its `timing` catch/observation rows are given; do not change them.
* Selectivity keeps a length and an age component; versions plus a map, no
  bespoke time-varying arrays.

## Acceptance
As the issue draft; tests 0 failures, `R CMD check` as dev, pkgdown clean;
NEWS entry in `pr-draft.md`.

## Bins decisions (user, 2026-12-12; design note `../../prototypes/bins-mapping/report.md`)
All six recommendations accepted, with these refinements:
1. Model length bins are global settings rows `length_bin_start`,
   `length_bin_width`, `length_bin_count`. The default comes from the data
   (smallest lower edge; the largest width every sample edge falls on;
   enough bins to reach the largest upper edge; without length compositions
   from growth), with message `config_default_derived`. **The user can set
   their own grid** (an `opal_config()` argument and the settings rows; a
   user grid replaces the default and is then checked against the data by
   rule 2). Check whether the 0.2.0 engine can run a non-uniform grid
   (explicit edges); say what you find in your early message (with your
   proposed default: uniform only in 1a, explicit edges as a later table).
2. Sample edges must fall on the model grid (`setup_bins` error);
   fractional overlap only with `composition_allow_misaligned = TRUE`.
3. `min_size`/`max_size` (likelihood table, sizes not bin numbers) pool every
   sample of the fleet.
4. Data bin edges stay finite; plus-group behaviour is the likelihood's
   `tails`.
5. Weight compositions map model length bins straight onto each sample's
   weight edges; `weight_bin_*` settings only for the legacy preset.
6. Samples sharing no common bin width: message plus `setup_bins` error until
   the user sets the grid.
Plus group of the model length grid: 0.2.0 renormalises length-at-age over
the grid (no plus group). Add it as an open question in spec §10 and
DESIGN.md §11 (numerical change, revisit at a later stage, 1b or later) and
the `setup_bins_grid_short` message (grid top below the largest fish) to the
spec catalogue; do not change the numerics.
