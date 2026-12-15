Part of milestone "Stage 1b: new engine" (dev/CONFIG-SPEC.md §5.12 "Catchability unit", reservation D5 narrowed; #285, PR #291).

## Goal

The stored catchability becomes the uncentred q (the index's prediction is q times its vulnerable biomass or numbers), as CONFIG-SPEC §5.12 reserves for stage 1b, with a `config_format` bump and a migration.

## Scope

* Engine: index predictions without centring, except under the legacy centring setting (#{{B2}}; name proposed `index_centring`, legacy `TRUE`, default `FALSE`).
* `config_format` 2. Reading or setting up a format 1 configuration converts each estimated catchability row at its start values (`log q = log_cpue_q - centre`) and its bounds and prior parameters, with a message; fixed and shared q rows are converted the same way and named in the message.
* Start rule where start values cannot be evaluated (CONFIG-SPEC §5.12): `q = exp(mean(log index)) / V`, V the unfished equilibrium vulnerable quantity at the start values; bounds 0.001 to 10 times the start; q = 1 with a message without B0 or per-recruit quantities. `opal_config()`'s data-driven q start (#246) uses it.
* `opal_catchability(fit)` reads q directly on new-engine objects; keeps the centred route for v6 objects.
* Messages and spec rows (CONFIG-SPEC §9) for the migration and the setting; the #243 message about fixed or shared q in the centred unit is retired.

## Acceptance

* A format 1 configuration and its migrated format 2 give the same objective at the start values (tolerance stated), and the same MLE fit.
* Legacy preset unchanged (golden test).
* Start rule tested on the bundled models: within a factor of the fitted q stated in the PR.
* Default priors on q (#246) are written in the uncentred unit.

## Dependencies

#{{E4}}, #{{B2}}.

## Design note

Invariant 5 (`config_format` bump, migration with a message, never silent); principle 3. Analytic (profiled) q is not in 1b: catchability through the helper, stage 8.
