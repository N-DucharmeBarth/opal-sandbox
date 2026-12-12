# Gap review of the configuration contract (milestone 1)

Config-gaps reviewer, 2026-12-12. Read against opal `upstream/dev` 64f8e09
(#239 merged as #263): `dev/CONFIG-SPEC.md`, `dev/DESIGN.md` §2, 5-8, 11,
`R/model.R`, `R/dynamics.R`, `R/likelihoods.R`, `R/lambdas.R`,
`R/priors.R`, `R/prep-lf.R`, `R/prep-wf.R`, `R/opal-object.R`,
`R/opal-fit.R`, `R/opal-config.R`, `R/data-io-yft.R`; in this repository the
milestone README, `decisions-summary.md`, issue drafts 08-16, the `form()`
comment, the #241 brief with the bins decisions, and
`case-studies/io-yft/scripts/05-io-yft-ss3-to-opal-workflow.r` (fit C2).
Reading only; nothing was run.

## Decisions for the user

Each is one line, with a recommendation.

| # | Decision | Recommendation |
|---|---|---|
| U1 | C2's four quarterly catchabilities for the one `llcpue` series: on the 1a engine, `stage_versions` rejects several catchability versions for one index (stage 8). Should the adapter write per-step catchability versions as separate 0.2.0 indices (`cpue_data$index`), or should the vignette split the series in data preparation? | **Adapter** (#242/#243): the engine already runs it, the data stay as recorded (invariant 8), and the vignette shows `vary("catchability", "llcpue", by = seasons())`. |
| U2 | A verb for parameter values: `init`, `lower`/`upper`, `estimate`, `phase` of matched `parameters` rows (e.g. `parameter_values()` or `estimate()`). Today these are direct edits keyed on 6 columns. | **Add to #244.** C2 fixes 11 selectivity slots and sets every start value; SS3 users do this in every model. |
| U3 | A verb and a getter for `settings` (its `value` is a list column, awkward to edit by hand): `setting(cfg, name, value, target = NA)` and `setting(cfg, name)`. | **Add to #244.** |
| U4 | An `origin` column (`"default"`, `"data"`, `"preset"`, `"user"`) on `parameters`, `likelihood` and `versions`, as `timing` has, so users can see what was derived and what they changed. | **Yes, now** (#240, #241): it is a schema change, cheap before 1b. |
| U5 | Default priors. 0.2.0's `get_priors()` adds normal priors centred on the start values (B0 SD 1, q SD 1.5, selectivity SD 2, growth). C2 has them. Should `opal_config()` write them? | **No for the default preset** (prior `"none"`, said in `config_default_derived`). `opal_from_legacy()` keeps them. `priors()` takes `par1 = "init"` or vectors per matched row, so the vignette can restore them in one call. |
| U6 | Calendar, age and grid settings after creation (`dt`, `first_year`, `last_year`, `year_start_month`, `n_age`, `min_age`, `length_bin_*`). Editing them leaves per-step, per-age and per-bin rows stale. | **Read-only in 1a**: change them by rebuilding with `opal_config()`. Setup rejects row counts that no longer match (`setup_parameter_value`, `setup_calendar`, spec §10 Q4). A rebuilding verb can come later (stage 4). |
| U7 | Rename the setting `newton_steps` (Baranov solver) to `catch_newton_steps`. `opal_fit(newton_steps)` already means optimiser polishing steps. | **Yes**, in #240 or #241 (#239 merged, not released). |
| U8 | Catalogue ids that cannot fire on the 1a engine (`config_catch_pulse_month`, `config_catch_spread`, `setup_biology_interpolated`) against the key test "every documented message is triggered by a test". | **Exempt them** in the catalogue ("from stage 6/5"). Test them at their stage. |

## Gaps

Ranks: (a) needed for milestone 1, with the issue it belongs to; (b) a later
stage; (c) out of scope. Each gap has a proposed home and a reason.

### (a) Needed for milestone 1

| # | Gap | Home | Reason |
|---|---|---|---|
| A1 | No adapter rule for **mirrors in `version_map`** (one selectivity version, several fleets). Spec §8.3 writes `par_sel` by `version = fleet` only. | #242: duplicate the version's slots into each mapped fleet's column and share their map levels; recompute test with `mirror()` | C2 mirrors fleets 15-16 to 14 (and 18-20 to 17). Without the rule, `mirror()` cannot run in 1a. |
| A2 | **Fixed biology vectors** (weight, spawning potential, fecundity, sex ratio, M at age or length) need both a `versions` row (`form "vector"`, `basis`) and `parameters` rows. `biology()` has no argument for weight, spawning potential or fecundity. | #246: `biology()` arguments taking a vector at age or at length (basis from its length, as `resolve_bio_vector()`) | C2 uses SS3's M, weight, maturity and spawning potential at age. This is the same hidden two-table edit as forms. |
| A3 | **Fit estimates into `init`.** No function writes a fitted (0.2.0) parameter list, or an `opal_fit`, into `parameters.init` by name. | #242 (exported helper over the adapter's inverse, e.g. `init_from(cfg, fit)`); used by #248 | #248's acceptance (C2's objective identical at its estimates) cannot be met with verbs alone. |
| A4 | **`weights(distribution = "dirichlet"/"dirichlet_multinomial")`** needs `composition_dispersion` rows (`length_comp_theta` per fleet). Spec §6.2 says `weights()` writes `likelihood` columns only. | #244: `weights()` adds or removes the dispersion rows, as `form()` does for forms | Otherwise this is a hidden dependent row. |
| A5 | **`weights()` lacks** `add_to_comp`, `min_size`, `max_size`, `tails`, `form`, `length_time`. | #244: add them, or a `composition()` verb | C2 sets `add_to_comp = 1e-10`. The vignette sets `tails = "accumulate"` for `llcpue` (carry-over). |
| A6 | **`priors()` has no `quantity`**: parameter `selectivity` exists under both `selectivity_length` and `selectivity_age`. Vector `par1`/`par2` per matched row is unspecified. | #244 | The match is ambiguous, and per-element means (U5) are not possible. |
| A7 | **`form()` and selectivity basis.** Switching a fleet from length to age must also set the other component to `"none"` and move its rows. `form()` must also write the form's default `estimate` flags per slot (0.2.0's `get_map()` rules: logistic 1-2, double normal 1-4). | #244 (with #246's defaults) | In 1a only one selectivity component may be active (`stage_versions`). C2 relies on the default free slots. |
| A8 | **Non-global settings accept any `target` silently.** `.opal_check_settings()` checks `target` only for global settings, so `f_cap` targeted at a fleet is stored and ignored. Spec §5.2 defines no per-target setting. | #243: reject a target on every setting that does not define one; spec §5.2 says `target` is reserved | Silent no-op (principle 1). |
| A9 | **`composition_allow_misaligned`** is in spec §5.2 and written by #239's `opal_config()`. The bins decision (user, 2026-12-12) replaces it with `composition_require_aligned` and rebinning by default. `setup_bins_rebinned` and `setup_bins_grid_short` are not in §9.4. | #241: rename and flip in the code and the spec; add the ids | Contradiction between merged code and a decided point. |
| A10 | **Fit-time options outside the tables are not stated.** `opal_obj(control, makeadfun_args, metadata, model)` and the `opal_fit()`, `opal_jitter()`, `opal_multistart()` and `opal_mcmc()` arguments have no listed home. Spec §8.3 covers data, parameters, map, bounds, random and phases only. | #243: spec §6.1 `opal_obj(setup, control = , metadata = , makeadfun_args = )` and one sentence that fit options stay arguments | Q1 needs it stated, not assumed. |
| A11 | **Adapter field gaps.** §8.3 has no row for `wf_addtocomp` (read by the engine, default 1e-8), `wf_tails`, `wf_edge_tol`, `wf_cap`, `wf_upper_edge` (`prep_wf_data()`) or `lf_allow_misaligned`. | #242 (§8.3 rows) | `opal_baseline` has weight compositions. |
| A12 | **Index normalisation.** `io_yft_data` scales each quarterly series by its mean. That is a model choice, and the configuration has no home for it. | #248: one visible data-preparation line (or shift the stored q by log(mean)), explained | Needed for objective identity with C2. No table is needed: q absorbs the scale. |
| A13 | **Inspection.** `print.opal_config()` gives counts only. There is no `summary()` (per fleet: selectivity form and version, mirrors, catchability, likelihood use and weights; estimated parameter count; non-default settings), no `print.opal_setup()`, and no table of the messages setup issued. | #243 (`opal_setup` print and messages table); #244 (`summary.opal_config()`) | Q4. Stage 3's inspection is on outputs, not configuration. |
| A14 | **Two homes for phases**: `phases` rows silently replace `parameters.phase`. | #243: message when both are set | Principle 1. |
| A15 | **#246 draft says "R0 from the magnitude of the catch"**, but the parameter is `B0` (§5.12). | #246: derive B0 (or say how R0 maps to B0) | Naming consistency. |
| A16 | **Recruitment bias adjustment.** No default rule and no helper in the new interface. C2 needs SS3's ramp (256 `recruitment_bias_adjustment` rows). | #246 default (all 1, as 0.2.0 without a ramp); #248 a direct edit with `get_bias_adj_vector()`; verb later | A one-table edit, but every SS3 user meets it. |

### (b) A later stage

| # | Gap | Home | Reason |
|---|---|---|---|
| B1 | Updating a configuration with new data (annual update) while keeping user edits: data-dependent rows (`timing` observation and split rows, `likelihood` targets, per-step deviations) go stale. | Stage 4 (with the converters): `opal_config(data, from = cfg)` | Common workflow; in 1a setup detects stale rows (U6). |
| B2 | Reference-point and forecast settings (MSY fleet allocation, benchmark years, SPR targets; future catch or F) are arguments of `opal_msy()` and `project_*()`, not configuration. | Stage 2 (projections), with a reference-point table | Blue shark needs MSY in April. |
| B3 | F reporting (age range, type, as SS3's F_report) is missing: `outputs` has no F quantity and no per-output options column. | Stage 3 (outputs); reserve an options column in `outputs` at 1b | Users expect it. |
| B4 | 3-D `sel_fa_external` (fixed selectivity by step) maps to per-step `selectivity_at_age` versions, which `stage_versions` rejects. | Stage 5 | API only; no bundled model uses it. |
| B5 | Recruitment-deviation options: sum-to-zero, early, main and forecast periods (SS3 `do_recdev`). | Stage 7 (deviation map, `recruitment.deviations`) | SS3 habit. |
| B6 | Stock-recruit forms beyond Beverton-Holt (Ricker, hockey stick). | Stage 7 or 8 (additive `versions.form` names) | Closed set; adding names is additive. |
| B7 | Fleet renaming across tables. | Stage 3 (verb) | Names are references everywhere (invariant 9). |
| B8 | Data weighting methods (Francis, McAllister-Ianelli tuning): a post-fit procedure that writes `likelihood.var_adjust`. | Stage 3 (function writing rows) | A home exists (`var_adjust`); only the procedure is missing. |

### (c) Out of scope or not in DESIGN.md

| # | Gap | Home | Reason |
|---|---|---|---|
| C1 | Discards and retention curves | Not in DESIGN.md; propose a §8.2 row (selectivity × retention as two versioned components) | SS3 habit; no driver case study names it. |
| C2 | Age compositions and ageing error | Spec §3.6 plans an age composition table; DESIGN.md §8.2 lists only conditional age-at-length | Add to §8.2 with ageing error. |
| C3 | Priors on derived quantities (e.g. depletion, M from life history) | DESIGN.md §11 question | CASAL habit; not needed by drivers. |

## Q1. Representability

Every field `opal_model()` reads (via `getAll()`) has a home in the
configuration tables or in spec §8.3. The exceptions are A11 (the `wf_*`
fields), B4 (3-D `sel_fa_external`) and the fit-time arguments (A10). Lambdas
are per index and per fleet, as the `likelihood` rows are. The penalty and
prior lambdas map to scalar components. The student prior's fixed df = 3
needs no column. The fixed constants (`posfun` eps 0.001, `eps_denom` 1e-6)
are not user inputs.

## Q2. Reachability

Choices that need hand edits of several tables (each listed above):

* forms: done by `form()`, plus A7;
* fixed biology vectors: A2;
* Dirichlet distributions: A4;
* calendar, age and grid changes: U6;
* new data: B1.

Choices that need a one-table edit and are common enough for a verb: U2
(parameter values), U3 (settings), A5 (composition options) and A16 (bias
ramp).

## Q3. IO yellowfin vignette, `io_yft_obs` to C2

| Step | Function or edit | Status |
|---|---|---|
| Data: relabel last bins 195-200, 200-205 | data prep (carry-over) | planned (#248) |
| Index scaled by mean per quarter | data prep or q shift | A12 |
| `opal_data(io_yft_obs)`, `opal_config(dt = 0.25)` | 1952-2015, 256 steps, `min_age` = dt | home (#239) |
| Biology: n_age 28, A1 = 1, A2 = 28, SS3 growth with age-specific K multipliers, `growth_plus_group = "ss3_approximation"`, CV growth | `biology()`; `growth_k_multiplier` rows; U3 for the setting | partly: k multipliers are a direct edit (A2 scope or one-table edit) |
| M, weight, maturity, spawning potential at age from SS3 | `biology()` vectors | **A2** |
| Selectivity: double normal for fisheries, logistic for `llcpue`; mirrors 15, 16 to 14; slots fixed; start values | `form()`, `mirror()`, U2 | **A1**, A7, U2 |
| Four quarterly q on `llcpue` | `vary(..., by = seasons())` | **U1** |
| Likelihood: `var_adjust` per fleet, `add_to_comp` 1e-10, fleet 15 and `llcpue` compositions unused | `weights()` | A5 |
| Default priors (`get_priors()`) | `priors()` | U5, A6 |
| Recruitment deviations per step; bias ramp; initial state | `parameters` rows; `initial_state()` | A16 |
| Start values = stored C2 estimates; objective identical | helper | **A3** |
| Setup, fit (2 passes, Newton polish) | `opal_setup()`, `opal_obj(setup)`, `opal_fit(newton_steps =)` | A10 |
| Second section: data unchanged, default 5 cm grid, rebinning message | #241 rebinning | planned (A9) |

## Q6. Consistency

These rows are listed in the gap tables above:

* settings: `target` has no consumer (A8);
* `newton_steps` clashes with `opal_fit(newton_steps)` (U7);
* `composition_allow_misaligned` contradicts the decided rebinning (A9);
* untriggerable ids (U8);
* `R0` versus `B0` (A15).

Settings with no 1a consumer (`catch_newton_steps`, `f_cap`,
`catch_penalty_cv`, `catch_spread_warning`, `biology_grid_months`) are
intended. They are written so that configurations keep them at later stages.
No verb writes rows that no table defines. `outputs`, `phases` and most
`settings` have no verb; direct edits are enough there, apart from U3.
