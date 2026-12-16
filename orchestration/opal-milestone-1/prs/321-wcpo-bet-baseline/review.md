# #321 pre-PR review: `321-wcpo-bet-baseline` at `be9d425`

Reviewer: fresh Claude session (pre-PR tier), 2026-12-16. Base `upstream/dev` 249d89c.
Scope: the diff `upstream/dev...be9d425` (29 files), the worker's notes and
pr-draft, the issue draft and brief. I report only; nothing was pushed to the fork.

**Counts: 1 blocking, 6 should-fix, 6 nits, 4 design questions.**

Environment: R 4.6.2 (prebuilt `/opt/renv46`), branch installed into its own
library, `upstream/dev` installed separately to compare behaviour.

## Contract sweep (done first)

Every assumption the consumers make about the new fixture, with the input or
path used to break it, and the result. "Verified" means I ran it.

| # | Consumer | Assumption | Input or path tried | Result |
|---|---|---|---|---|
| C1 | engine via `opal_obj()`/`opal_rtmb()` | stored parameters + map give 4087.164083 | `opal_obj(opal_baseline_data, _parameters, _map)` | correct: 4087.1640834 |
| C2 | `data-raw/` builder | the script writes the stored data | reran it in a clean worktree (73 s) | data, parameters, map, bounds: **byte-identical** `.rda`; `opal_baseline.rda`: nll, gradient, max_gr, report, par_values identical, timing differs (expected). But see S1: the report it writes is not at the estimates |
| C3 | `opal_check()` | quickstart refit with `opal_baseline_bounds` passes | `opal_fit(opal_obj(..., bounds = opal_baseline_bounds), newton_steps = 5)` | correct: 4087.164, check passed, at bounds `par_sel[6]`, `[16]`, `[19]` |
| C4 | `opal_check()` | default bounds | `opal_fit()` from the stored estimates without bounds | check fails with the classed `opal_converged_at_bounds` warning (`par_sel[16]`, `[19]` at -7) and objective 4087.143: correct, and documented as the reason the bounds ship |
| C5 | `opal_obj(model = "baseline")` / `get_data("baseline")` | the bundled configuration is the SC22 model | `opal_fit(opal_obj(get_data("baseline"), model = "baseline"))` | **not the SC22 model**: 273 free parameters (default `get_map()`: no selectivity), default bounds; fit check fails (`max_gradient` 2.0e-3, "not converged"). See S3 |
| C6 | `.resolve_bundled_model()` dimension fallback | 15 fleets, 268 years, 95 lengths, 40 ages means `wcpo_bet` | edited copy (`d$lf_var_adjust[5] <- 1`) then `opal_obj(d, get_parameters(data = d))` | **unclassed error** "Initial objective or gradient is not finite." (one q for four indices). On `dev` the same steps give a finite objective. See S2 |
| C7 | bounds validation | bounds match the estimated set | `log_B0` mapped off, `bounds = opal_baseline_bounds` | unclassed `simpleError` "Stored bounds do not match `opt$par`" (pre-existing style) |
| C8 | bounds validation | names in parameter order | names reversed | unclassed error "not ordered like `opt$par`" (pre-existing) |
| C9 | bounds validation | `lower` and `upper` both present | `list(lower = ...)` | unclassed error (pre-existing) |
| C10 | bounds validation | start inside bounds | `lower[["log_B0"]] <- 14` | unclassed error "Initial parameters are outside the bounds" (pre-existing) |
| C11 | fixed tau 1e-8 | tau stays fixed | `log_cpue_tau` estimated (map `1:4`) | builds, `get_bounds()` gives -Inf/Inf, gradient ~1e-13 (flat): a correct result, but estimating it is degenerate. No action |
| C12 | `-1` missing-catch code | gone from `opal_baseline_data`, kept in `wcpo_bet_data` | inspected; #242 restore test on `wcpo_bet` | correct; the builder stops if the code moves (`stopifnot` step 265, fleet 12) |
| C13 | fleets with no composition samples | var_adjust of unsampled fleets is irrelevant | fleet 5 has neither LF nor WF; LF var_adjust 400 on 1-7, 15; WF 10000 on 5, 8-14 | recompute path returns 1 there; objective unchanged. Correct |
| C14 | index count other than 1 | `cpue_data$index` is the quarter | `table(index, (ts - 1) %% 4 + 1)` | exactly diagonal (67 per quarter): the cyclic assignment in the builder is right for this data |
| C15 | `opal_from_legacy()` record path | `identical()` data, parameters, map | four bundled models | correct (suite) |
| C16 | recompute path | parameters bit-exact | `cfg$legacy <- NULL` | `log_cpue_q` off by 6, 2, 4, 0 ulps (8.3e-17, 5.6e-17, 5.6e-17, 0); equals `log(exp(q))` exactly; objective differs by 4.5e-13 (from the index row order, the same with exact q). See S5 |
| C17 | print / summary | four indices, no priors | `print()`, `summary()` of built and fitted objects | correct |
| C18 | readers | four indices | `plot_cpue`, `plot_catch`, `plot_composition`, `opal_report`, `opal_catchability`, `opal_save`/`opal_read` | correct; `plot_cpue` warns "Unknown or uninitialised column: season" (pre-existing: Opakapaka does the same) |
| C19 | benchmark `bet_*` | trajectory inputs equal `benchmark_inputs("bet")` | `benchmark_operation("bet_trajectory"/"bet_report"/"bet_sdreport")`; memory layer | **error** "Benchmark trajectory inputs changed". See B1 |
| C20 | timing-ab against an older BASE | BASE has the datasets | `benchmark_missing_datasets()` with BASE lacking `opal_baseline_bounds` | `bet_*` skipped for that BASE (correct: the models differ anyway) |
| C21 | `baseline.qmd` | stored report = report at the stored estimates | ran its code (purled) on the same platform | **Overall: FAIL**, 9 of 13 checks over 1e-10. See S1 |
| C22 | `profile.qmd`, `lf_benchmark.qmd` | q has `n_index` entries | read; ran the `baseline-build` code | correct after the `rep()` removal; one stale sentence (N2) |
| C23 | `opal_globals()` / MCMC | no new globals | no R code path changed | n/a |
| C24 | seasonal-cpue inventory (`dev/seasonal-cpue/compare.R`) | `n_season == 1`, ts 1-268 | `bundled-inputs.csv` | unchanged and still true |

## Blocking

### B1. The stale `bet` benchmark trajectory breaks the benchmark `memory` job on this PR and on every weekly `dev` run (verified)

`tests/testthat/_benchmark/trajectories/bet.rds` still holds the old fixture's
inputs (`data`, `parameters`, `map`, 270 parameters). `benchmark_inputs("bet")`
now returns the new data plus `bounds` (`tests/testthat/helper-benchmark.R:139`),
so `benchmark_read_trajectory()` (`helper-benchmark.R:317`) stops for
`bet_trajectory`, `bet_report` and `bet_sdreport`.

* `.github/workflows/benchmark.yaml` job `memory` runs on `pull_request` and on
  the Monday schedule on `dev`, with `OPAL_BENCHMARK=true`, over every case except
  `io_yft_fit_evals`, with `stop_on_failure = TRUE`. The
  `performance-accepted` guard exists only in `timing-ab`.
* Reproduced: `OPAL_BENCHMARK=true OPAL_BENCHMARK_LAYER=memory OPAL_BENCHMARK_FULL_FITS=false OPAL_BENCHMARK_CASES=bet_makeadfun,bet_fn,bet_gr,bet_trajectory`
  with `test_local(filter = "benchmark-models")`: `FAIL 1` in
  "model performance stays within the explicit measured baseline", caused by
  `benchmark_read_trajectory`: "Benchmark trajectory inputs changed; explicitly
  regenerate .../bet.rds".
* Once the trajectory is regenerated, the memory gate still compares the `bet_*`
  allocations against the committed `baseline.rds` of the old, lighter model
  (plausible failure, not run: fn/gr cost 4-6x).

The notes' "the per-PR smoke profile is unaffected" is true of `timing-ab` only.

Fix: regenerate the trajectory in this PR (`Rscript dev/update-benchmark-trajectories.R bet`).
It is checked against the inputs, so it cannot wait for the end-of-milestone
refresh the way the timing baseline can. Then either refresh the `bet_*` memory rows
of `baseline.rds` (a memory-only refresh, which `test-benchmark-models.R:396` supports),
or have the user accept a red `memory` job until the milestone refresh and say so in the PR text.

## Should-fix

### S1. `opal_baseline$report` is not at the stored estimates, so `baseline.qmd` fails on an unchanged build (verified)

`data-raw/generate-wcpo-bet-baseline.R:265` calls `rep <- obj$report()` after
`timed()` (l.257-264) has evaluated `fn` and `gr` at 20 parameter vectors
perturbed by up to 1e-10. With no argument, `report()` uses the last of those, a
perturbed vector. Compared with `obj$report(obj$par)` the stored report differs
by: spawning biomass 2.2e-4, `number_ysa` 3.4e-6, `catch_pred_fya` 1.1e-6,
`lp_cpue` 3.5e-9, `hrate_ysfa` 3.2e-10. Running `dev/vignettes/baseline.qmd`'s code
on the same platform against the unchanged package prints
`Overall: FAIL` (9 of 13 checks over its 1e-10 tolerance), which defeats the
dataset's purpose. `R/data.R:309-312` says the report is at the stored estimates.
(`nll`, `gradient` and `par_values` are at the estimates: they are computed before
the timing.)

Fix: `rep <- obj$report(obj$par)` (or move it before the timing), regenerate
`data/opal_baseline.rda`, and add to `test-opal-baseline.R`
`expect_equal(obj$report(obj$par)$spawning_biomass_y, opal_baseline$report$spawning_biomass_y, tolerance = 1e-12)`
(it fails on the current data).

### S2. An edited copy of the bundled data now ends in a misleading, unclassed error (verified)

`R/get-data.R:97` (`.resolve_bundled_model()`) maps any data with 15 fleets, 268
years, 95 lengths and 40 ages to `wcpo_bet`. The new `opal_baseline_data` has
those dimensions and four indices, while `wcpo_bet_parameters` has one q and
`log_cpue_tau = -Inf`. So, for `d <- get_data("baseline"); d$lf_var_adjust[5] <- 1`:

* `get_parameters(data = d)` returns `wcpo_bet_parameters` (one `log_cpue_q`);
* `opal_obj(d, get_parameters(data = d))` fails in `opal_build()` with the unclassed
  "Initial objective or gradient is not finite.".

On `dev` the same steps give a finite objective (1868852): the old fixture had
one index. This is the usual "copy and edit the bundled model" path.

Fix: make the fallback tell the two apart (for example, `data$n_index == 4L` gives
`opal_baseline`, and an ambiguous shape gives the existing "Could not infer the
bundled parameter set" error), or have `opal_obj()` check
`length(parameters$log_cpue_q) == data$n_index` with a classed error. Add a test
for the edited copy.

### S3. `model = "baseline"` is no longer the bundled model, and its quickstart fit fails `opal_check()` (verified)

`opal_obj(get_data("baseline"), model = "baseline")` takes parameters from
`get_parameters()` and the map from the generic `get_map()`
(`R/opal-object.R:793`). That map estimates `log_B0`, the four q and the 268
deviations (273 parameters) and fixes all 21 selectivity slots at their
estimates. The bounds are the defaults. On `dev` this was the same model as
`opal_baseline_map` (270 parameters). Now `opal_fit()` of it stops at 4087.164
with `max_gradient` 2.0e-3 and `opal_check()` fails ("not converged"). The
PR text says the bundled model passes `opal_check()`, which holds only for the
explicit map and bounds. `test-opal-object.R:417` uses this path, and so do
users of `get_data()`.

Fix (choose one): let a bundled `model = "baseline"` resolve `map = opal_baseline_map`
and `bounds = opal_baseline_bounds` when they are not supplied, or say in
`?get_data`, `?opal_baseline_data` and the PR text that `model = "baseline"` builds a
reduced model (selectivity fixed) that does not pass `opal_check()` with the
quickstart settings.

### S4. `test-opal-object.R`: the `-Inf` assertions moved onto a copy and lost the save/read coverage (verified by reading and grep)

`tests/testthat/test-opal-object.R:410-431`. The old test saved and re-read the
bundled object with a fixed `-Inf` (`opal_save(x)`, `opal_read(rebuild = TRUE)`).
Now `x` has a finite tau, and the `-Inf` copy `y` is built (with an explicit map,
not the default-map path the old test used) but never saved. No other test
saves an object with a `-Inf` parameter (`grep opal_save tests/`). The table
row in notes.md says the save/read round trip is "unchanged on the bundled
model". That is literally true, but the `-Inf` case is no longer covered. The title
"bundled defaults retain valid fixed zero-variance parameters" is now false for
the bundled defaults. A bundled `-Inf` model cannot replace the copy:
`model = "bet"` does not build, because `wcpo_bet_data` has no length bins.

Fix: keep the copy, build it on the default-map path as well
(`opal_obj(data, zero)` with no map), add
`opal_save(y, path2); expect_equal(opal_read(path2, rebuild = TRUE)$identity, y$identity)`,
and retitle the test.

### S5. The `log_cpue_q` tolerance is confined correctly, but it is not "1 ulp", and an exact assertion is available (verified)

The tolerance applies to exactly one parameter of exactly one fixture:
`test-opal-legacy.R:128-136` (`model == "opal_baseline"`, `log_cpue_q` only; every
other parameter stays `expect_identical`) and `test-config-parameters.R:262-268`
(`name == "opal_baseline" && field == "log_cpue_q"`). Nothing else is loosened.

But the round-trip error is 6, 2, 4 and 0 ulps of q (absolute 8.3e-17, 5.6e-17,
5.6e-17, 0). It is about one ulp of `exp(q)`, not of q. The mean relative
difference is 6.6e-16 (3.0 eps; waldo's measure about 2.4 eps) against a
tolerance of 4 eps, so there is little margin. Moreover
`identical(out$parameters$log_cpue_q, log(exp(src$parameters$log_cpue_q)))` is
`TRUE`.

Fix: replace both tolerances with the exact statement
`expect_identical(out$parameters$log_cpue_q, log(exp(src$parameters$log_cpue_q)))`.
In `test-config-parameters.R`, check first that `legacy_engine_value()` gives the
same bits (plausible; I checked only the adapter). Then correct "an ulp off" in
the two test comments, notes.md and pr-draft.md.

### S6. Contract text (CONFIG-SPEC l.1214-1217 and l.1746-1748) is now false; proposed wording (verified against C16)

* l.1214-1217 (5.12), "for the four bundled models every conversion above
  round-trips bit-for-bit": false for `opal_baseline`'s `log_cpue_q`.
* l.1746-1748 (8.5), "every conversion of section 5.12 round-trips bit-for-bit
  for the four models, so the parameter list and map have no recompute
  exception": false. The PR edits the 8.5 table just above this sentence, so the
  section now contradicts itself.
* `R/opal-legacy.R:82-85` ("the lists are reproduced bit for bit"): still true,
  because it speaks of the record path, which is tested with `identical()` for all four models.
* l.1741 (`opakapaka`, `wcpo_bet`: "parameters round-trip bit-for-bit"): still true.

Proposed wording (do not edit here):

> 5.12: Products with `dt` are exact for `dt` = 1, 1/2, 1/4. For the four
> bundled models every conversion above round-trips bit-for-bit, except the
> catchability of `opal_baseline`: the tables hold `q = exp(log_cpue_q)` and the
> recompute path returns `log(exp(log_cpue_q))`, which for its four estimated
> values is up to 6 ulps (8e-17) from the source. Identity of the adapter does not
> rely on these conversions: the legacy record restores the lists bit for bit
> (section 8.4).

> 8.5: Parameter lists: with selectivity in engine slots, every conversion of
> section 5.12 round-trips bit-for-bit for the four models except
> `opal_baseline`'s `log_cpue_q`, which the recompute path returns as
> `log(exp(log_cpue_q))` (up to 6 ulps off; the objective agrees to 1e-12). The
> map has no recompute exception.

Also add the row `opal_baseline | parameters: log_cpue_q | up to 6 ulps | exp()/log() of an estimated q`
to the 8.5 exceptions table.

## Nits

* N1. `data-raw/generate-wcpo-bet-baseline.R:51`: "NA slots keep the
  `wcpo_bet_parameters` values" contradicts l.55-57 (the fixed slots are written out
  because they are *not* those values).
* N2. `dev/vignettes/profile.qmd:89`: "The priors are already included in the
  baseline data." The new model has no priors.
* N3. `test-opal-baseline.R:52` counts the at-bounds warning by message text.
  The warning is classed `opal_converged_at_bounds` (`R/opal-lifecycle.R:506`), so
  match the class. `expect_gte(at_bounds, 1L)` could also assert the three slots
  (`par_sel[6]`, `[16]`, `[19]`, from `metrics$at_bounds`), which the notes and docs
  state.
* N4. `test-opal-legacy.R:77-86`: the new unsampled-fleet check (`out == 1`) applies
  to all four models but compares only against 1, not the source. For the other three
  models add `expect_true(all(src$data[[field]][!keep] == 1))`, so that they stay as
  strict as before (today their sources hold 1 there, so nothing fails).
* N5. pr-draft.md cites #292 for accepting slots at bounds; the code, the test and
  the issue use #288.
* N6. Size: nothing in the new data is redundant for a consumer. The 2.5 MB comes
  from the five WF arrays (`wf_obs_in`, `_data`, `_flat`, `_prop`, `_ints`: 1.9, 1.9,
  1.9, 1.9 and 1.0 MB uncompressed). The engine reads them, and the adapter's
  `identical()` contract covers every field, so none can be dropped without
  changing the data list. In `opal_baseline.rda`, `report$sel_fya` (1.2 MB uncompressed) is
  read by no consumer: `baseline.qmd` compares the other fields, and the file was
  2.1 MB before. Optional to drop. `LazyDataCompression: xz` is needed: the
  check is clean with it (see below).

## Design questions (DESIGN.md §2, 6, 7, 8; not blocking)

* D1. Bounds live outside the configuration: `opal_from_legacy()` takes no
  `bounds`, so SC22's bounds cannot become the parameter table's bound rows
  (DESIGN §5, parameters table: "init, bounds, estimate, prior"). CONFIG-SPEC 8.1
  now says they are "not an adapter source". Should the legacy import take `bounds`
  (written as rows, restored bit for bit), so that the one bundled model that needs
  them carries them into stage 1a configurations and stage 4's regenerated
  bundled data?
* D2. Should a bundled model be data, parameters, map and bounds as one unit
  (`get_data("baseline", include_parameters = TRUE)` gaining `map` and `bounds`)?
  That would settle S3 structurally.
* D3. `bet_fit` now starts at the optimum, so it no longer measures the cost of a
  fit (noted for #319 in notes.md). Agreed. #319 should decide before the
  milestone refresh.
* D4. The recompute path groups the index table by index while the source
  interleaves four indices by step. The engine does not depend on row order
  (objective equal to 4.5e-13), but the row order of residual outputs after an
  edit differs from the original. Is that worth a line in DESIGN §6 (row order
  is not part of the contract)?

## Item checks

1. **No weakened assertions.** I checked every row of the worker's table
   against the diff:
   * `legacy_recompute_exceptions$opal_baseline` to `character()`: stricter
     (every field at 1e-12). Correct.
   * var_adjust split: a re-derivation, at the same 1e-12; see N4.
   * `legacy_index_order()`: a re-derivation. `order()` is stable, so
     single-index models are unchanged; the record path still compares
     source order (`cfg$data$indices$month`).
   * priors `%||%`: equivalent.
   * Mirror count `2L + sum(!is.na(others))` = 21: derived from the source map. I
     checked the arithmetic (fleet 1 slot 1 and fleet 2 slot 1 are the two
     removed or replaced; 19 others remain).
   * Month order: a re-derivation.
   * `log_cpue_q` tolerance: confined to exactly that parameter and fixture (S5).
   * `test-opal-object.R`: S4.

   No new skips. The new `skip_on_cran()` in `test-opal-baseline.R` is on a new
   3-minute refit. No dropped expectations other than those moved in S4.
2. **Reproduction.** I reran the builder (73 s) in a clean worktree of `be9d425`.
   The objective is 4087.164083. `opal_baseline_{data,parameters,map,bounds}.rda`
   came out byte-identical; `opal_baseline.rda` differs only in timing, apart
   from S1.
3. **Scope.**
   * `LazyDataCompression: xz`: correct and needed.
   * `profile.qmd` and `lf_benchmark.qmd`: the `rep(q, n_index)` removals are
     right for four indices. I ran the `baseline-build` code. A dead guard
     remains at `lf_benchmark.qmd:76-77`, on `wcpo_bet_data`, which is harmless.
   * `baseline.qmd` is now a compare-only workflow and is fine apart from S1.
   * Tarball: 54,861,444 B here, against 52,323,021 B on base per notes (+2.54 MB).
4. **Contract text.** S6.
5. **Full suite and check.**
   * `NOT_CRAN=true OPAL_SOURCE_ROOT=/home/user/opal`, `testthat::test_local()`:
     **FAIL 0 | WARN 32 | SKIP 5 | PASS 11768** (1318 s). `test-opal-baseline.R`
     took 211 s.
   * There is no `test-opal-mcmc.R` at `be9d425` or on `dev`. The MCMC tests
     (`test-opal-object.R`, `test-converged-at-bounds.R`, `test-lambdas.R`,
     `test-model-weight-integration.R`) ran and passed.
   * The 5 skips are the usual ones (fresh-process loading, the `wcpo_bet`
     length-bin skip, benchmarks, two self-tests).
   * `R CMD build --no-build-vignettes` then `R CMD check --no-manual --ignore-vignettes`:
     **0 ERROR, 0 WARNING, 2 NOTEs**, both already on base (hidden `.renvignore`; `tail`/`head` not imported from utils). There is no data-size NOTE or WARNING with `LazyDataCompression: xz`. (`_R_CHECK_FORCE_SUGGESTS_=false`; the tests ran under check without `NOT_CRAN`.)

## Checked and clean

* `R/data.R`, the Rd files and `_pkgdown.yml`: all five datasets are documented and indexed.
* `get_data()` keeps its return shape.
* `helper-benchmark.R`: `bounds = NULL` falls back to `get_bounds()`, so the
  `opaka` and `io_yft` cases are unchanged. `benchmark_missing_datasets()` skips
  `bet_*` against a BASE without `opal_baseline_bounds`.
* `dev/update-benchmark-trajectories.R` passes the bounds.
* `helper-opal-data.R`: comment only.
* CONFIG-SPEC 8.1, 8.2 and the 8.5 table rows match the tests.
* The builder's `stopifnot` guards (the -1 position, map and fixed-slot shape,
  bounds names, objective to 1e-5) are sensible.
* No leaks in the new tests: no options, environment variables, RNG or files.
  `.opal_test_cache` is used as in the sibling tests.
