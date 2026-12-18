# #337 step (b): implementation notes

Fork branch `337-selectivity-impl` (opal), base upstream `dev` fd984a9 (CONFIG-SPEC 5.12a merged in PR 343). Specification: `dev/CONFIG-SPEC.md` section 5.12a. Brief: `brief-impl.md` on the orchestrator branch.

## Design (approved by the orchestrator)

* One module, `R/opal-selectivity-units.R`, has all the unit maths: the per-kind conversions (`.opal_sel_to_engine()`, `.opal_sel_to_natural()`), the grid of a quantity (`.opal_sel_grid()`: model length bin midpoints, or the engine ages times `dt`), the row context (form, slot, kind, `mu`, `s`), the clamp rule, the setup checks and the text of `summary()`.
* Slot names and kinds live in the form registry (`R/opal-forms.R`, `.opal_selectivity_slots`). A **kind** (`loc`, `width`, `dnwidth`, `shape`, `prob`, `unused`) fixes the row transform, the prior family, the default prior SD, the unit and the slope of the conversion. Nothing else knows a slot's formula.
* The generic `.opal_parameter_to_engine()` and `.opal_prior_to_engine()` stay as they are for the other families. `opal_setup()`'s adapter (`.opal_adapter_parameters()`, `.opal_adapter_priors()`) calls the module for `par_sel` only; `opal_from_legacy()` and `init_from()` call the same functions the other way.
* The legacy record still restores the source's engine values for an unedited row, so an unedited import is bit for bit.

## What changed

| Area | Change |
|---|---|
| `R/opal-forms.R` | `.opal_selectivity_slots`: names, kinds and the age display names of the three forms |
| `R/opal-selectivity-units.R` (new) | conversions, grids, context, default priors, bounds and prior conversion, setup checks, `summary()` text |
| `R/opal-config.R` | `config_format` 2 |
| `R/config-defaults.R`, `R/opal-verbs-form.R` | natural starts and bounds, default priors per kind, the no-grid rule and its message |
| `R/opal-verbs.R` | `slot =` in `parameter_values()` and `priors()`; `"logitnormal"`; student and beta rejected on selectivity |
| `R/opal-setup.R` | format 1 rejected; row transform per slot; prior family check; the check function `.opal_setup_check_selectivity()` in the values phase; slot names in problem labels |
| `R/opal-legacy.R` | adapter conversion (init, bounds, priors, default-bound tolerance, init clamp); import (`config_selectivity_clamped`); `init_from()` |
| `R/opal-config-summary.R` | `summary()` of a configuration lists the slots by name |
| `R/opal-estimates.R` (new) | `opal_estimates(fit, cfg, sdreport = NULL)` |
| `dev/CONFIG-SPEC.md` | the "not raised yet" markers removed from the seven ids |
| `vignettes/io-yft-new-interface.qmd` | writes `slot = "descending_width"`; the cache is unchanged (it holds engine fits) |
| `dev/vignettes/io-yft-matches-0.2.0.qmd` | writes 0.2.0's selectivity priors per slot kind through the package's internal conversion |
| Tests | new `test-selectivity-units.R`; updated setup, verbs, legacy, config and catalogue tests |

## Deferred until #342 merges (orchestrator's instruction)

* `opal_obj(setup)` display metadata: #342 already keeps the minimum under `configuration$setup`.
* `opal_estimates(fit, cfg = NULL)` reading that metadata: it takes `cfg` explicitly for now.
* The `opal_compare()` relabel and the `summary.opal_obj()` slot names.

## Checks

See `pr-draft.md` for the numbers that go in the PR.

## Spec observations

1. Existing tests compared recomputed `par_sel` bit for bit with the source. 5.12a says natural to engine round-trips to about 5e-14 (rounding of the slot), so those assertions now use 1e-12. An unedited import is still exact through the legacy record.
2. Without a length grid (no compositions and no `length_bins`) there are no natural units to write, so `opal_config()` writes no selectivity rows (B1). Two tests expected the engine-slot default rows and now expect none.
3. The adapter's `par_sel` prior `par2` is per element (a matrix) because a location's SD in cm is divided by `s`. The engine and the objective are unchanged.
4. `setup_selectivity_grid` cannot fire on this engine's configurations (the grids are equally spaced); its test mocks the grid.
5. `setup_selectivity_no_grid` is reached only when a configuration has selectivity rows and no grid (for example age selectivity without `n_age`); a configuration with one length bin fails the row-count checks first.
6. `opal_estimates()` computes the `sdreport` itself (`RTMB::sdreport(opal_rtmb(fit))`) unless one is given.
