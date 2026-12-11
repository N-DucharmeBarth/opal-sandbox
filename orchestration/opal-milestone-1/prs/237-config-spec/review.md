# Pre-PR review: 237-config-spec (`dev/CONFIG-SPEC.md`)

* Branch `237-config-spec` (fork), head `bad2a9d`, base `upstream/dev`
  `34e7515`; diff: `dev/CONFIG-SPEC.md` (+1088), `.Rbuildignore` (+1).
* Read: CLAUDE.md, ORCHESTRATION.md §4a, the milestone plan,
  decisions-summary.md, STATUS.md (2026-12-10 entries), issue drafts 01-16,
  DESIGN.md §2 and §5-7 at `233-design-decisions` (5fa0fb7), the worker's
  notes and PR draft.
* Checked against opal source at `34e7515` (`R/dynamics.R`,
  `R/likelihoods.R`, `R/lambdas.R`, `R/parameters.R`, `R/priors.R`,
  `R/selectivity.R`, `R/growth.R`, `R/composition-schemes.R`,
  `R/prep-lf.R`, `R/example-opaka.R`) and, in R 4.6.2 with opal installed
  at `02a0ad2` (no `R/` or `data/` difference from `34e7515`), against the
  four bundled models (section "R checks" below).
* Line numbers are those of `dev/CONFIG-SPEC.md` at `bad2a9d`.

Counts: **2 blocking, 12 should-fix, 8 nits, 5 design questions.**

## Blocking

### B1. Parameter-list identity has no mechanism (5.12 l.501-505, 8.4 l.874-880, 8.5 l.890)

5.12 says logarithms and the selectivity conversion are not bit-exact, "so
`opal_from_legacy()` relies on the legacy record for identity (section
8.4)". The record (8.4) has no entry that holds parameter values: `layout`,
`levels`, `priors`, `columns` and `derived` only. With `init` stored in
table units, the adapter recomputes engine values, and #242's
`identical()` on the parameter list then depends on every conversion
round-tripping bit for bit.

Verified (R, installed package): `convert_ss3_selex_to_rtmb(
convert_rtmb_selex_to_ss3(par_sel))` is not identical for `opal_baseline`
(9 of 90 elements differ, max 8.9e-16) and `io_yft` (32 of 120, max
7.8e-16); identical for `opakapaka`. The log round trips
(`log(exp(x))`, `log(exp(x) / dt * dt)` for `log_k`, `log_init_F_f`) and
`M / dt * dt` happen to be identical for all four models; `A1 * dt / dt`
changes the storage mode (integer to double) in B, W, Y, which `layout`
covers. Also, `convert_ss3_selex_to_rtmb()` (`R/selectivity.R`
l.421-480) is not injective (SS3 `<= -999` start/end logits become `-9`;
logistic slots 3-6 are not carried), so the table cannot hold every engine
value in fishery terms in general, though no bundled model has a non-zero
unused logistic slot.

Failure: #242's key test fails for `opal_baseline` and `io_yft` as
specified; the implementer has to invent the mechanism.

Fix: add a record entry `values` (the source engine-scale parameter list
and converted data vectors) with a hash of the `parameters` columns and
the length-bin settings they came from; used while the hash matches, else
recomputed with `setup_legacy_recomputed`. Add the parameter list to the
recompute test (8.5, `all.equal()`, selectivity listed as a known
~1e-15 exception). Say what the table holds for selectivity slots without
a fishery-term meaning (engine value, `transform = "none"`).

### B2. The record overrides a table edit of `likelihood.use` (8.3 l.850, 8.4 l.879)

`removal_switch_f` is read by the engine (`R/likelihoods.R` l.223, l.368:
compositions of a fleet with `removal_switch_f = 1` are left out of the
likelihood). 8.3 maps it from `likelihood.use` but adds "record keeps
0.2.0 values", and 8.4 lists it under `columns`, "Restore verbatim", with
no hash. A user who imports a model and sets `use = FALSE` for a fleet's
compositions keeps that fleet in the likelihood: the table says one thing,
the engine runs another, silently. Invariant 10 and principle 1 (a table
edit is equivalent to the wrapper; nothing hidden) are broken. Verified
(source); the bundled models' values are listed in "R checks".

Also undefined: `removal_switch_f` drops both composition components of a
fleet, while `use` is per (component, target); the case `use = FALSE` for
length and `TRUE` for weight needs `lf_keep_fisheries`/`wf_keep_fisheries`
instead.

Fix: derive `removal_switch_f` from `use` in the adapter (1 where every
composition component of the fleet with data has `use = FALSE`, else 0;
mixed cases through the keep lists), and keep only engine-unused fields in
`columns`. Rule for the record generally: an entry the engine reads is
either derived from the tables or hash-guarded like `derived`.

## Should-fix

### S1. Order at `f = 1` contradicts itself (§1 l.49-50, 4.4 l.204-218)

Item 4 of 4.4 puts movement at `f = 1` before ageing ("movement at
`f = 1`, then ageing"), while §1 and the paragraph after the list define
`f = 1` as "the step end, after ageing" (also DESIGN.md §5.2). At `f = 1`
the order is also the reverse of items 1-2 (spawning record, then
settlement from it). Failure: #241/#243 and stage 7/11b implement
different orders; a spawning record at `f = 1` is pre- or post-movement
depending on the reader. Fix: state the boundary sequence once: movement
(if any), ageing with the plus group, spawning records at `f = 1`,
settlement at `f = 1`; and say items 1-4 apply within `[0, 1)`. Check
against 0.2.0 (`R/dynamics.R` l.307-315: ageing, then SSB of `y + 1`, then
recruitment into age class 1): consistent with that sequence.

### S2. `parameters` rows are ambiguous for versioned quantities (5.5 l.371, 5.9 l.440-446, 6.2 l.606-610)

* There is no `quantity` column. Both selectivity components use the
  parameter name `selectivity`, and both default their version name to the
  target (fleet) name (l.371), so (`selectivity`, version `"LL1"`) can be
  the length or the age component.
* For versioned quantities, the roles of `target` and `version` are not
  defined: is the default selectivity of fleet `LL1` the row
  (`target = "LL1"`, `version = NA`) or (`target = NA`,
  `version = "LL1"`)? After `mirror()`, whose `target` do the shared rows
  carry? `vary()` writes "parameters rows for new versions (copied from
  the base version)": keyed how?

Failure: #240, #241, #242 and #244 key the same rows differently; the
verb-equals-table-edit test (#244) is then undefined. Fix: add `quantity`
to `parameters` (key: quantity, parameter, version, group, index), and one
rule: rows of a versioned quantity are keyed by `version` with
`target = NA`; `target` is used only for per-target parameters that are
not versioned in 1a (catchability extras, `initial_f`,
`length_comp_theta`) or make them versioned too.

### S3. Observation timing rows cannot be matched to data rows (5.4 l.344-357)

`timing` is keyed by (process, target, step, fraction) and `opal_config()`
writes "one row per observation step". With more than one observation of
an index or a fleet's compositions in a step (a monthly index in a
quarterly model; two composition samples in one step), the table holds
several fractions for one (target, step) and nothing says which data row
each belongs to. Fix: key observation rows by the data row's time
(`year`, `month`/`season` columns in `timing` for `index` and
`composition`), or state the rule (data rows of a target in a step, in
time order, take the fractions in increasing order).

### S4. Direct table edits with unknown option strings have no setup message (9.4)

`verb_option` (9.3) covers verbs, `setup_integer_code` covers integers; a
direct edit such as `cfg$likelihood$distribution[1] <- "multinomal"`, an
unknown `settings.setting`, a `settings.value` of the wrong type, a
`transform` other than the one the engine uses for that parameter in 1a
(5.9 l.448 allows `"none"`/`"log"`, but `log_B0` is always log), or an
edited `calendar` that no longer matches the settings (5.1 l.272) has no
message. Invariant 10 needs direct edits validated as strictly as verbs,
and #243's acceptance ("every documented setup message triggered by a
test") only covers listed messages. Fix: add `setup_option`,
`setup_setting`, `setup_transform`, `setup_calendar` (or fold them into
existing ids with explicit conditions).

### S5. Per-component engine options are per-row in `likelihood` (5.10, 5.2 l.302, 9.4 l.983)

0.2.0 takes one value per composition component for `lf_switch`, the cap
(`lf_cap`, scalar, `R/composition-schemes.R` l.243), `lf_tails`,
`lf_addtocomp` and `lf_edge_tol` (and the `wf_` ones). `likelihood` has
`distribution`, `n_cap`, `tails`, `add_to_comp` per (component, target);
`setup_likelihood`'s condition names only unequal `add_to_comp`.
`composition_edge_tol` is one setting with default "`1e-8 * bin width`",
but 0.2.0's defaults are `1e-8 * len_bin_width` and `1e-8 * wt_bin_width`.
Fix: extend `setup_likelihood`'s condition (unequal `distribution`,
`n_cap`, `tails` or `add_to_comp` within a component on this engine); split
the edge tolerance into `length_edge_tol`/`weight_edge_tol` or make it a
`likelihood` column.

### S6. `opal_from_legacy()` choices #242 needs and the spec leaves open (6.1, 8.1-8.3)

* Names: what fleet, index, pool and version names `opal_from_legacy()`
  writes (0.2.0 lists carry none).
* Catch rows: whether zero entries of `catch_obs_ysf` become rows; how
  `fleets.type` is set for a 0.2.0 fishery with no catch (index fleets:
  by the type default of 3.1 they become surveys with `units = NA`, but
  `catch_units_f` has a value for every fleet; see "R checks").
* Composition counts: `count = obs_in * n * var_adjust` (l.862) holds only
  when no cap was applied (`n = min(sum, cap) / var_adjust`,
  `R/composition-schemes.R` l.255-257); `lf_cap` is not stored in the data
  list, so say that imported counts are the effective counts and `n_cap`
  is NA on import.
* Samples placed at "the step's first month" (l.863): two samples of one
  fleet in one step collide on the `compositions` key (`data_duplicate`);
  no bundled model has them (R checks), so plausible only, but say what
  happens.
* `lambdas$cpue` of 0 on import: `use = FALSE` or `lambda = 0`? (l.794
  gives only the adapter direction.)

### S7. The golden test through `opal_config(preset = "legacy")` cannot be built from the spec (8.1 l.685-689; issue draft 10, acceptance 2)

The preset writes "`get_parameters()`-style initial values", but
`get_parameters()` only loads a bundled list, and the golden Opakapaka
model is `opaka_quickstart_inputs()` (its own `log_B0 = 9`, initial F,
shifted `rdev_y`, `lf_addtocomp = 1e-10`, `lf_keep_fisheries = c(1, 3)`).
Say how #242 builds it: which `opal_data()` the Opakapaka observations come
from (`opaka_data`/`opaka_lf` converted how), and which parameter rows are
edited in after the preset (or that the golden test goes through
`opal_from_legacy()` and the preset is tested for structure only).

### S8. Index parameter meanings (5.12 l.516-517; 5.4 l.359; 8.3 l.795)

* `index_extra_sd`: 0.2.0 adds tau in quadrature
  (`sqrt(se^2 + tau^2)`, `R/likelihoods.R` l.92), not "SD added to
  `sd_log`".
* `index_creep`: the multiplier grows by `creep` per row of the index in
  row order (`R/likelihoods.R` l.66-74); the adapter must write `cpue_data`
  rows in the source order (record) or in time order within an index
  (recompute). Say which.
* With `n_season > 1`, `cpue_data$ts` is `(y - 1) * n_season + s` and the
  prediction uses season `s` (l.77-81), so 0.2.0 observations are at
  `f = (s - 1) / n_season`, not 0, and `ts` is not the step. No bundled
  model has `n_season > 1`; fix the wording.

### S9. Age conventions disagree (5.12 l.528, l.538; 8.2 l.736; 8.3 l.780-781, l.821)

0.2.0 ages are on the engine axis `min_age, min_age + 1, ...` in steps
(`R/growth.R` l.222); `A1`, `A2` and `k_mult_ages` are ages on that axis,
not class indices. 5.12 says an age-indexed element's `index` is the age
class (1-based), 8.2 says `log_k_mult`'s `index` is "age (from
`k_mult_ages`)". These agree only when the engine `min_age` is 1. Also
"`age / dt` from `min_age`" (l.528) is unclear, and l.781 uses `min_age`
once as the data field and once as the setting. Fix: one rule (table ages
in years = engine age x dt; `index` = class, `(engine age - engine
min_age) + 1`), and the `k_mult_ages` conversion written out. Plausible only:
`io_yft` has `min_age = 1`, so class = age (R checks); a converted model
with age 0 and growth multipliers hits it.

### S10. Verb rows not fully specified (6.2)

* `timing(steps = NULL)`: replaces the default row (`step = NA`) or all
  rows of (process, target)?
* `devs()` and `process_error()` write "deviation and SD rows": the
  parameter names (and units) are not in 7.2 or 5.12.
* `process_error(quantity = "survival")`: `survival` is not a 7.2
  quantity.
* `initial_state()` writes `initial_depletion`: not in 5.12.
* `recruitment(deviations = ...)`, "when `deviations` changes the count":
  which rows are added or dropped, and their `init`.

### S11. Bounds defaults and `transform` (5.9 l.448-449)

"`-Inf`, `Inf` (or the 0.2.0 rule of `get_bounds()`)" leaves the default
open. With `opal_obj(bounds = NULL)` the source has no bounds table, and
`get_bounds()` needs `obj$par` names, which setup can compute from the
parameters and map. For principle 1 (what runs is visible), write the
`get_bounds()` values into `lower`/`upper` at `opal_config()` and
`opal_from_legacy()` when no bounds are given, and say the adapter passes
`lower`/`upper` as `bounds` only for elements that differ from
`-Inf`/`Inf`. State that in 1a `transform` is fixed per parameter (5.12)
and other values are rejected (S4).

### S12. #239's acceptance has no form in the spec (issue draft 07)

"One configuration object round-trips through `opal_config()` unchanged":
`opal_config()` takes `data`, not a configuration (6.1 l.572). Either add
`opal_config(cfg)` (validate and return), or reword #239's acceptance to a
round trip the spec defines (e.g. `opal_config(cfg$data, <its settings>)`
gives identical tables).

## Nits

* N1. `season` means three things: a `seasons` row (data), `calendar.season`
  (step within the model year, l.267) and 0.2.0's `n_season` (sub-steps,
  l.708). Rename the calendar column (e.g. `step_in_year`).
* N2. `legacy_month_outside_step` (l.989) is raised by `opal_from_legacy()`,
  not `opal_setup()`; move it out of 9.4.
* N3. `outputs` `unfished_spawning_biomass` (l.492) is 0.2.0's dynamic
  unfished series (`spawning_biomass0_y`, `R/dynamics.R` l.312, l.330), not
  B0; say so or name it `dynamic_unfished_spawning_biomass`.
* N4. `partitions()` (a `by` constructor), `partition()` (a verb) and the
  `partitions` table differ by one letter; and `seasons()` (a `by`) shares
  its name with the `seasons` data table. For #244's naming discussion.
* N5. `opal_data(fleets = NULL)` "defaults to the fleets named in the other
  tables" (l.582): give the order (the adapter uses row order as the 0.2.0
  fishery index, l.778).
* N6. l.12 "Status: agreed specification": it is a draft until the PR
  merges.
* N7. `stage_calendar` (l.1018) mixes two unrelated conditions; split.
* N8. 8.3 `priors` (l.835): the per-entry `lambda` of a 0.2.0 prior entry
  (read by `.opal_resolve_prior_lambdas()`) maps to `prior_lambda`; say so.

## Design questions (DESIGN.md §2, 6, 7, 8; not blocking)

* DQ1. Mixed scales in `parameters` (5.9 l.447-461, 5.12). `init` is in
  fishery terms, but `lower`, `upper` and the prior parameters are on the
  engine's estimation scale, which for rates includes `dt`
  (`log(F * dt)`, `log(k * dt)`). A user editing `growth_k`'s bounds must
  think in log per-step units, and a configuration's bounds and priors
  change meaning when `dt` changes (§7: dt is a setting). Principle 3
  (fishery terms) argues for bounds and prior parameters in table units,
  converted by setup (exact for log transforms: a normal prior on log x is
  a lognormal prior on x). If kept, at least name the columns for their
  scale (`lower_est`, `prior_par1_est`) and print the scale in
  `summary()`.
* DQ2. Principle 1 and the record: the explicit phase-set form of
  `opal_obj(phases)`, `first_yr` and `cpue_data$metric` are reachable only
  through `cfg$legacy` (8.4 l.879). Temporary until 1b, but the phase-set
  form is a user-facing `opal_obj()` feature; a `phases` table (or a list
  column) would keep it in the tables.
* DQ3. Two sharing mechanisms: `parameters.share` (0.2.0 map levels, 8.2
  l.750-754) and `mirror()`/`version_map` (§5.5: one mechanism, "mirrors
  are patterns of the same map"). Keeping `share` for imports is
  pragmatic; propose that from stage 1b `share` is only for elements
  within one version and mirrors go through `version_map`, and say so in
  the spec.
* DQ4. `calendar` is "not edited directly" (5.1 l.271-272) although it sits
  among the editable tables: either list it as derived (like setup output)
  or let edits be validated (S4).
* DQ5. Engine row order as model index: `fleets` row order is the 0.2.0
  fishery index and `indices.index` order is the index number (8.3 l.778,
  l.797). Fine inside the adapter; the spec should say users never rely on
  row order (invariant 8), so a reordered `fleets` table gives the same
  model.

## Open questions (spec §11): recommendations

1. **Catchability form name.** Name forms by the model, not the
   parameterisation: `"estimated"` (0.2.0: one free q per index; the
   centring is an engine detail documented in 5.12) and `"analytic"`
   (closed-form q, no `catchability` row). A form, not a setting, because
   it changes which parameter rows exist. Note that the table unit of
   `catchability` ("q relative to the centred prediction") will change
   when the engine stops centring; flag that in 5.12.
2. **`f = 1`.** Keep it at stage 7. DESIGN.md §5.2 (233-design-decisions)
   already adopts it, and moving legacy spawning to `f = 0` of the next
   step needs a terminal calendar step and shifts the recruitment-deviation
   indexing (`rdev_y[y]` drives recruits of `y + 1`). Fix S1 first.
3. **Default spawning fraction for the new engine.** `0` is reasonable
   (same SSB as 0.2.0 except at the series ends, no `f = 1` special case
   in new models), but it is a modelling default that #235 did not decide:
   record it as a DESIGN.md §11 open question for stage 7 and keep the
   legacy `f = 1` as the 1a default for both presets until then.
4. (Notes only) **Double Richards in engine slots.** Accept; say in 5.12
   that its rows are engine values (`transform = "none"`) and that a
   fishery-term form is future work (invariant 12).

## Length and readability

1088 lines; the core (3-9) is needed. Candidates to cut, about 120 lines:

* Appendix A (l.1071-1088): the Evidence column repeats DESIGN.md §5 and
  the prototype reports; keep Topic and Note, point to the prototypes once.
* The catch weight-at-age rule appears three times (4.6 l.249-252, 5.13
  l.553, Appendix A l.1085); keep 4.6.
* The "0.2.0 engine:" paragraphs per table (l.359-362, 399-403, 483-484,
  496-497) restate 9.5; keep 9.5 as the one list and replace them with a
  pointer, or keep them and drop the duplicates in 9.5's Condition column.
* §10 (l.1020-1041) repeats sections 4-5 as a table; useful as a checklist
  for the reviewer of #237, less so later. Could move to the PR text.
* §2's list of `opal_config` slots (l.63-66) duplicates section 5's
  headings.

## R checks

R 4.6.2, opal installed at `02a0ad2` (same `R/` and `data/` as `34e7515`);
B `opal_baseline` (bundled lists), O `opaka_quickstart_inputs()`, W
`get_data("wcpo_bet", include_parameters = TRUE)` + `get_map()`, Y
`io_yft` (bundled lists).

| Check | B | O | W | Y |
|---|---|---|---|---|
| `n_season` (storage) | 1 (double) | 1 (double) | 1 (double) | 1 (integer) |
| `min_age`, `A1`, `A2` | absent, 1, 40 | 0, 0, 43 | absent, 1, 40 | 1, 1, 28 |
| `k_mult_ages` | - | - | - | 2-10 (class = age, as `min_age` = 1; S9 does not bite here) |
| Fleets with zero total catch (all have `catch_units_f`) | 15 | 3 | 15 | 17-20 |
| `removal_switch_f` | all 0 | all 0 | absent | all 0 |
| Shared map levels | none | none | none | `par_sel` |
| Two compositions of one fleet in one step | none | none | - | none |
| Several index rows per (index, step) | none | none | none | none |
| `par_sel` round trip through SS3 terms | 9 elements differ (~1e-15) | identical | no `len_mid` (not run) | 32 differ (~1e-15) |
| log / `dt` round trips of other parameters | identical | identical | identical | identical |

Consequences: B1 verified (B, Y); S6's zero-catch fleets verified (every
model has fleets whose `catch_units_f` cannot come from a survey row's
`units = NA`, so `opal_from_legacy()` must write them as fisheries with
zero catch or keep the units in the record); B2 has no effect on the
bundled models today (all 0) but on any edit.

Recompute path (8.5), length compositions rebuilt as
`obs_in * n * var_adjust` and passed through `prep_lf_data()`: Opakapaka
identical; `io_yft` differs in `lf_n_int`, `lf_n_int_fi`, `lf_obs_ints`;
`opal_baseline` in `lf_obs_data`, `lf_obs_flat`, `lf_obs_prop` (~1.4e-6)
and `lf_obs_ints`. Matches 8.5, except that here `opal_baseline`'s
`lf_n_int`/`lf_n_int_fi` came out equal (8.5 lists them for B; harmless,
the test lists exceptions as allowed, not required). Weight compositions
not re-run.

## What I checked and found clean

* Decisions in schema form against decisions-summary.md, STATUS.md
  (2026-12-10 entries 69 and 71) and DESIGN.md at 5fa0fb7: fishery-term
  units with the conversion table (5.12); default catch method following
  the engine (`harvest_rate` 1a, Pope stage 6 with biology at the pulse,
  continuous stage 10; 5.13, `config_catch_method_default`); `f = 1` at the
  step boundary (§1, 4.4; ordering issue S1); interpolation switch at
  `12 dt / grid + 2` with the grid and switch as settings (4.5,
  `biology_timing`, `biology_grid_months`); piecewise-constant F
  (`fraction_end`); monthly Pope pulses as a different model (4.3);
  composition form and length time per fleet (4.6, 5.10); ADREPORT entry
  with 0.2.0's four series (5.11; matches `R/dynamics.R` l.329-332);
  partition table and group columns (5.3, 10); weights in `likelihood`,
  prior lambdas in `parameters` (§9 of DESIGN.md); continuous-F settings
  (`newton_steps` 3, `f_cap`, `catch_penalty_cv`); continuous-F catch
  weight at mid-step or interval midpoints.
* Arithmetic: worked fractions (4.2: 0.542, 0.5, 0.833), grid counts (14,
  5), the spread threshold (`sqrt(12) / 6 = 0.577`), `sd_log` from CV.
* 0.2.0 timing as stated for `n_season = 1`: catch at the season start, M
  split per season (`exp(-M / n_season)`), SSB of `y + 1` after ageing and
  before recruitment, recruits into class 1 (`R/dynamics.R` l.236-315);
  `init_F` per step (`1 - exp(-F / n_season)`, l.105), so `log(F dt)` is
  right; growth rates per step (`R/growth.R`), so `log(k dt)` is right.
* Integer codes (7.1) against the source: `sel_type_f` 1-3, `sel_basis_f`
  1/2, `lf_switch`/`wf_switch` 1-3 (`R/likelihoods.R` l.177-179, 225-234),
  `removal_switch_f` 0/1, CPUE `units` 1 weight / 2 numbers (l.82),
  `cpue_switch > 0`, `do_rec_bias_ramp` 0/1. Already-string options as
  listed.
* Composition options: `var_adjust` divides n after the cap; `add_to_comp`
  scalar; `min_size`/`max_size` as `minbin`/`maxbin` per fleet; zero-sum
  samples dropped (`data_comp_empty` matches `prep_*_data()`).
* `get_map()`, `get_bounds()` and `get_priors()` behaviour as described
  (fixed list, estimation-scale bounds, prior `index` = position in the
  parameter list).
* Principle 1 / invariant 10: every verb writes named tables; `biology()`
  returns rows; settings are rows; no verb-only state other than the
  record (B2, DQ2). Invariant 9: no integer code in any table; 7.1 covers
  every code found. Invariant 8: data tables carry calendar time only;
  model indices appear only in the adapter.
* Downstream: #238 (3, 9.1), #241 (5.3-5.8), #245 (7) and #247 (3) are
  implementable as written; #240, #242, #243, #244, #239 need S2-S7, S10-S12.
