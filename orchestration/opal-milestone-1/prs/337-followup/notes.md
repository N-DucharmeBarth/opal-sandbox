# #337 follow-up: notes

Fork branch `337-followup` from upstream/dev 12864ad. Design approved by the orchestrator (record gains `sel_versions` and `length_units`; one `.opal_sel_labels()` helper; the two article moves; natural value next to the label in `summary()`).

## Changes

| Area | Change |
|---|---|
| `R/plot-meta.R` | `sel_versions` (the adapter's, kept by `opal_setup()`; was read from the version map), `length_units` |
| `R/opal-estimates.R` | `cfg = NULL`; `.opal_estimates_context()` (cfg, checked, or the fit); `.opal_sel_fit_context()`; engine-label table for a fit without the record; `.opal_sel_labels()`; `.opal_sel_label_bounds()` |
| `R/opal-object.R` | `at_bounds_labelled` in `summary()`, printed |
| `R/opal-compare.R` | `largest_diff_label` |
| `dev/CONFIG-SPEC.md` | 5.12a "Fit outputs" rewritten |
| articles | `io-yft-ss3-comparison.qmd`, `quickstart.qmd` |
| tests | `test-selectivity-units.R`: the record, `opal_estimates()` with and without `cfg`, a fit without the record, the bound labels, `opal_compare()`, the versions against the adapter's. Six of them fail on dev (checked against a worktree of it) |

## Observations

* `.opal_version_lookup()` per fleet cost +8% to +15% of `opal_obj()` memory; the first fix read the version map directly, and after the Gemini review (S3) the versions are the adapter's own (`opal_setup()` keeps `ctx$sel_version`), so the second derivation is gone.
* (Superseded by round 1: the compare test now attaches a second fit with a known `par_sel[3]` shift.) The first compare test could not force the largest difference onto a selectivity element, so it checked the label only when it was one; the absence of the column when not; the mapping itself is tested through `.opal_sel_labels()`.
* Fits cannot be edited in place (the object is sealed), so the compare test uses a second real fit.

## Gemini fixes (PR 353, 2026-12-22; branch `tmp-353-gemini-fixes`)

All findings reproduced before the change (B1 both cases, S1, S2, S3 both cases, S4); none failed to reproduce. Each new test fails on 7610654.

| Finding | Fix | Test (`test-selectivity-units.R` unless noted) |
|---|---|---|
| B1 `dt` / `length_units` / fleets not checked | `.opal_estimates_check()` compares the record's fleets, `dt`, length units (length fleets) with the cfg's; the "does not record dt" remark only when `dt` is not recorded | "opal_estimates(fit, cfg) checks dt, the length units and the fleets against the record (B1)" |
| S1 stale `sel_versions` after `opal_update(map =)` | `.opal_sel_recorded_versions()`: fleets sharing a version must share map row and fixed values, else the record is not used (engine labels); also skips the versions check against a `cfg`. A profile's shared fixed elements stay valid | "a record made stale by opal_update(map =) is not trusted, a profile's fixed elements are (S1)" |
| S2 fallback `version`; malformed at-bounds label | fallback rows have `version = NA`; the width guard skips NA versions; `.opal_sel_label_bounds()` formats only rows with a slot | "a fallback row has no version and an at-bounds name is not formatted from it (S2)" |
| S3 `sel_versions` NULL for valid maps | `opal_setup()` keeps the adapter context's `sel_version` (`.opal_adapter(on_context =)`); `opal_obj()` records it; `.opal_sel_active_versions()` is removed | "the recorded selectivity versions are the adapter's, whatever the version map holds (S3)" (by_partitions, age fleet, mirror) |
| S4 adapter error instead of `estimates_config` | `.opal_adapter_context(cfg)` wrapped; its `opal_condition` becomes `estimates_config` | "... a cfg the engine refuses is an estimates_config error (S4)" |
| N1 CONFIG-SPEC | `summary()`/`print.opal_obj()` and `opal_compare()` name slots; at-bounds warnings and `opal_fit(verbose = 1)` do not | (text) |
| N2 extended test | `test-io-yft-new-interface-refined.R` evaluates `r-cpue` and `r-plot` once each and takes the plots from them | extended tier |
| N3 record path untested | SEs with `sdreport = NULL` equal the cfg path; width guard with `cfg = NULL` | "opal_estimates(fit) gives the standard errors and the width message from the record (N3)" |
| Design Q1 (stored versions, stages 5 / 11a) | not here: OPEN-ITEMS for stage 1b | |
| Design Q2 (`A50` in `summary(cfg)`, `l50` in fit outputs) | not here: for the user, with #348 | |

Statistical correctness: nothing here touches the model. On the bundled models (opaka quickstart; io-yft age-selectivity fit) the objective and the gradient at the start values are identical to dev's, and so are the fitted parameters and objective of the opaka fit (`identical()`, dev 12864ad versus this branch). `opal_obj(setup)` memory against upstream dev b69f483: opaka 0.925 -> 0.926 MB, io_yft 9.606 -> 9.606 MB (the gate is +10%).
