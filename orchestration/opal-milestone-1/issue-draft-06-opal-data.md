Part of milestone "Configuration contract and stage 1a" (dev/DESIGN.md §5.7, §8.1 stage 1a).

## Goal

`opal_data()`: build and validate the observation tables in calendar time, with no model indices.

## Scope

* Constructor, validation, `print()` and `summary()` for an `opal_data` object holding the catch, indices, compositions and fleets tables as specified in `dev/CONFIG-SPEC.md` (#{{W0}}).
* Year plus month, or season with a season-to-month table, or NA for annual (per #{{D3}}).
* Length and weight compositions, including generalised size compositions on their own bins.
* Validation messages in the user's terms (unknown fleet, duplicated rows, negative catch, bins that do not tile, CV <= 0, ...), each from the specification's catalogue.

## Acceptance

* Every validation message is triggered by a test.
* The observations of every bundled model can be expressed as an `opal_data` object (full round trip is tested in the legacy preset issue, #{{W5}}).
* Roxygen docs with a runnable example; pkgdown reference index updated.

## Dependencies

#{{W0}}

## Design note

Invariant 8 (data in calendar time, no model indices); §7 (no assumed dt or season count; room for the reserved tables of #{{D2}}). New exported functions follow principle 3 (defaults, fishery-term names, messages, examples).
