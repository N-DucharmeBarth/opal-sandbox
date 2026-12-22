# #337 follow-up: notes

Fork branch `337-followup` from upstream/dev 12864ad. Design approved by the orchestrator (record gains `sel_versions` and `length_units`; one `.opal_sel_labels()` helper; the two article moves; natural value next to the label in `summary()`).

## Changes

| Area | Change |
|---|---|
| `R/plot-meta.R` | `sel_versions` (from the version map, not `.opal_version_lookup()`), `length_units` |
| `R/opal-estimates.R` | `cfg = NULL`; `.opal_estimates_context()` (cfg, checked, or the fit); `.opal_sel_fit_context()`; engine-label table for a fit without the record; `.opal_sel_labels()`; `.opal_sel_label_bounds()` |
| `R/opal-object.R` | `at_bounds_labelled` in `summary()`, printed |
| `R/opal-compare.R` | `largest_diff_label` |
| `dev/CONFIG-SPEC.md` | 5.12a "Fit outputs" rewritten |
| articles | `io-yft-ss3-comparison.qmd`, `quickstart.qmd` |
| tests | `test-selectivity-units.R`: the record, `opal_estimates()` with and without `cfg`, a fit without the record, the bound labels, `opal_compare()`, the versions against the adapter's. Six of them fail on dev (checked against a worktree of it) |

## Observations

* `.opal_version_lookup()` per fleet cost +8% to +15% of `opal_obj()` memory: use the version map directly.
* The compare test cannot force the largest difference onto a selectivity element with a real second fit, so it checks the label when it is one and the absence of the column when not; the mapping itself is tested through `.opal_sel_labels()`.
* Fits cannot be edited in place (the object is sealed), so the compare test uses a second real fit.
