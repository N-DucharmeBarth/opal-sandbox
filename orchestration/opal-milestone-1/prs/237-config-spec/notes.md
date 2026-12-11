# 237-config-spec: worker notes

* Issue: #237 (W0), milestone "Configuration contract and stage 1a".
* Fork branch `237-config-spec`; base `upstream/dev` = `34e7515`; head
  `1bf604c` (review applied; first version `bad2a9d`). Files: `dev/CONFIG-SPEC.md` (new), `.Rbuildignore` (one line).
  `dev/DESIGN.md` untouched (orchestrator: the decisions PR
  `233-design-decisions` owns it; pointer suggested in `pr-draft.md`).

## What was checked

* Field coverage: a script (R 4.6.2, opal 0.2.0 at `34e7515` installed by
  `shared/setup/install-r-opal.sh`) listed every field of the data list,
  parameter list, map and `cpue_data` columns of `opal_baseline`
  (bundled data/parameters/map), `opakapaka` (`opaka_quickstart_inputs()`),
  `wcpo_bet` (`get_data(include_parameters = TRUE)` + `get_map()`) and
  `io_yft` (bundled), and checked each is named in spec sections 8.2-8.3.
  None missing. Model columns (B O W Y) in the spec match presence.
* Recompute path: long counts rebuilt as `obs_in * n * var_adjust`, then
  `prep_lf_data()`/`prep_wf_data()`, compared with `all.equal()`.
  Opakapaka identical; `opal_baseline` obs fields ~1.4e-6-2.6e-6 relative
  (older prep); integer DM fields (`*_obs_ints`, `lf_n_int*`) differ by 1 in
  a few samples in `opal_baseline` and `io_yft` (rounding boundary). Listed
  in spec 8.5. Bit-exact recomputation is impossible, hence the record.
* Integer codes found in 0.2.0: `sel_type_f`, `sel_basis_f`,
  `catch_units_f`, `cpue_data$units`, `cpue_switch`, `lf_switch`,
  `wf_switch`, `removal_switch_f`, `get_bias_adj_vector(do_rec_bias_ramp)`.
  `growth_model`, `growth_sd_model`, prior types and tails are already
  strings.
* Markdown tables: column counts consistent (script).
* Against DESIGN.md §2 (principles 1, 3), §6 (invariants 8-10), §7.

## Decisions (agreed with the orchestrator / project lead)

* Legacy record `cfg$legacy` (internal, temporary) for identity; a second
  recompute-path test with `all.equal()` and listed exceptions.
* Fishery-term units in tables (project lead), engine conversion table 5.12;
  after the review, bounds and prior parameters are in table units too
  (DQ1), and selectivity stays in engine slots in 1a.
* Default catch method follows the engine: `harvest_rate` in 1a, Pope at
  stage 6, continuous at stage 10 (project lead); section 5.13.
* Continuous-F catch weight-at-age: mid-step biology, or interval midpoints.
* `f = 1` = step end after ageing, for spawning, settlement, movement.
* `weights()` = `weights.opal_config()` (S3 method of `stats::weights`).
* Mine: `indices.sd_log` stored (CV accepted and converted, message), so
  0.2.0's `se` maps exactly; model length/weight grids as settings (uniform
  in 0.2.0); `settings` table with a list `value` column; catch-spread
  warning threshold `catch_spread_warning = 1/6` of a step (rule asked for
  by #235); IO yellowfin calendar `first_year = 1` (the simulated data have
  no calendar years; #247 may set real ones); 0.2.0 shared map levels kept
  as `parameters.share`, not rewritten as mirrors.

## Review applied (review.md on claude/opal-milestone-1-237-review, 6980bc0)

* B1: record entry `values` (engine-scale parameter list, priors, converted
  data vectors) guarded by a hash of the `parameters` rows, length settings
  and dt; parameter list and map added to the recompute test. Re-ran the R
  checks: with selectivity kept in engine slots, every parameter, prior
  mean and get_bounds() value round-trips bit-for-bit through table units
  for B, O, W, Y; cpue_data rows are grouped by index and time-ordered in
  all four sources (the recompute order). Composition exceptions unchanged.
* Deviation from the review's B1 suggestion: instead of SS3-term
  selectivity with a ~1e-15 exception, selectivity stays in engine slots in
  1a (conversion not elementwise, not injective, bounds and priors not
  convertible); open question 2 in the spec.
* B2: removal_switch_f derived from `use` (all components off -> 1; mixed ->
  keep lists); `columns` keeps only engine-unused values.
* S1-S12, N1-N8, DQ1-DQ5 as suggested: f = 1 boundary order; `quantity`
  column and keying rule in `parameters`; observation timing rows keyed by
  data time; setup_option/setting/transform/calendar/phases messages;
  per-component likelihood checks and split edge tolerances;
  opal_from_legacy() choices table (8.2); golden test via
  opal_from_legacy(), preset tested for structure; index parameter meanings
  and n_season wording; one age rule; verb rows; bounds written into the
  table; opal_config(cfg) round trip; calendar.step_in_year;
  dynamic_unfished_spawning_biomass; section 9.6; bounds and priors in table
  units; `phases` table (5.14); `share` vs mirrors; calendar derived; row
  order carries no meaning.
* Open questions resolved: catchability forms "estimated"/"analytic"; keep
  f = 1; legacy f = 1 default for both presets in 1a; double Richards (now
  all selectivity) in engine slots; IO yellowfin year 1.
* Length: §10 (decisions table) moved to the PR draft, §2 slot list,
  appendix evidence column, per-table engine paragraphs and the duplicate
  catch-weight rules removed. Net length about the same (1093 lines): the
  review's additions (8.2 choices, 5.14, new messages) offset the cuts.

## Open questions (spec section 10)

* Default spawning fraction for the new engine (stage 7; candidate 0); both
  presets keep the legacy f = 1 in stage 1a. For DESIGN.md §11.
* Fishery-term selectivity parameterisation for the stage 5 helper.
