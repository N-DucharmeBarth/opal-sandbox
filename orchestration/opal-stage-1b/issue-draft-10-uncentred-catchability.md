Part of milestone "Stage 1b: new engine" (dev/CONFIG-SPEC.md §5.12 "Catchability unit", reservation D5 narrowed; #285, PR #291).

## Goal

The stored catchability can be the uncentred q (the index's prediction is q times its vulnerable biomass or numbers), as CONFIG-SPEC §5.12 reserves for stage 1b, with a `config_format` bump and a migration (#{{B2}}).

## Scope

* Setting `catchability_unit`, `"centred"` (0.2.0) or `"uncentred"`; the stored q, its bounds and prior parameters are in that unit. Legacy preset `"centred"`, default preset `"uncentred"`.
* Engine: index predictions centred or not by that setting (resolved in R).
* `config_format` 2. Migration of a format 1 configuration: legacy preset -> `"centred"`, q unchanged; default preset with every catchability row estimated and used by one index -> converted at its start values (`log q = log_cpue_q - centre`, bounds and prior parameters shifted with it) to `"uncentred"`, with a message; a fixed q, or a q shared by several indices -> stays `"centred"` with a message saying how to switch and that switching changes the model. This is a q-specific migration inside 1b; CONFIG-SPEC §5.2's stage 4 migration sentence is reworded.
* Start rule where start values cannot be evaluated (CONFIG-SPEC §5.12): `q = exp(mean(log index)) / V`, V the unfished equilibrium vulnerable quantity at the start values; bounds 0.001 to 10 times the start; q = 1 with a message without B0 or per-recruit quantities. `opal_config()`'s data-driven q start (#246) uses it under `"uncentred"`.
* `opal_catchability(fit)` reads q directly under `"uncentred"`; keeps the centred route otherwise and for v6 objects.
* Messages and spec rows (CONFIG-SPEC §9); #243's `setup_catchability_centred` message reworded.
* Regenerate vignette and article caches that show q or default-preset fits (#248's IO yellowfin vignette; #246's recorded default-preset objectives).

## Acceptance

* Legacy configuration migrated from format 1: identical engine inputs (golden).
* Default preset, estimated unshared q: format 1 and migrated format 2 give the same objective at the start values (tolerance stated) and the same MLE fit; fixed and shared q: not converted, message tested.
* Start rule on the bundled models: start within a factor of 3 of the fitted q (or the PR states the factor reached and why).
* Default priors on q (#246) written in the uncentred unit.

## Dependencies

#{{E4}} for the engine and migration; #{{E5}} for the fit-level acceptance. #{{B2}}.

## Design note

Invariant 5 (`config_format` bump, migration with a message, never silent); invariant 9 (string setting); principle 3. Analytic (profiled) q is not in 1b: catchability through the helper, stage 8.
