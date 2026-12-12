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
