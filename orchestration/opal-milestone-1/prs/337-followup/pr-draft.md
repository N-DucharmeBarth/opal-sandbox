# Selectivity outputs from the fit's record, and diagnostics-forward articles (#337 follow-up)

## What this changes

The follow-up to #337 step (b) (PR 345), on the plot record #342 added. Everything PR 345 deferred is here, plus the article order the user asked for.

* **The record.** `opal_obj(opal_setup(cfg))` already keeps a small record under `x$configuration$setup` (#342). It gains two entries: `sel_versions` (the active selectivity version of each fleet) and `length_units`. No table, form or grid is stored: the forms, bases and grids are in the engine's own data (`sel_type_f`, `sel_basis_f`, `len_mid`, `min_age`, `n_age`) and `dt` is already in the record.
* **`opal_estimates(fit, cfg = NULL)`.** `cfg` is now optional: the versions come from the record and the forms and grids from the fit's data. A fit without the record (saved before this change, or made from a data list) and no `cfg` gives the engine's names (`par_sel[k]`) and values with no unit, not an error. A supplied `cfg` is still checked against the fit (`opal_estimates_config`), now including its selectivity versions against the record.
* **`summary()`** of an `opal_obj` names a selectivity parameter at its bound by version and slot with its natural value (`fleet_3:peak 19.03 cm (par_sel[3])`) in `at_bounds_labelled` and in the printed fit check; `at_bounds` keeps the engine names.
* **`opal_compare(parameters = TRUE)`** adds `largest_diff_label` (`fleet_3:peak`) always (the schema depends on the arguments only): it is `NA` where the reference fit has no record or the largest difference is not a selectivity element; `largest_diff` and the differences stay on the engine scale.
* **CONFIG-SPEC 5.12a "Fit outputs"** now says what holds.
* **Articles (text moves only).** `io-yft-ss3-comparison.qmd`: "Fits to the data" now comes right after the fit (before "How we got here" and "Multiple minima", which show B0, depletion and trajectories) and so before "Stock status". `io-yft-new-interface.qmd`: CPUE is plotted before the spawning biomass, for the first model and for the three-model overlay (the `colours` sentence moved to the first overlay plot), and the table of the refined model against C2 (B0, depletion) now follows the overlays. In the SS3 article the opening of "Stock status" now says that the bridge and the minima already showed B0 and depletion by fit, and the forward reference in "Fit" is plain text. `quickstart.qmd`: the diagnostics section comes before "Inspect spawning biomass", with a lead sentence on each. The other user articles (opakapaka-fit-review, phased-estimation, assessment-tools, projections, seasonal-cpue-impact) were checked by chunk order and already put fits and diagnostics before status. The three changed articles render.

Closes #337.

* **Review fixes (Gemini, round 2).** `opal_estimates(fit, cfg)` also checks the fit's recorded fleets, `dt` and length units (a wrong `dt` scaled every age estimate); a record that `opal_update(map =)` made stale (fleets that share a version no longer sharing their map row or fixed values) is not used, so the fit has engine labels; a fallback row has `version = NA`; a configuration the engine cannot run gives `opal_estimates_config`. `opal_setup()` keeps the adapter's per-fleet selectivity versions, which the record uses (one derivation instead of two; this also covers `by_partitions()` and age fleets).

## Tests added or changed (review S4)

The tautology is gone. New tests: the compare label with a second fit whose `par_sel[3]` is shifted by a known amount (`fleet_3:peak`), `NA` when the largest difference is `log_B0` or the reference has no record, the same columns in every case (rbind-able); `summary()` and its print with a current at-bounds record (mocked validation); the age-selectivity record path on the legacy io-yft age fit (`dt` 0.25, grid mean 3.625 yr, `opal_estimates(fit)` equals `opal_estimates(fit, cfg)`). Mutants checked: age grid without `* dt`, print back to engine names, label set to `NA` each fail a test.

The extended-tier test `test-io-yft-new-interface-refined.R` read the article's chunk `r-plot` to build C2 and the model list; that set-up is now in `r-cpue`, and the test evaluates that chunk. Two cheap tests (a fit without the record keeps engine names, in the estimates and at bounds) no longer skip on CRAN.

## Numerical impact

The Gemini fixes change no objective, gradient or estimate: on the opaka quickstart and the io-yft age-selectivity fit the objective and gradient at the start values, and the opaka fit's parameters and objective, are identical to dev's.

- [x] No change to model output

The record is display metadata outside the object's identity; the engine, the objective and fitted values are unchanged.

**Memory and time of `opal_obj(setup)`** against dev 12864ad (`bench::mark`, 8 iterations, dev and branch alternating in separate processes; the gate is +10%):

| case | dev | this branch |
|---|---|---|
| opaka `opal_obj()`, MB | 0.906 | 0.906 |
| io_yft `opal_obj()`, MB | 9.597 | 9.608 (+0.1%) |
| record size, opaka / io_yft, bytes | 2544 / 4608 | 3032 / 6112 |

My first version looked the versions up with `.opal_version_lookup()`, which expands every step and cost +8% (opaka) and +15% (io_yft) of `opal_obj()` memory; it now reads the version map directly, and a test checks that it gives the adapter's versions, age fleets included.

## Checklist

- [x] `devtools::check()` passes locally: `R CMD check` with the full test suite (vignettes skipped, `quarto` is not an installed R package here) gives 0 errors, 0 warnings and 2 notes, none from this change; the full suite gives 0 failures and 20 skips. The three changed articles were rendered with `quarto render`.
- [x] Regression / golden-output tests updated if outputs changed: no output changes
- [x] Backward compatibility considered: fits and objects without the record keep working (engine labels)
- [x] Roxygen documentation regenerated if signatures changed

## NEWS

Under `# opal (development version)`:

```
- `opal_estimates()` no longer needs the configuration: `opal_estimates(fit)`
  reads each fleet's selectivity version, form and grid from the fit
  (`opal_obj(opal_setup(cfg))` records the versions and the length units; a
  fit saved earlier returns the engine's `par_sel[k]` names and values). A
  `cfg` given is checked against the fit.
- `summary()` of a fit made from a configuration names selectivity
  parameters at their bounds by slot, with their value in natural units, and
  `opal_compare(parameters = TRUE)` always adds `largest_diff_label` (`NA`
  where it does not apply).
- `opal_estimates()` also checks the fit's recorded `dt`, length units and fleets against a supplied `cfg`, and does not name the selectivity parameters of a fit whose map was changed to un-share fleets of one version (`opal_update(map =)`).
- Articles: the yellowfin cross-model comparison shows the fits to the data
  before B0 and stock status, the yellowfin interface article plots CPUE
  before spawning biomass, and the quickstart puts the diagnostics before the
  spawning biomass.
```

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HqzAMMrujJbtmLMiM
