Title: opal_data(): observation tables in calendar time

## What this changes

Closes #238 (milestone "Configuration contract and stage 1a").

Adds `opal_data()`, the first function of the stage 1a interface
(`dev/CONFIG-SPEC.md` section 3, messages 9.1). It builds and checks the
`fleets`, `catch`, `indices`, `compositions` and `seasons` tables in calendar
time, with no model indices (DESIGN.md invariant 8):

* time is `year` plus `month`, or `season` with a season-to-month table
  (default: equal seasons from January, with a message), or neither for
  annual data;
* length and weight compositions in long form, each sample on its own bins
  (generalised size compositions); bins must be contiguous and increasing
  within a sample; samples with no fish are dropped with a message;
* indices take `sd_log` or `cv` (converted, with a message);
* defaults: fleets from the tables in order of first appearance, fleet type
  from whether it has catch, catch units from `catch` or `fleets`, else
  `"weight"` with a message;
* `print()` and `summary()` (per-fleet and per-index tables);
* every message of the specification's catalogue (9.1) is raised as a
  classed condition `opal_<id>` (e.g. `opal_data_unknown_fleet`), with
  shared helpers in `R/conditions.R` for the later stage 1a PRs.

Additions to the catalogue (to be added to `dev/CONFIG-SPEC.md` 9.1 in a
later docs change): `data_column_type` (E: a table that is not a data frame,
or a column of the wrong kind), `data_missing_value` (E: NA or empty name in
a column that allows none), `data_comp_sex` (E: sex not "female", "male" or
NA), `data_default_units` (M: catch units defaulted to "weight"),
`data_index_mixed` (E: one index series with two units or two fleets) and
`data_unknown_argument` (E: an unnamed or unknown argument).

New pkgdown reference section "Observation data". No engine change, no
contract bump; nothing reads an `opal_data` object yet (`opal_config()` is
#239).

## Numerical impact

New functions only; no existing code path changes.

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [x] `devtools::check()` passes locally (no new NOTEs or WARNINGs)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (none)
- [x] Roxygen documentation regenerated if signatures changed

Tests: one test per catalogue message (plus the six additions); the
observations of `opal_baseline`, `wcpo_bet` (with `wcpo_bet_lf`,
`wcpo_bet_wf`), `io_yft` and the Opakapaka quickstart inputs build valid
`opal_data` objects with the same catch totals per fleet, index rows and
composition samples (a test helper; the full round trip is #242).

## NEWS entry

- `opal_data()` builds and checks observation data in calendar time: catch,
  abundance indices, length and weight compositions (each sample on its own
  bins) and the fleets that collected them, dated by year plus month or
  season, or by year alone. Problems are reported in the terms of the
  tables, as conditions classed by message id. `print()` and `summary()`
  describe the data. First function of the stage 1a configuration interface
  (`dev/CONFIG-SPEC.md`) (#238).

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HtPGgLTWzS4eehUuv
