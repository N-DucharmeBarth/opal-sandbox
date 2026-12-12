# #247 IO yellowfin long tables: worker brief (wave 2 orchestrator, 2026-12-11)

Issue draft: `../../issue-draft-16-io-yft-long-tables.md`. Spec: opal
`dev/CONFIG-SPEC.md` §3 (data tables), §8 (legacy record, `io_yft` row).
Base: upstream `dev` 1295532 (has `opal_data()`, `opal_units()`, named units,
`plot.opal_data()`).

## Scope
* `data-raw/` script writing `io_yft_obs` (an `opal_data` object or its
  tables, as you judge best against the spec; say which in your early message)
  from the case study's SS3 files: sandbox
  `case-studies/io-yft/model-files/ss3/xx-io-yft-sim-iattc-sample-tree-4/`
  (`data.ss_new`; 256 quarterly "years", 16 fleets, one survey). Copy the
  inputs the script needs into opal's `data-raw/` (small text files) or read
  them from a documented path; no SS3 reader in the package (r4ss in
  data-raw only if already used there).
* Calendar (user decision, 2026-12-11): years 1952-2015. SS3 step k
  (1-256) is year 1952 + (k-1) %/% 4, quarter (k-1) %% 4 + 1, written as
  `season` with the default four equal seasons from January (or an explicit
  season table; say which).
* Named units (#255): catch in the units the SS3 data have (t or 1000s per
  fleet), `bin_units` "cm" on length compositions, index units as the
  survey's.
* Package data documented (source, units, calendar), `plot(io_yft_obs)`
  works and looks right (PNGs to your sandbox branch's notes folder).

## Acceptance
* `opal_data(io_yft_obs)` validates with only documented default messages.
* The adapter (#242) does not exist yet, so instead: a test (or a data-raw
  check, say which) that maps the long tables back to step indices and
  reproduces `io_yft_data`'s catch, CPUE and composition arrays exactly.
* Note any difference between the SS3 files and `io_yft_data` (e.g. 268 vs
  256 steps) in your notes rather than forcing a match.

Independent of #239 (running in parallel): do not touch the calendar,
`opal_config()` or R/plot-opal-data.R.
