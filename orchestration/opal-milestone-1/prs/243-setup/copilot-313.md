# PR 313 (#243) Copilot review 6361827688 on 37cc2b9: 21 inline comments (paraphrased)

CI on 37cc2b9: all jobs succeeded (instructions skipped). Read each comment on GitHub by id when a detail is unclear.

| # | id | file:line | point |
|---|---|---|---|
| C1 | 4938197680 | R/opal-setup-stage.R:200 | Deviation parameter rows (growth_deviation, growth_deviation_sd) on a version with deviation = "none" pass setup and the adapter drops them silently. Detect the rows and report stage_deviations. |
| C2 | 4938197738 | R/opal-setup.R:83 | Removing an in-calendar index timing row passes setup; the adapter drops the observation or a stale step puts it in the wrong year. Validate timing keys and calendar steps for index and composition observations (setup_timing_missing). |
| C3 | 4938197788 | R/opal-setup.R:527 | Deleting every row of a required input (B0, growth_L1) passes because slots = NA forms are skipped; the adapter omits log_B0/log_L1 and the objective fails. Validate required inputs apart from slot counts; distinguish optional ones (growth multipliers). |
| C4 | 4938197824 | R/opal-setup.R:618 | Split shares summing below 1 accepted for catch rows wholly inside the calendar (0.2 + 0.2 sends 40% of catch). Require 1 for fully covered rows. |
| C5 | 4938197860 | R/opal-setup.R:680 | estimate = TRUE accepted on data-only inputs (natural_mortality); the adapter writes them to data, so they stay fixed silently. Reject estimate/random flags where registry source = "data". |
| C6 | 4938197905 | R/opal-setup.R:719 | Shared elements with different effective phase schedules pass setup, then opal_obj(setup) rejects them. Compare schedules per share group (phases table overrides the column). |
| C7 | 4938197954 | R/opal-setup.R:826 | Weight-composition min_size/max_size bypass grid checks: off-grid cutoffs silently become another bin, out-of-range ones hit an unclassed error. Validate them against the weight grid. |
| C8 | 4938198000 | R/opal-setup.R:992 | A schedule with B0 free in phase 1 and held in phase 2 passes, then opal_obj rejects it (every estimated element must be free in the last phase). Report as setup_phases. |
| C9 | 4938198036 | R/opal-setup.R:997 | Phase 1 added unconditionally lets an all-phase-2 schedule pass, then opal_obj rejects it; non-positive values give a misleading "Phase NA" error. Derive phases from estimated rows (NA = 1), excluding invalid values. |
| C10 | 4938198084 | R/opal-forms.R:92 | retention = "none" marked available in 1a, but a per-fleet retention version cannot be adapted (one_version("retention", NA) fails, target is a fleet). Ignore the no-op quantity in the adapter. |
| C11 | 4938198120 | R/opal-setup.R:185 | After a malformed table is reported, later format checks assume valid tables: cfg$settings <- 1L records config_structure then raises an unclassed `$` error, losing the collected condition. Stop dependent checks after a shape failure. |
| C12 | 4938198152 | R/opal-setup.R:288 | A pool with a recruitment_distribution version and recruitment$share = NA (valid reserved R5 content) is rejected as setup_pool_share instead of reaching stage_area. Allow version-driven shares; make the stage predicate NA-safe. |
| C13 | 4938198189 | R/opal-setup.R:466 | NA index on a recruitment-deviation row makes any(outside) NA: unclassed "missing value where TRUE/FALSE needed". Treat missing indices as invalid. |
| C14 | 4938198253 | R/opal-setup.R:490 | Subannual models: deviations = "per_year" writes one row per year, but the check requires one per step, so valid reserved configs fail with setup_parameter_value before stage_recruitment (also multiple per_event settlements). Restrict the per-step count to the per_step map. |
| C15 | 4938198288 | R/opal-setup.R:494 | The _deviation$ pattern also matches initial_deviation (indexed by age): with n_age > n_step valid rows are rejected. Match only <quantity>_deviation. |
| C16 | 4938198328 | R/opal-setup.R:527 | move(partition(cfg, areas = ...), from, to) writes rows with group = source area; the base-group slot filter finds none and raises setup_parameter_value before stage_area. Defer slot checks for unsupported forms or check per source/destination. |
| C17 | 4938198354 | R/opal-setup.R:694 | Fixed log-transformed starts and log-scale bounds are not checked for negative values (growth_L1 = -1, B0 lower -1 -> NaN, unclassed error). Validate the log domain (zero allowed as unbounded lower limit or fixed zero). |
| C18 | 4938198380 | R/opal-setup.R:700 | Estimated row with transform = NA: the option problem is recorded, then the scale comparison is NA and throws an unclassed error, losing it. Only compare when the transform check is TRUE. |
| C19 | 4938198432 | R/opal-setup.R:811 | Missing composition var_adjust / add_to_comp pass and reach data prep's ordinary errors. Reject as setup_likelihood. |
| C20 | 4938198487 | R/opal-setup.R:865 | .opal_composition_mapping() aborts on the first invalid sample, so several out-of-grid samples give one setup_bins problem despite the all-errors rule; duplicate-key checks at :327, :399, :439 likewise. Collect per sample / key. |
| C21 | 4938198527 | R/opal-setup.R:970 | Missing or non-positive phases$phase and missing phases$free pass earlier checks and cause unclassed errors or "Phase NA". Report as setup_phases first. |
