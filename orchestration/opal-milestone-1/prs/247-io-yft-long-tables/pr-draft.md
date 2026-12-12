## Summary

Closes #247. Adds `io_yft_obs`, the observations behind `io_yft_data` as the calendar-time long tables of `opal_data()` (CONFIG-SPEC §3), with the `data-raw/` script that makes them.

* `data-raw/generate-io-yft-obs.R` (base R; no SS3 reader in the package) reads `data-raw/io-yft-ss3-data.ss`, the observed-data part of the case study's `data.ss_new` (203 KB), and writes `data/io_yft_obs.rda`.
* Calendar: SS3 step k (1-256) is year 1952 + (k-1) %/% 4, quarter (k-1) %% 4 + 1 stored as `season`, with an explicit four-season table (so no default message).
* Fleets: 16 SS3 fisheries plus survey `llcpue`. Catch in `"1000s"` (SS3 numbers); one index series `llcpue` (units `"numbers"`, `sd_log` = SS3's SE of log); 1114 fishery length samples and the index's 127 generalised size samples, `bin_units = "cm"`, `count` = proportion x SS3 sample size.
* Documented in `R/data-io-yft.R` (source, units, calendar); listed in `_pkgdown.yml`.
* `tests/testthat/test-io-yft-obs.R`: `opal_data(io_yft_obs)` is silent and unchanged; the tables mapped back to steps reproduce `io_yft_data`'s `catch_obs_ysf`, `cpue_data` (by quarter), `lf_obs_in`/`lf_n` and `io_yft_reference`'s size compositions.

## NEWS entry (for the release-prep PR)

- 2026/12/12: New package data `io_yft_obs`: the simulated Indian Ocean yellowfin observations (catch, longline index, length and size compositions) as `opal_data()` long tables in calendar time, 1952-2015, with `bin_units` and named catch units (#247).

## Verification

Full `devtools::test()` (no failures), `R CMD check` (no errors or warnings; 2 pre-existing NOTEs), `plot(io_yft_obs)` types checked. `pkgdown::check_pkgdown()` could not run here (R package `quarto` missing); the reference index entry was checked by hand.
