# #240 parameters and likelihood tables: worker brief (wave 2 orchestrator, 2026-12-12)

Start when #239 (`opal_config()`) has merged. Issue draft:
`../../issue-draft-08-parameters-likelihood-tables.md`. Spec: opal
`dev/CONFIG-SPEC.md` §5.9 `parameters`, §5.10 `likelihood`, §5.12 units,
§5.14 `phases`, §6 (rows each verb writes), §8.3 (field-by-field map to
0.2.0 lists), §9.2-9.4. DESIGN.md §5-7, §9 (weights and lambdas).

## Scope
* Fill the zero-row `parameters`, `likelihood` and `phases` slots that #239
  creates in `opal_config()`: defaults from the data and the spec, in their
  own file(s) (e.g. `R/config-parameters.R`, `R/config-likelihood.R`), with
  one call each from `opal_config()`, so #241 (in parallel) touches
  `opal_config()` only on its own lines.
* Rows addressable by partition group (D1) so sex/area parameters need no
  layout change; engine-scale vs fishery-term units as §5.12 says.
* Every value 0.2.0's parameter list, map, bounds, priors, phases and lambdas
  express must be representable (the adapter, #242, checks it later): test
  that the tables built for each bundled model can hold those values
  (§8.3), without writing the adapter.

## Carry-overs
* Model units are global settings (#255/#239); the conversion helpers
  `.opal_unit_to_biomass()`, `.opal_biomass_unit_name()` exist.
* io_yft's quarterly q (four series in `io_yft_data`) is one data series
  `llcpue` (#247) with q varying by season: `parameters` must be able to
  express that (as version rows, with #241's `versions`/`version_map`).
* Classed conditions `opal_<id>` in `R/conditions.R`; new ids into spec §9.

## Acceptance
As the issue draft; tests 0 failures, `R CMD check` as dev, pkgdown clean;
NEWS entry in `pr-draft.md`.
