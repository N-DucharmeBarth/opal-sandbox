Part of milestone "Configuration contract and stage 1a" (dev/DESIGN.md §5.7, §6 invariant 8, §8.1 stage 1a).

## Goal

The IO yellowfin observations shipped as calendar-time long tables, so that a model can be built from data with the new interface (#{{W9}}). Today opal ships them only as the model-indexed list `io_yft_data`.

## Scope

* A `data-raw/` script that writes the catch, index and composition tables (and the fleets table) of the IO yellowfin case from the SS3 data files of the simulated case study (source: opal-sandbox `case-studies/io-yft/`), in the `opal_data()` layout (#{{W1}}): year, month or season with a season-to-month table, value, units, CV, bins.
* Package data (e.g. `io_yft_obs`), documented with its source and units.
* No SS3 reader in the package (converters are stage 4); the script is a one-off data preparation.

## Acceptance

* `opal_data(io_yft_obs)` validates without messages other than documented defaults.
* Through `opal_from_legacy()`/the adapter (#{{W5}}) and the legacy configuration, the observations reproduce `io_yft_data`'s observation arrays exactly (catch, CPUE, compositions).

## Dependencies

#{{W1}}

## Design note

Invariant 8 (data are observations in calendar time). Keeps converters out of 1a (§8.1 stage 4).
