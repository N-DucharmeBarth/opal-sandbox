Part of milestone "Configuration contract and stage 1a" (dev/DESIGN.md §5.7, §8.1 stage 1a).

## Goal

The calendar and the configuration object: `opal_config(data, dt, catch_method, ...)` returns one object holding all configuration tables, created with defaults from the data.

## Scope

* Calendar table (one row per step: step, year, season, dt) built from the data's time range and `dt`.
* `opal_config()` constructor and class, `print()`, and a validator for the object's structure; slots for every table of the specification (#{{W0}}), filled with defaults where the data determine them (tables themselves in #{{W3}}, #{{W4}}).
* `catch_method` accepts `"harvest_rate"`, `"pope"` and `"continuous"`; only `"harvest_rate"` runs on today's engine (setup message names the stage for the others, see #{{D4}}).

## Acceptance

* Calendar tests for annual, seasonal and quarterly `dt` on the bundled data; one configuration object round-trips through `opal_config()` unchanged.
* Docs with an example.

## Dependencies

#{{W1}}

## Design note

§7 (time): dt is a setting, not 1; no assumed season count. Principle 1: the object is the tables, nothing hidden.
