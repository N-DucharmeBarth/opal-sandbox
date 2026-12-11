Part of milestone "Configuration contract and stage 1a" (dev/DESIGN.md §2 principle 3, §5.7, §6 invariant 8; dev/CONFIG-SPEC.md §3).

## Goal

Observations state their units by name (tonnes, kilograms, pounds, individuals, thousands of individuals; centimetres, millimetres, inches), so that a mismatch between the data and the model's biology is converted or reported instead of being silently wrong by a constant factor (e.g. catch in tonnes with a length-weight relationship in kilograms).

Today (`opal_data()`, #238) `units` records only the kind of quantity, `"weight"` or `"numbers"`, and the scale is implied: weight in the units of the length-weight relationship, numbers in the units of recruitment, lengths in cm.

## Scope

* A unit catalogue (internal table, documented, with a print-friendly accessor if useful): name, dimension (mass, count, length), factor to a base unit (kg, individuals, cm). At least `t`, `kg`, `lb` (mass); `n`, `1000s` (count); `cm`, `mm`, `in` (length).
* `opal_data()` accepts these names wherever it accepts units:
  * `catch$units` and `fleets$units`: a mass or count unit;
  * `indices$units`: a mass or count unit (only the dimension matters to the fit, since catchability absorbs the scale; the name is kept for plots and reports);
  * new `compositions$bin_units`: a length unit for length compositions, a mass unit for weight compositions; one per sample.
* `"weight"` and `"numbers"` stay valid and mean "already in the model's units" (no conversion), so every object valid under #238 stays valid and unchanged. Missing `bin_units` keeps today's meaning (cm for lengths, model weight units for weights).
* Checks: dimension matches the column (`data_units`), one unit per fleet / series / sample (existing mixed-units ids, extended), messages in the catalogue's words.
* `dev/CONFIG-SPEC.md`: §3 tables and defaults updated for named units; the model's units are declared once in the configuration (biology units: length, length-weight output mass, recruitment count), with setup converting observations to them and saying so (setup message id reserved in §9.4); §9.1 gains this issue's ids **and the ids #238 added** (listed in #253: e.g. `data_column_type`, `data_missing_value`, `data_comp_sex`, `data_default_units`, `data_index_units_mixed`, `data_index_fleet_mixed`, `data_unknown_argument`, `data_extra_column`, `data_season_range`, `data_time_overlap`), plus the §6.1 signature's `...` and §8.2's "positive entries" of `catch_obs_ysf`.
* Out of scope: the configuration slot and the conversion itself (#239 holds the declared model units with defaults `"cm"`, `"kg"`... as the spec says; #243 converts and reports). Those issues cite the spec text written here.

## Acceptance

* Every #238 test still passes unchanged; objects built from #238-style input are `identical()` before and after.
* Each unit name and each new or extended message has a test; a catch in `t` and one in `kg` for different fleets validate; a length composition in `mm` validates and records `bin_units`.
* Spec changes reviewed together with the code; roxygen docs list the catalogue.

## Dependencies

#238 (merged). Before #240 (parameter tables declare biology units) and #247 (IO yellowfin tables should carry named units).

## Design note

Principle 3 (fishery-term names, messages for every conversion); invariant 8 (observations as recorded, in their own units, no model scaling in the data). Additive: widening the accepted values keeps every #238 object valid (no contract bump). §7: no assumed unit for any partition or fleet.
