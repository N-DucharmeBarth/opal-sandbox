# #255 (PR #258): fixes from the user's Gemini review (2026-12-11)

The review ran on 5d6f9d8 (before the rebase and the plot commit 7b02542).
The orchestrator checked each finding. Make these changes on
`255-named-units` (PR #258 updates itself).

## Fix

1. **`.opal_unit_convert()` arguments.** Check that `from` and `to` are single
   character unit names (internal error otherwise; factors converted with
   `as.character()` first). Test the vector, empty and factor cases. Check the
   7b02542 plot code calls it with single names (it loops over unique units).
2. **Index units: check before filling.** In `.opal_data_indices()` run
   `.opal_data_check_units()` before `.opal_data_index_units()`, so a wrong
   unit on row 1 is reported on row 1 only (as for catch). Test.
3. **Spec §5.12 parameter table.** Replace the hard-coded cm/kg with
   `length_units` / `mass_units` (lengths, growth sd, weight, length-weight
   `W = a L^b, L in length_units, W in mass_units`), and say B0 is in
   `mass_units x count_units` when spawning output is mature biomass.
4. **`opal_units()` docs.** `base` is `NA` for "weight" and "numbers";
   `opal_units("mass")` includes "weight" (and "count" includes "numbers"),
   which are not valid as bin units or as model unit settings; say so.
5. **summary() test.** Add a fleet without compositions to the bin_units
   summary test and assert `NA` for it (kills the surviving mutant).
6. **Wording.** Add age compositions to the planned tables in spec §3.6 and
   the `opal_data()` docs; title spec §9.1 "`opal_data()` and `opal_units()`".
7. **Compound catch units (design question 1).** In spec §5.12 state the rule
   for converting catch in a mass unit to the model's biomass unit
   (`mass_units x count_units`): one ratio
   `factor(unit) / (factor(mass_units) * factor(count_units))`, applied once
   (divide by the reciprocal when it is whole), returning the value unchanged
   when the ratio is 1 (so catch in t under the defaults is identical), and
   how `setup_units_converted` names the target (e.g. "t" when the product is
   1000 kg, else "<mass_units> x <count_units>"). If a small internal helper
   shared by `.opal_unit_convert()` and this rule is cheap, add it with a
   test of the ratio-1 identity; otherwise leave the code to #243 and say so
   in the spec. Also state in §5.2 that `length_units`, `mass_units` and
   `count_units` are global settings that take named units only (not
   "weight"/"numbers").

## No change (follow-ups in notes)

* Units per area or partition: catch units per fleet hold while fleets are
  per area; revisit if a fleet ever spans areas.
* Planned tables: tag counts are individual fish ("n"), not `count_units`;
  CAAL lengths use length units; covariates stay outside `opal_units()`.
