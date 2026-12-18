# Selectivity outputs from the fit's record, and diagnostics-forward articles (#337 follow-up)

## What this changes

The follow-up to #337 step (b) (PR 345), on the plot record #342 added. Everything PR 345 deferred is here, plus the article order the user asked for.

* **The record.** `opal_obj(opal_setup(cfg))` already keeps a small record under `x$configuration$setup` (#342). It gains two entries: `sel_versions` (the active selectivity version of each fleet) and `length_units`. No table, form or grid is stored: the forms, bases and grids are in the engine's own data (`sel_type_f`, `sel_basis_f`, `len_mid`, `min_age`, `n_age`) and `dt` is already in the record.
* **`opal_estimates(fit, cfg = NULL)`.** `cfg` is now optional: the versions come from the record and the forms and grids from the fit's data. A fit without the record (saved before this change, or made from a data list) and no `cfg` gives the engine's names (`par_sel[k]`) and values with no unit, not an error. A supplied `cfg` is still checked against the fit (`opal_estimates_config`), now including its selectivity versions against the record.
* **`summary()`** of an `opal_obj` names a selectivity parameter at its bound by version and slot with its natural value (`fleet_3:peak 19.03 cm (par_sel[3])`) in `at_bounds_labelled` and in the printed fit check; `at_bounds` keeps the engine names.
* **`opal_compare(parameters = TRUE)`** adds `largest_diff_label` (`fleet_3:peak`) when the reference fit has the record and the largest difference is a selectivity element; `largest_diff` and the differences stay on the engine scale.
* **CONFIG-SPEC 5.12a "Fit outputs"** now says what holds.
* **Articles (text moves only).** `io-yft-ss3-comparison.qmd`: "Fits to the data" now comes before "Stock status", so stock status closes the article just before the summary (the comparison with SS3 still shows the management quantities). `quickstart.qmd`: the diagnostics section comes before "Inspect spawning biomass", with a lead sentence on each. The other user articles (io-yft-new-interface, opakapaka-fit-review, phased-estimation, assessment-tools, projections, seasonal-cpue-impact) already put fits and diagnostics before status. Both changed articles render.

## Numerical impact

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

- [x] `devtools::check()` passes locally: `R CMD check` with the full test suite (vignettes skipped, `quarto` is not an installed R package here) gives 0 errors, 0 warnings and 2 notes, none from this change; the full suite gives 0 failures and 20 skips. The two changed articles were rendered with `quarto render`.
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
  `opal_compare(parameters = TRUE)` adds `largest_diff_label` for a
  selectivity element.
- Articles: the yellowfin cross-model comparison shows the fits to the data
  before the stock status, and the quickstart puts the diagnostics before the
  spawning biomass.
```

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HqzAMMrujJbtmLMiM
