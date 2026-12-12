# #239 calendar and opal_config(): worker brief (wave 2 orchestrator, 2026-12-11)

Issue draft: `../../issue-draft-07-calendar-config.md`. Spec: opal `dev/CONFIG-SPEC.md`
(§3.5, §4, §5.1-5.2, §5.13, §9). DESIGN.md §5-7 (and §11's year-end seasons
question, which the decisions below answer). Base: upstream `dev` 1295532.

## Scope (from the issue, with wave 1 carry-overs)
* Calendar table (spec §5.1) derived from `first_year`, `last_year`, `dt`,
  `year_start_month`; `opal_config()` constructor and class, `print()`,
  validator; slots for every spec table, filled with defaults where the data
  determine them (the tables themselves are #240/#241: leave them as
  documented empty/placeholder slots).
* Settings (spec §5.2) including the global model units from #255:
  `length_units` "cm", `mass_units` "kg", `count_units` "1000s" (named units
  only; helpers `.opal_unit_to_biomass()`, `.opal_biomass_unit_name()` exist).
* `catch_method` "harvest_rate" / "pope" / "continuous"; only harvest_rate runs
  on today's engine (message naming the stage, spec §9.5).
* Data-row timing (spec §4): each row's calendar time, model year, step and
  fraction, with the rules below; a timing table as the spec describes.
* Fleets left with no data (e.g. after empty composition samples are
  dropped): keep the fleet, give a classed message (new id, e.g.
  `config_fleet_no_data`).
* Align `plot.opal_data()` (R/plot-opal-data.R; provisional December rule:
  December as month 0 of the row's year, one circular run; the catch plot sums
  by the row's year) with the rule below, through one shared helper.

## User decisions (2026-12-11)
1. A season whose months cross the year end is named by the calendar year it
   ends in: "year Y, season = Dec-Feb" is December Y-1 to February Y. Its
   midpoint is computed on the unwrapped months (December as month 0): mid
   January of Y.
2. A season must group consecutive months (circularly, so Dec-Jan-Feb is
   consecutive). Otherwise an error in `opal_data()` (new classed id, e.g.
   `data_seasons_noncontiguous`; this changes #238's validation, add it to
   spec §3.5 and §9.1). The default equal seasons are consecutive already.
3. Rows whose months span a step or model-year boundary (seasons not aligned
   with steps, or `year_start_month` cutting through a season or year):
   * catch is split across the steps by month share (months of the row inside
     the step / months of the row), message `config_catch_split`, shares
     editable per fleet and step (spec §4.3 generalised: annual catch with a
     quarterly dt is the special case 1/4 each);
   * each part's catch fraction is the midpoint of the row's months inside
     that step (DJF 300 t, quarterly from January: 100 t in Q4 of Y-1 at
     f = 0.833; 200 t in Q1 of Y at f = 1/3); parts from several rows of one
     fleet and step combine into one pulse at the catch-weighted mean
     (spec §4.3 "finer");
   * indices and compositions are not split: the step containing the row's
     midpoint, at its exact fraction.
   On today's engine fractions other than the legacy ones give the existing
   stage message (`stage_catch_timing` / `stage_observation_timing`).
4. (#247, for information) IO yellowfin observations get calendar years
   1952-2015.

Write these rules into CONFIG-SPEC (§3.5, §4.1-4.3, §9.1 ids) in the same PR,
and replace DESIGN.md §11's year-end seasons open question with a pointer to
the spec rule (one-line edit), or say in your notes why not.

## Acceptance (issue)
Calendar tests for annual, seasonal and quarterly `dt` on the bundled data;
a configuration object round-trips through `opal_config()` unchanged; tests
for decisions 1-3 (DJF midpoint and year, non-consecutive season error,
split shares and fractions, index at midpoint step); docs with an example.
