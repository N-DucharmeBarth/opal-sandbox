Replace the bundled WCPO bigeye fixture with the WCPFC SC22 retained model (#321)

Closes #321.

## What this changes

`opal_baseline_{data,parameters,map}` were a profiling fixture, not an assessment: selectivities fixed at their start values, unweighted compositions, one index. Fitted with the quickstart settings the objective was 1622411.97 with `log_B0` on its upper bound (B0 about 3.6e9 t), and `opal_check()` failed the biology check because MFCL's missing-catch code `-1` (fleet 12, step 265) was still in the data.

They are now the retained 15-fishery diagnostic model presented to WCPFC SC22 ("directional_moderate"): the same data and 15 fleets as `wcpo_bet_*`, length compositions of fleets 8-14 and weight compositions of fleets 1-4, 6, 7 and 15 weighted by `var_adjust`, four seasonal CPUE indices, 21 estimated selectivity slots and no priors.

* New `data-raw/generate-wcpo-bet-baseline.R` builds the model from `wcpo_bet_*` with the SC22 settings written out in the script (the SC22 scripts are not in opal; the settings were ported from the cache in opal-documentation, which the build never reads). It sets the `-1` to 0 and regenerates `opal_baseline.rda`.
* `opal_baseline_parameters` holds the stored SC22 estimates, so a refit from them converges at once.
* New dataset `opal_baseline_bounds` (`lower`, `upper` in the order of the estimated parameters): the SC22 bounds. Under opal's default bounds one selectivity slot moves past SC22's bound and the refit fails the harvest-penalty check, so the model ships with its bounds: `opal_fit(opal_update(x, bounds = opal_baseline_bounds))`. Three selectivity slots end on their bounds, which #288 accepts with a warning.
* `get_data("opal_baseline")` keeps its return shape; the bounds are documented in `?opal_baseline_bounds` and `?get_data`. `opal_obj(data, model = "baseline")` builds this model with `opal_baseline_map` and `opal_baseline_bounds` when no map or bounds are supplied, also after `opal_update()` gives it new parameters or `bounds = NULL`; anything supplied wins. `.resolve_bundled_model()` tells it from `wcpo_bet` by `n_index`. A bundled `model` name is validated once in `opal_obj()` (a typo is an error), `opal_obj(<opal_setup>, model = )` is refused like the other model inputs (`setup_argument`), and an equivalent map (any order, dims, omitted all-estimated blocks) keeps the bundled bounds.
* `wcpo_bet_*` stay the raw MFCL inputs, including the `-1` (documented in `?wcpo_bet_data`), so #242's `-1` restore stays tested on `wcpo_bet`.
* Docs: `R/data.R` and the Rd files, `_pkgdown.yml`, CONFIG-SPEC 8.1, 8.2 and 8.5, and the dev articles `baseline`, `bet`, `profile` and `lf_benchmark`. `profile` and `lf_benchmark` repeated the single catchability over `n_index`, which would build 16 with four indices.
* `tests/testthat/helper-benchmark.R`: the `bet_*` cases use `opal_baseline_bounds`, and the `bet` benchmark trajectory is regenerated. The `bet_*` rows of the committed `baseline.rds` are refreshed in this PR on a hosted runner (Intel Xeon Platinum 8573C, ubuntu-22.04, run 49798772430, via `dev/update-benchmark-baseline.R` for the `bet_*` cases only; the 91 other rows are unchanged), so the benchmark `memory` job should pass. The `timing-ab` baseline needs no change for the per-PR smoke profile; the full timing baseline is refreshed at the end of the milestone (after #319).

## Numerical impact

- [ ] No change to model output
- [x] Changes model output (described above)

The engine and the scientific contract are unchanged (still `opal_model_contract_v6`). The bundled bigeye model is a different model:

| | before | now |
|---|---|---|
| objective at the stored parameters | 1622411.97 (after a fit; at the start 3.6e9-scale B0) | 4087.164083 |
| quickstart fit | `log_B0` on its bound, `opal_check()` fails | with `opal_baseline_bounds`: 4087.164083, `opal_check()` passes |
| free parameters | 270 (`log_B0`, one q, 268 rdevs) | 294 |
| `fn()` / `gr()` | 5.7 / 10.8 ms | about 19 / 48 ms |

`bet_*` benchmark cases become about 4-6x slower, and `bet_fit` now starts at the optimum. The per-PR `timing-ab` smoke profile runs no `bet_*` case; the `memory` job does, against the refreshed rows (see above). Performance rationale: the fixture is a heavier, assessment-grade model by design; the full benchmark baseline is refreshed once at the end of milestone 1.

Data size: `data/opal_baseline_data.rda` is 3.2 MB (was 0.5 MB), from 1194 weight-composition samples.

## Tests

**Extended tests.** The quickstart refit and `opal_check()` of the bundled model (about 3 min) runs only with `OPAL_EXTENDED_TESTS=true`, through the new `skip_unless_extended()` helper in `tests/testthat/helper-skip.R`. The test-coverage workflow sets it, so every PR runs the refit once; R-CMD-check does not (it keeps its cheaper objective, report and bounds checks of the same model). The switch is documented in `.github/CONTRIBUTING.md`.

New `tests/testthat/test-opal-baseline.R`: the bundled model reproduces 4087.164083 at its stored estimates; a quickstart refit with its bounds stays at that objective and passes `opal_check()`. Every changed expectation is in the table in opal-sandbox `orchestration/opal-milestone-1/prs/321-wcpo-bet-baseline/notes.md`; none loosens a tolerance, removes an assertion or adds a skip.

## Contract

The adapter's identity (`identical()` data, parameters and map through #242's adapter, from the legacy record) holds for the new `opal_baseline` and for `wcpo_bet`. Rebuilding parameters from the tables after an edit is no longer bit-exact for `opal_baseline`'s `log_cpue_q`: the tables hold q = exp(log_cpue_q), so the recompute path returns `log(exp(log_cpue_q))`, up to 6 ulps from the source for its four estimated values (the objective agrees to 1e-12). Two tests assert exactly that (`identical()` to `log(exp(source))`; no tolerance), and CONFIG-SPEC 5.12 and 8.5 say so.

Also: `LazyDataCompression: xz` in DESCRIPTION (the lazy-load data DB is now over 5 MB), and the built tarball grows by 2.5 MB (the weight compositions of the new model).

## Checklist

- [x] `devtools::check()` passes locally (see the report)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded
- [x] Backward compatibility considered, and any breaking change documented (NEWS)
- [x] Roxygen documentation regenerated if signatures changed

## NEWS entry (under the development version)

* `opal_obj()` now rejects a `model` that is not a bundled model name (`opal_fn_option` error), and `opal_obj(<opal_setup>, model = )` is refused like the other model inputs (`opal_setup_argument`). Objects saved earlier with another label still build and read.
* The bundled WCPO bigeye model (`opal_baseline_data`, `opal_baseline_parameters`, `opal_baseline_map`, and `opal_baseline`) is now the retained 15-fishery diagnostic model presented to WCPFC SC22, rebuilt by `data-raw/generate-wcpo-bet-baseline.R`, replacing the earlier profiling fixture (selectivities fixed at start values, unweighted compositions, one index; its quickstart fit put `log_B0` on its bound and failed `opal_check()`). The new `opal_baseline_bounds` holds its bounds and is needed to refit it: `opal_fit(opal_update(x, bounds = opal_baseline_bounds))`. The parameters are the stored estimates; the objective is 4087.164083; MFCL's missing-catch code `-1` in fleet 12, step 265 is set to 0. `fn()` and `gr()` are about 4-6 times slower. `wcpo_bet_*` are unchanged (raw MFCL inputs).

Part of milestone "Configuration contract and stage 1a" (#321).
