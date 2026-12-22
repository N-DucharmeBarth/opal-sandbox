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

## Fix check (2026-12-16): `be9d425..20387e4` (fork `tmp-321-review-fixes`)

Scope (review tiers): the fix diff and the callers it touches, a mutation check, and the
touched test files. Commits: a8267b2 (S1-S6, N1-N5) and 20387e4 (B1, the
regenerated `bet` trajectory). Fix head installed into its own library; `dev` (249d89c) in another.

**Result: all findings are fixed, apart from B1's memory rows, which the PR text routes to the user. One new should-fix (F1) is on the S3 fix.**

### Per finding

| Finding | Fix | Check | Status |
|---|---|---|---|
| B1 trajectory | `bet.rds` regenerated (294 parameters, 69 events) | `identical(trajectory$inputs, benchmark_inputs("bet"))` TRUE; `benchmark_validate_trajectory()` replays all 69 events exactly here; `benchmark_operation()` of `bet_trajectory`, `bet_report` and `bet_sdreport` runs; local memory layer `FAIL 0` | fixed |
| B1 memory rows | not refreshed; the PR text now says the `memory` job is red for `bet_*` until the milestone refresh | item 4 below: partly refuted | **user decision** |
| S1 report | `obj$report(obj$par)`; `opal_baseline.rda` regenerated; new test | the purled `baseline.qmd` code: `Overall: PASS`, every check 0.00e+00. Mutation (old `.rda`): the new test fails 3 expectations | fixed |
| S2 detection | `n_index` rule in `.resolve_bundled_model()`; new test | edge cases below. Mutation (old `get-data.R`): the test fails 2 expectations and errors | fixed |
| S3 `model = "baseline"` | bundled map and bounds when parameters, map and bounds are all defaulted; new test | precedence below. Mutation (old `opal-object.R`): the test fails 3 expectations | fixed, see F1 |
| S4 `-Inf` save/read | both the default-map and the explicit-map copies are built, saved and re-read; retitled | passes. Test-only change: reading confirms that `y` holds `-Inf` and goes through `opal_save()`/`opal_read(rebuild = TRUE)` | fixed |
| S5 q tolerance | `expect_identical(rebuilt, log(exp(source)))` in both tests | passes. It is exact: `log(exp(q))` differs from `q` for 3 of the 4 values, so the assertion cannot pass trivially | fixed |
| S6 contract text | CONFIG-SPEC 5.12 and 8.5 reworded, plus an 8.5 table row | matches the proposal and C16 | fixed |
| N1-N5 | comment, `profile.qmd`, class-based handler and `expect_setequal` on the three slots, source check for the other models, #288 in pr-draft | read | fixed |
| N6 | no change (optional) | n/a | n/a |

### Item 1: the S3 default path

What wins over the bundled defaults (fix head):

| Call | Free parameters | Bounds |
|---|---|---|
| (a) `opal_obj(d, model = "baseline")` | 294 | SC22 |
| (c) the same with `bounds = b2` | 294 | `b2`: supplied bounds win |
| map supplied (the new test) | as supplied | `get_bounds()`: a supplied map wins |
| (f) `opal_update(x_a, data = d2)` | 294 | SC22: parameters reset to default, so the rule applies again |
| (g) `opal_save(x_a)`, `opal_read(rebuild = TRUE)` | 294 | SC22; identity equal |
| (b) `opal_obj(d, opal_baseline_parameters, model = "baseline")` | **273** | default |
| (d) `opal_update(x_a, parameters = p2)` (`log_B0` + 0.01) | **273** | default |
| (e) `opal_update(x_a, bounds = NULL)` | 294 | **default** |

Other bundled models: the new branch runs only when
`.resolve_bundled_model(model)` is `opal_baseline`. `opal_obj(get_data("opaka"), model = "opaka")`
stops with the same error on `dev` and on the fix head ("Prior name and parameter index
disagree in prior 2", pre-existing). `model = "bet"` cannot build on either: `wcpo_bet_data`
has no length bins. Their behaviour is therefore unchanged.

#### F1 (should-fix, verified): whether the SC22 configuration is used depends on where the parameters came from, not on the model

`R/opal-object.R:787-813` sets `bundled_baseline` only when `x$parameters` is
`NULL`. So:

* (b) supplying the bundled parameters themselves gives the reduced model. This is
  documented in `@param model`, but surprising.
* (d) giving the default SC22 object a new start, the natural way to time or check a
  real fit from a perturbed start (notes.md suggests one for #319), silently drops
  the 21 selectivity slots and the SC22 bounds. `opal_update()` resets the map and
  bounds whenever the parameters change (`R/opal-lifecycle.R:50-70`).
* (e) `opal_update(x, bounds = NULL)` keeps the SC22 map but restores the default
  bounds. That is the combination whose refit fails `opal_check()` (C4).

Fix, either:

* Key the rule on the model. When `x$configuration$model` resolves to `opal_baseline`
  and the map is not supplied (origin default or unresolved), use `opal_baseline_map`,
  provided the parameters have the bundled shape; when the bounds are not supplied
  and the map is the bundled one, use `opal_baseline_bounds`. Add tests for (b), (d)
  and (e).
* Or keep the rule, and say in `?opal_obj`, `?opal_update` and `?opal_baseline_data`
  that any change to parameters or bounds through `opal_update()` falls back to the
  generic map or bounds.

### Item 2: the S2 `n_index` rule

Tested with `.resolve_bundled_model(data = )` on the fix head:

| Input | Result |
|---|---|
| `dev`'s old `opal_baseline_data` (no `n_index`), edited | `wcpo_bet`, as on `dev` |
| `wcpo_bet_data` (`n_index` NULL), edited | `wcpo_bet` |
| `n_index` 4 as a double | `opal_baseline` |
| `n_index` 3 (the new test), `c(4L, 4L)` or `NA` | the existing unclassed "Could not infer the bundled parameter set" error |

Correct. The unedited lists are still caught by `identical()` first.

### Item 3: B1

Covered in the table above.

### Item 4: can the `bet_*` rows of `baseline.rds` be refreshed outside CI?

**Partly refuted.** The memory layer ran here with `OPAL_BENCHMARK_UPDATE=true` on the
fix head, for every `bet_*` case and, as a control, for the unchanged `io_yft_makeadfun`,
`io_yft_fn` and `io_yft_gr`. Compared with the committed CI baseline (ubuntu-22.04, EPYC 9V74):

* Control (io_yft, unchanged model):
  * all three tape sizes, `structural_bytes` and `mem_alloc_bytes` of fn/gr: **identical** to CI;
  * `mem_alloc_bytes` of makeadfun: within 0.003%;
  * `peak_rss_bytes`: −11%, −11% and +9%.
* bet (new model) against the committed rows:
  * tape sizes ×3.52-3.74 (+252% to +274%, matching the worker);
  * `structural_bytes` ×1.00-1.08;
  * `mem_alloc_bytes` of makeadfun and sdreport ×1.033, of fn/gr ×1.087;
  * `peak_rss_bytes` ×1.88-2.57;
  * `bet_fit` counts and allocations are path metrics, which the gate records but does not compare across runners.

So the deterministic rows (tape sizes, structural and allocated bytes: 29 of the 35
gated `bet_*` rows) can be measured faithfully here. Only `peak_rss_bytes` (6 rows) is
platform-dependent, and with the gate's 20% RSS tolerance a local value is not safe. The
worker's claim holds for peak RSS only. Two ways to refresh all 35 faithfully:

1. A hosted run on the CI runner type, as CLAUDE.md describes for long hosted runs.
   * Put a temporary push-triggered workflow on a `tmp-*` fork branch. It copies the
     `memory` job with `OPAL_BENCHMARK_UPDATE=true` and
     `OPAL_BENCHMARK_CASES=bet_makeadfun,bet_fn,bet_gr,bet_trajectory,bet_fit,bet_sdreport`,
     and uploads `benchmark-out/baseline.rds`.
   * Merge its `bet_*` rows into the committed `baseline.rds`, keeping the instruction
     rows and their provenance (`benchmark_merge_instructions()`; see
     `test-benchmark-models.R:396`).
   * About 10 minutes of runner time. The workflow never goes into the PR.
2. Or a hybrid: take the 29 deterministic rows from a local run like the one above and
   only the 6 peak-RSS rows from a hosted run.

Either way the `memory` job would then pass on this PR. Without it, it stays red as
pr-draft.md now says (tape +252-274%, peak RSS +88-157%, both over tolerance), and the
user has to accept that.

### Item 5: R CMD check and the touched tests

* Touched test files on the fix head (`test-config-parameters`, `test-opal-baseline`,
  `test-opal-legacy`, `test-opal-object`; `NOT_CRAN=true`, `OPAL_SOURCE_ROOT` set):
  **0 failed, 0 errors**, 1902 results, 1 skip (the fresh-process loading test, as before).
* `R CMD build --no-build-vignettes`: tarball 55,993,169 B, **+3.67 MB** on base
  (+1.13 MB since be9d425, from the regenerated `bet.rds`). Worth a line in the PR's data-size note.
* `R CMD check --no-manual --ignore-vignettes`: **0 ERROR, 0 WARNING, 2 NOTEs**, the same two as on base (`.renvignore`; `tail`/`head` not imported). Tests OK.

## Fix check 2 (2026-12-16): `20387e4..0c32ea4` (fork `tmp-321-review-fixes`)

Commits:

* 702494f: F1.
* eb14244: the `bet_*` rows of `tests/testthat/_benchmark/baseline.rds`, from hosted run
  49798772430 on `tmp-321-memory-baseline`.
* 0c32ea4: the baseline's metadata.

Scope: the diff, its callers, a mutation check for F1, and the touched test files.
Fix head installed into its own library.

**Result: F1 is fixed, and the baseline refresh is correct and complete. No new findings; one optional nit (M1).**

### 1. F1: the rule is keyed on the model

`R/opal-object.R:791-818`: the rule applies when `x$configuration$model` resolves to
`opal_baseline` and the parameters have the bundled layout
(`.opal_has_baseline_shape()`: same names and lengths). A map that is not supplied is
then `opal_baseline_map`. Bounds that are not supplied are `opal_baseline_bounds` only
when the map is identical to the bundled one. Probed on the fix head:

| Case | Free parameters | Bounds | Map origin, bounds origin |
|---|---|---|---|
| (a) `opal_obj(d, model = "baseline")` | 294 | SC22 | default, default |
| (b) bundled parameters supplied | 294 | SC22 | (was 273) |
| (c) bounds supplied (`log_B0` upper 21) | 294 | supplied: upper 21 | , supplied |
| (d) `opal_update(a, parameters = p2)` | 294 | SC22 | (was 273) |
| (e) `opal_update(a, bounds = NULL)` | 294 | SC22 | (was default bounds) |
| (f) `opal_update(a, data = edited)` | 294 | SC22 | |
| (g) supplied map, `log_B0` off | 293 | `get_bounds()` | supplied |
| (g2) (g), then `opal_update(parameters = p2)` | 293 | `get_bounds()` | map kept (supplied) |
| (h) supplied bounds | 294 | supplied | , supplied |
| (h2) (h), then `opal_update(parameters = p2)` | 294 | supplied (upper 21 kept) | , supplied |
| (h3) (h), then `opal_update(control = )` | 294 | supplied | |
| (i) bundled map supplied, no `model` | 294 | `get_bounds()` | consistent: the rule needs the model |
| (j) `model = "baseline"`, map `get_map(p)` | 273 | `get_bounds()` | supplied map wins |
| (k) `model = "baseline"`, another layout (one q) | 270 | `get_bounds()` | no bundled map |
| (m) `opal_save()`, `opal_read(rebuild = TRUE)` | | | identity equal |

* **294.** 294 is `log_B0` (estimated, and absent from `opal_baseline_map`) plus the 293
  free levels of `opal_baseline_map`: 4 q, 21 selectivity slots and 268 deviations. It is
  the same as `length(obj$par)` of the build from the explicit data, parameters and map.
* **Supplied wins.** A supplied map, bounds or parameters with another layout always win.
  `opal_update()` keeps a supplied map and supplied bounds across later updates of the
  parameters or control.
* **Other bundled models.** The `opakapaka` path gives the same pre-existing error as on
  `dev`. The `tryCatch()` around `.resolve_bundled_model()` makes an unknown model name
  fall through to the generic path, as before.
* **Mutation.** Restoring `R/opal-object.R` from 20387e4 makes the new F1 test fail
  5 expectations; the other tests in the file still pass.

### 2. `baseline.rds` rows (be9d425 against 0c32ea4)

136 rows before and after, with the same columns (`case`, `metric`, `value`, `units`)
and types. **None added and none dropped.**

* **The 91 non-`bet_*` rows are byte-identical**, and in the same order.
* **Of the 45 `bet_*` rows, 44 changed and 1 is unchanged.** The unchanged one is
  `bet_fn structural_bytes` (56, re-measured to the same value). That is the row
  missing from the worker's count: 44 + 91 + 1 = 136.
* The 44 changed rows:
  * `median_seconds` (6 cases);
  * `mem_alloc_bytes` (6);
  * `peak_rss_bytes` (6);
  * `structural_bytes` (5);
  * `tape_inputs_size`, `tape_opstack_size` and `tape_values_size` (6 each);
  * `bet_fit` `fn_evals`, `gr_evals` and `iterations` (1 each).
* The deterministic rows (tape sizes, structural bytes, the fn/gr/trajectory/sdreport
  allocations) equal my local measurement on the fix head exactly. The makeadfun and
  fit allocations are within 0.003%.
* The run's `source_md5` matches the current harness and every `opal_baseline_*.rda`.
  Its `git_sha` 1c27b29 is the throwaway branch's commit. F1 changes no code that the
  benchmark measures: the harness calls `MakeADFun()` directly.

### 3. Metadata (0c32ea4)

* **What changed.** The top-level metadata is identical to be9d425's except
  `hosted_artifacts`, which gains the hosted run's URL. The new `measurement_runs` holds
  the old metadata unchanged (`identical()`) and then the bet-only run's.
* **The coverage test.** `test-benchmark-models.R:318-350` reads `opaka_count_measurement$measured`
  and the names `git_sha`, `R`, `platform`, `packages`, `source_md5` and
  `instruction_measurement`. All are still present, and the test passes.
* **The next full refresh.** `dev/combine-benchmark-baseline.R` (the full refresh at the
  end of the milestone) writes the new memory artifact's metadata as the top level, then
  sets `memory_measurement`, the instruction metadata and `hosted_artifacts`. So it
  replaces all of this cleanly and drops `measurement_runs`, which is right for a full
  refresh. `dev/update-benchmark-baseline.R` appends to `measurement_runs`, which also
  works.
* **M1 (nit, optional).**
  * The top level still describes the old AMD EPYC run (`git_sha` eee199a, `cpu`,
    `source_md5` of the old fixture), while 44 rows come from `measurement_runs[[2]]`.
    A reader of the top level alone is misled. A one-line `metadata$note`, or a
    `partial_refresh` field naming the `bet_*` rows and run 49798772430, would say so.
  * The root cause is pre-existing. `dev/update-benchmark-baseline.R`'s partial path
    replaces the top-level metadata, which is why eb14244 lost
    `opaka_count_measurement`/`memory_measurement` and 0c32ea4 had to restore it by hand.
    Worth an issue, not this PR.

### 4. Will peak RSS flake across runner CPUs (20% limit)?

Unlikely, on the evidence available:

* **The gate.** Peak RSS passes if it is at most baseline × 1.2, or less than 5 MiB above
  the baseline (`compare_to_baseline()`). Only increases fail; a lower value only prints
  the "improved" message.
* **A third CPU.** My container (Intel Xeon @ 2.10GHz, a third CPU model) against the new
  Xeon 8573C rows: `bet_*` peak RSS ratios 0.969, 1.042, 1.013, 0.977, 1.033 and 1.047.
  All 39 gated `bet_*` rows pass `compare_to_baseline()` against the new file.
* **Across vendors.** For the unchanged io_yft cases, my container against the AMD EPYC
  baseline gave −11%, −11% and +9% (fix check 1).
* **Status quo.** The other 91 rows, measured on AMD, are already gated on whichever runner
  the job gets, so mixed provenance is normal. The deviations seen so far (at most 11%)
  are inside 20%.

The remaining risk is a runner whose allocator or kernel gives more than 20% higher
VmHWM for the ~0.5-1 GB `bet_*` processes. I cannot rule that out without a second
hosted sample; one more `memory` run on the PR would show it.

### 5. Touched tests and R CMD check

* Touched test files on the fix head (`test-opal-baseline`, `test-benchmark-models`;
  `NOT_CRAN=true`, `OPAL_SOURCE_ROOT` set): **0 failed, 0 errors**, 219 results. One skip:
  the benchmark measurement itself, which needs `OPAL_BENCHMARK=true`. The baseline
  coverage test passes.
* `R CMD build --no-build-vignettes`: 56,001,374 B.
* `R CMD check --no-manual --ignore-vignettes`: **0 ERROR, 0 WARNING, 2 NOTEs** (the same two as on base). Tests OK.

## Fix check 3 (2026-12-16): the Copilot round on PR 324, `0c32ea4..3e0bcb0` (fork `tmp-321-copilot-fixes`)

The fix:

* `opal_build()` (`R/opal-object.R:817-822`) now takes the bundled bounds through
  `.opal_bundled_baseline_bounds(names(object$par))` (`R/get-data.R:133-139`). That
  keeps the entries of `opal_baseline_bounds` whose block name is in `object$par`, in
  order, so a block made random (absent from `object$par`) loses its bounds.
* The docs no longer tell users to pass `bounds` to `opal_fit()`, which rejects it for
  an `opal_obj`: "Use opal_update() to configure an opal_obj", `R/opal-fit.R` at the
  `legacy_args` check.
* Scope: the diff, its callers, a mutation check, the touched test file, the new
  example and R CMD check. Fix head installed into its own library.

**Result: the fix is correct for every input that builds. No should-fix; two doc nits
(R1, R2). The inputs it still rejects are rejected the same way before the fix, or fail
for memory before the bounds code runs.**

### Mutation

With `R/opal-object.R` restored from 0c32ea4, the new random-effect test errors (the
Copilot bug). The other 8 tests in `test-opal-baseline.R` pass.

### Which valid inputs could the fix reject or mishandle? (probed on the fix head)

Each case below ran in its own process with an 11-12 GB address-space cap.

| Case | Result |
|---|---|
| `random = "log_cpue_q"` | 290 bounds = the bundled ones minus `log_cpue_q`; `fn()` 4098.532936 (Laplace) |
| `random = "par_sel"` (block partly mapped off: 21 of 90 estimated) | **memory**: `bad_alloc` while taping the random-effect Hessian (classed text, `simpleError`). Uncapped it was OOM-killed at 12.9 GB RSS. The runtime fails before the bounds line, so the fix is not reached |
| `random = c("log_cpue_q", "par_sel")` (several blocks) | the same `bad_alloc` (the `par_sel` Hessian) |
| `random = "rdev_y"` | the same `bad_alloc` at the Hessian taping (12 GB cap), as the worker found with 16 GB. By reading: if it built, `object$par` would lack the 268 `rdev_y`, and the same name filter would keep the other 26 bounds |
| `random = "log_B0"` | 293 bounds = bundled minus `log_B0` |
| `random = "log_h"` (block fully mapped off) | 294 bounds, unchanged: the name filter has nothing to drop |
| random plus a supplied map identical to `opal_baseline_map` | the bundled path, 290 bounds |
| random plus a supplied map (`log_B0` off) | `get_bounds()`: 289 bounds, no `log_B0` or q. The supplied map wins |
| random plus supplied bounds of the right (290) layout | used as given (upper `log_B0` 21 kept) |
| random plus supplied `bounds = opal_baseline_bounds` (294) | unclassed "Stored bounds do not match `opt$par`" |
| supplied 294 bounds, then `opal_update(random = "log_cpue_q")` | the same error: supplied bounds are kept (origin `supplied`), so they no longer fit |
| `opal_update(y, random = character())` after random | back to 294 bundled bounds: the toggle works |
| `opal_update(y, random = NULL)` | "Invalid random-effect names.". Pre-existing: `dev` rejects `random = NULL` the same way (checked on Opakapaka); `character()` is the way to turn random off |
| `opal_save()` / `opal_read(rebuild = TRUE)` of the random object | identity equal |

**Assessment.**

* The name filter is right because RTMB makes a whole block random. Bounds names are
  block names, and the bundled path runs only when the map is identical to the bundled
  one. So the kept entries are exactly `object$par`'s, in order, and
  `.opal_normalize_bounds()` accepts them.
* The two rejections of supplied 294 bounds with random effects are the existing rule
  that anything supplied is used as given. `dev` behaves the same for any model whose
  supplied bounds stop matching after `random` changes. The fix does not cause them,
  but the new docs lead users into them (R1).
* The memory failures are engine limits: the Laplace Hessian over the full bigeye tape.
  They happen before the bounds are computed. The test's choice of `log_cpue_q` is the
  only random block that builds here.

### Docs against code

* `R/data.R:411-432` (`?opal_baseline_bounds`), `R/get-data.R:11-18` (`?get_data`),
  `R/opal-object.R:320-331` and CONFIG-SPEC 8.1 match the code. In particular,
  `opal_fit()` does take no `bounds` for an `opal_obj`.
* **R1 (nit).** `?opal_baseline_bounds` and `?get_data` tell users who build from the
  lists to call `opal_update(x, bounds = opal_baseline_bounds)`. With random effects that
  is the wrong layout, and gives the unclassed "Stored bounds do not match `opt$par`".
  Add a sentence:

  > With random effects, drop the random blocks' entries, for example
  > `keep <- !names(opal_baseline_bounds$lower) %in% random`, or let
  > `model = "baseline"` set the bounds.

  A clearer message for that error, naming the expected and supplied lengths, would
  help every model, but it is pre-existing and outside this PR.
* **R2 (nit).** `?opal_baseline_bounds`: "uses these bounds ... when you supply neither".
  The bounds are used whenever bounds are not supplied and the map is the bundled one,
  supplied or not. "With another map ... supply bounds of that layout" reads as required,
  but `get_bounds()` gives defaults then. Suggested wording:

  > ... uses these bounds when you supply none and the map is the bundled one (minus any
  > random-effect blocks); with another map, the defaults of `get_bounds()` apply unless
  > you supply bounds of that layout.

  The `@param model` text of `?opal_obj` could also mention the random-block subset.

### Example code as written

The new `\dontrun` example in `?opal_baseline_bounds` runs as written:

* `opal_obj(opal_baseline_data, model = "baseline")` builds with 294 parameters and 294 bounds.
* The list-built object with `opal_update(x, bounds = opal_baseline_bounds)` and
  `opal_fit(x, newton_steps = 5L)` reaches 4087.164083 (convergence 0, 128 s), with the
  expected converged-at-bounds warning for `par_sel[6]`, `[16]` and `[19]`.
* `opal_check()` passes.

### Touched tests and R CMD check

* `test-opal-baseline.R` (the only touched test file; `NOT_CRAN=true`, `OPAL_SOURCE_ROOT`
  set, including the refit): **9 tests, 57 results, 0 failed, 0 errors, 0 skipped**.
* `R CMD build --no-build-vignettes` then `R CMD check --no-manual --ignore-vignettes`:
  **0 ERROR, 0 WARNING, 2 NOTEs** (the same two as on base). Examples OK, tests OK.

## Fix check 4 (2026-12-17): the Gemini round on PR 324, `f5a5963..a3503a4` (fork `tmp-321-gemini-fixes`)

Scope: the diff, its callers, a mutation check for G1-G4 and G6, and the touched tests
(`test-opal-baseline`, `test-opal-object`, `test-benchmark-models`). Fix head installed
into its own library; objects for the backward-compatibility check were made with `dev`
(249d89c). I did not rerun the full suite or R CMD check (the worker ran both).

**Result: one should-fix (H1, a backward-compatibility regression from G2), three nits
(H2-H4). G1, G3-G6, N1 and N2 are correct.**

### Mutation check

Each fix was reverted on its own, and the touched test file run against the result:

| Reverted fix | Effect on the tests |
|---|---|
| G1 (`model` in the setup arguments) | the G1 test fails 1 expectation and errors |
| G2 (validation in `opal_obj()`) | the G2 test fails 6 expectations |
| G3 (`.opal_is_baseline_map()` back to `identical()`) | the G3 test fails 4 expectations |
| G4 (the dims condition) | the G4 test fails 2 expectations |
| G6 (bounds forwarded in `benchmark_child()`) | the G6 test fails 1 expectation (see H4) |

On the fix head: **51 tests, 584 results, 0 failed, 0 errors**. The 2 skips are the usual
ones: the benchmark measurement and the fresh-process loading test.

### H1 (should-fix, verified): G2 breaks objects saved with a non-bundled `model` label

`opal_build()` (`R/opal-object.R:809-810`) now calls `.resolve_bundled_model()` on the
stored `x$configuration$model` without the `tryCatch()`.

* **What `dev` accepted.** `opal_obj(data, parameters, map, model = <any label>)` was
  accepted when parameters were given. The `@param model` doc said "bundled configuration
  name", but nothing checked it, so a label like `"io_yft"` or `"custom"` could be saved.
* **What happens now.** Objects saved like that on `dev` (Opakapaka inputs, `model = "custom"`
  and `"io_yft"`) and read on the fix head behave as follows:
  * **Unbuilt:** `opal_read()` works, but `opal_read(rebuild = TRUE)`, `opal_build()`,
    `opal_fit()` and `opal_update(control = )` followed by a build all fail with
    "`model` must be one of: ...".
  * **Built:** read, rebuild, `opal_fit()` and `opal_update(control = )` work, because the
    early return skips the check. Any update that clears the build fails, for example
    `opal_update(bounds = NULL)` (or a change to data, parameters or map).
* **The documented recovery fails too.** `opal_read()`'s recovery message tells users to
  rebuild with `opal_obj(..., model = y$configuration$model, ...)` (`R/opal-io.R:166`),
  which is now rejected.

Fix: keep G2's validation where a user types the name, in `opal_obj()` (new objects; typos
are errors). In `opal_build()`, read the stored label leniently again, so that an unknown
label means "not the bundled baseline", as before. Either restore the `tryCatch()` there
only, or add a `.opal_bundled_model_or_na()` helper. Alternatively, drop or migrate unknown
labels in `.opal_obj_migrate()`. Add a test that builds an object whose stored
`configuration$model` is `"custom"`.

New objects with `model = "io_yft"` or `"custom"` are now rejected by design. NEWS should
say so, since `dev` accepted them.

### G2: model names and classing

These are accepted with explicit parameters: `"opal_baseline"`, `"baseline"`, `"opal"`,
`"opakapaka"`, `"opaka"`, `"wcpo_bet"`, `"bet"`, `"WCPO-BET"`, and `NULL`. Rejected:
`"io_yft"` and `"custom"` (see above), plus `character(0)`, `NA`, `1L` and
`list("baseline")`, which the new tests cover. No other caller in the package, its tests,
vignettes, `dev/`, `data-raw/` or the sandbox case studies passes a `model` outside the
accepted set: 13 calls use `"baseline"`, one `"opal_baseline"`.

**Should the error get a class in this PR? Yes: `opal_fn_option`.**

* **Why now.** G2 makes this error reachable from `opal_obj()` on every call that passes
  `model`. #245 classed exactly this kind of error, an unknown option value of an exported
  function, as `fn_option`, which is already in the CONFIG-SPEC section 9 catalogue
  (l.2026), so no new id is needed.
* **How.** In `.resolve_bundled_model()` use `.opal_abort("fn_option", ...)` for both
  branches (the new type guard and the unknown name), with an `fn` argument for the
  caller's name, defaulting to `"get_data"`. `opal_obj()` passes `"opal_obj"`. Following
  the catalogue's format, the text would be:

  > opal_obj(): `model` must be one of opal_baseline, opakapaka, wcpo_bet (or an alias: baseline, opal, opaka, bet); got 'basline'.

* **Tests that match the text.** `test-data-accessors.R:36` uses the regex
  `"model.*must be one of"`. `test-opal-baseline.R:177-181` uses
  `` "`model` must be one of" ``. Both still match if the text keeps
  `` `model` must be one of ``, so none breaks. Add `class = "opal_fn_option"` to the G2
  test.
* **The catalogue test.** `test-opal-setup-catalogue.R` checks catalogue ids against
  tests, and `fn_option` is already tested, so it does not change.

### G3: map identity, `.opal_is_baseline_map()`

Probed on the fix head:

| Map | Treated as the bundled map? | Correct? |
|---|---|---|
| `opal_baseline_map` itself | TRUE | yes |
| `log_cpue_q` with a shared level, `factor(c(1,1,2,2))` | FALSE | yes |
| `log_B0 = factor(NA)` (NA in a non-selectivity block) | FALSE | yes |
| `log_h` estimated | FALSE | yes |
| one `log_cpue_tau` estimated | FALSE | yes |
| `rdev_y` with one shared level | FALSE | yes |
| `par_sel` levels reversed (same partition, so the parameter order changes) | FALSE | yes: the bundled bounds would be in the wrong order. The build gets `get_bounds()` |
| the `rdev_y` block left out (all estimated) | TRUE | yes |
| `par_sel` rebuilt as `factor(as.integer(.))` | TRUE | yes |
| `par_sel` relabelled `a`-`u` in the same order | FALSE | conservative (H2) |
| `log_cpue_q` relabelled `a`-`d` | FALSE | conservative (H2) |
| `par_sel` with an unused extra level | FALSE | conservative |

* **Back to the bundled map.** `opal_update(x, map = opal_baseline_map)` on an object
  built with `get_map()` (bounds defaulted) gives 294 parameters with the SC22 bounds.
* **Bounds supplied earlier.** If the bounds were supplied for the earlier map,
  `opal_update(map = opal_baseline_map)` keeps them and fails with "Stored bounds do not
  match `opt$par`". This is the existing rule that supplied bounds are kept, the same on
  `dev` for any model. Not this PR.

**H2 (nit).** `.opal_canonical_map()` compares level labels as well as codes. A map whose
levels are only renamed estimates the same parameters, in the same order, but gets the
generic bounds, and then fails `opal_check()` (C4). Comparing codes, the NA pattern and
`nlevels()` would accept it. This is safe as it stands; worth a comment or the change.

### G1: setup objects

* `opal_obj(setup, model = "baseline")` is the classed `opal_setup_argument` error.
* `opal_obj(setup)` builds with 294 parameters and the configuration's bounds, not the
  SC22 ones, which is right: G1's point. Its `configuration$model` is `NULL`.
* `opal_update()` on the object from the setup (control, `bounds = NULL`, new parameters)
  builds each time with 294 parameters and generic bounds. That is consistent: there is
  no `model`, so no bundled bounds.

### G4, G5, G6, N1, N2

* **G4:** dims are now compared. A vector or transposed `par_sel` is not the bundled layout.
* **G5:** the CONFIG-SPEC 8.3 rows now include `B` where the bundled baseline has the
  field. The `cpue_data` row-order note names `opal_baseline`'s interleaving (matches D4),
  and the `setup_argument` row includes `model`.
* **N1:** the tempfile cleanup moved into `local()` with `on.exit()`.
* **N2:** `baseline.qmd` reads the checkout's `data/opal_baseline.rda` when there is one,
  and falls back to the installed dataset.

**H3 (nit).** `CONFIG-SPEC` 8.3 says "a bundled `model`" is a `setup_argument`, but G1
rejects any `model`, valid or not. Say "`model`".

**H4 (nit).** The G6 test's link to `benchmark_child()` is a text match
(`deparse(benchmark_child)` contains `bounds = state$inputs$bounds`), so it pins the code's
spelling rather than its behaviour. The behavioural parts (`benchmark_fit()` and
`benchmark_fit_starts()` keep to bounds) are good. An alternative is to call
`benchmark_child("opaka_fit", ...)` with a stub that records the bounds, but the text
match is acceptable for a harness file.

## Fix check 5 (2026-12-17): test time, `eb25e1d..5ac1705` (fork `321-wcpo-bet-baseline`)

Scope: no weakened assertions in `test-opal-baseline.R`, `test-opal-object.R` and
`test-opal-config.R` (commits a3de154 and 5ac1705). Mutations were run against both the new
tests and the old tests at eb25e1d.

**Result: two weakened assertions (W1, W2) and one gap that the old tests had too (W3).
No leak between tests, and the gated test is gated as described.**

### Runs

| Setting (the three touched files) | Result |
|---|---|
| `OPAL_EXTENDED_TESTS=false` | 64 tests, 635 results, 0 failed, 2 skipped, 2.7 min |
| `OPAL_EXTENDED_TESTS=true` | 64 tests, 641 results, 0 failed, 1 skipped, 5.5 min |

* **Only the refit is gated.** Without the switch, the skips are the quickstart refit and
  the pre-existing fresh-process loading test. With it, the refit runs and passes (the
  extra 6 results). It is the only use of `skip_unless_extended()`.
* **test-coverage.yaml.** It sets `OPAL_EXTENDED_TESTS: true` in the job's `env`.
* **A condition the PR doesn't state.** The refit test keeps `skip_on_cran()` as well, so it
  also needs `NOT_CRAN=true` under `covr::package_coverage()`. `r-lib/actions/setup-r@v2`
  (used by `setup-opal-env`) exports `NOT_CRAN=true` by default, so it should run
  (plausible, not verified from here). Check that the refit is not in the skipped list of
  this PR's test-coverage log.

### Item 1: every changed expectation against its replacement

| Old claim (eb25e1d) | Where it is asserted now | Same strength? |
|---|---|---|
| Objective 4087.164083 and `opal_baseline$nll`, on a fresh explicit-lists build | test 1, on the cached default-path build. The explicit-lists object is checked to have identical parameters and map; its data are the same object | yes: the same RTMB model |
| Report at the estimates; bounds contain the estimates | unchanged, on the cached runtime | yes |
| `model = "baseline"`: bundled map, SC22 bounds, origins, objective | cached build; objective in test 1 | yes |
| A supplied `get_map()` gives a build without the SC22 bounds (end to end) | `.opal_is_baseline_map(get_map(p), p)` is FALSE (helper only) | weaker, but see W3: the old end-to-end form did not catch the mutation either |
| F1 (b), bundled parameters supplied: 294 and SC22 bounds after a build | `.opal_baseline_model_p("baseline", p)` | yes in effect: `opal_build()` now calls this helper, which takes no origin argument |
| F1 (d), a new start: 294 and SC22 bounds after a build | real build of (d) | yes |
| F1 (e), `bounds = NULL`: 294 and SC22 bounds after a build | state (map kept, bounds `NULL`) plus the map helper | yes in effect: the same `opal_build()` branch as (d), through the helper |
| **F1: supplied bounds win at the build** (`lower[["log_B0"]] == 13` after `opal_build()`) | `opal_obj(..., bounds = b2)$bounds$lower[[1]] == 13` on the **unbuilt** object | **no: W1** |
| Random-effect bounds, built through `opal_obj()` and through `opal_update()`; full 294 on the fixed path | helper loop (`log_cpue_q`, `rdev_y`, `log_B0`) plus one real build with `log_cpue_q` | yes: `opal_update()` reaches the same `opal_build()` code |
| G3: four equivalent maps built end to end with SC22 bounds; one different map built without them | helper for every variant, plus one end-to-end positive (v1) | positives yes (item 4); negative helper only (W3) |
| G4 | unchanged, plus `.opal_baseline_model_p()` assertions | stronger |
| `test-opal-object`: the default build, finite `fn()`, save and read | on the cached build | yes |
| `test-opal-object`: fixed `-Inf` rejected without a map, built with the default map and with an explicit map, saved and read | moved to Opakapaka, all the same steps | yes (item 2). `identical(rep(-Inf, 4))` became `all(== -Inf)`, which drops the length check; immaterial |
| `test-opal-config`: calendars at dt 1, 1/2 and 1/4 on the quarterly bigeye data, with compositions and four indices | `wcpo_bet_data`: no compositions, one index | **no: W2** |

### W1 (weaker, verified by mutation): supplied bounds no longer checked after the build

The new F1 assertion reads the bounds of an unbuilt object, so it can only see what was
stored. The mutant `if (is.null(x$bounds) || bundled_baseline)` in `opal_build()` (bundled
bounds overwrite supplied ones) **passes all new tests and fails the old F1 test**.

Fix: assert after a build, which is one more real build, or one on an existing build:
`expect_identical(opal_build(opal_update(baseline_built(), bounds = b2))$bounds$lower[[1L]], 13)`.

### W2 (weaker, verified): the calendar test lost quarterly compositions and multiple indices

`test-opal-config.R:104`.

* **What was tested.** With `opal_baseline_data`, the quarterly-from-1952 part of the
  calendar test put 1762 composition timing rows (quarterly samples in annual, half-year and
  quarterly steps) and four indices through `opal_config()` and its round trip, at each dt.
* **What is tested now.** With `wcpo_bet_data` it has 0 composition rows and 1 index, and
  Opakapaka's compositions are annual, so they go the other way (into finer steps).
* **The cost of the old case.** About 3 s for `opal_data()` plus about 4.5 s per dt.

Fix: keep a slice of `opal_baseline_data`'s compositions, for example one length and one
weight fleet over a few years, and its four indices. That keeps the paths for about 1 s.

### W3 (gap, also in the old tests): no test catches a dropped map check

The mutant `bundled_baseline <- baseline_model` (bundled bounds whatever the map) **passes
the new tests and the old ones**. The old end-to-end negative (`get_map()`, or `par_sel`
all `NA`) is masked by the random-subset filter: with no `par_sel` in `object$par`,
`.opal_bundled_baseline_bounds()` drops those bounds, the lengths match, and the result is
"not the SC22 bounds" either way. So this is not a weakening, but the gap is real.

Fix: one end-to-end negative whose map still estimates `par_sel`, but another set (for
example one extra slot). Expect `get_bounds()` bounds; the mutant would error or misplace
bounds.

### Item 2: the moved tests

* **`-Inf` on Opakapaka.** It goes through the same `.opal_obj_parameters()` validation
  ("must be fixed"), the default-map path (`get_map()` with no map) and
  `opal_save()`/`opal_read(rebuild = TRUE)`. Nothing in that path is bigeye-specific.
* **The calendar test.** See W2: the same functions, but fewer branches exercised.

### Item 3: no leak between tests

* `baseline_built()` returns a list, and `opal_update()` returns modified copies. The new
  tests never assign into the cached object.
* In one session, I ran the cached runtime, then the gated refit
  (`opal_update(baseline_obj(), bounds = )` followed by `opal_fit()`). Afterwards the cached
  runtime's `par`, `fn(par)`, `env$last.par.best` and `report()` were identical to before.
  The refit's runtime does not share the cached environment.
* `obj$fn(obj$par)` and `obj$report(obj$par)` are called with explicit parameters in any case.

### Item 4: does the one end-to-end G3 build prove the helper matches RTMB?

**For v1, yes.** v1 (`get_map()` with the bundled `par_sel`, `log_cpue_q` 1:4 and `rdev_y`
1:268) is the structurally most different equivalent variant: every block is explicit, and
`log_B0` is absent. Its build gives 294 active parameters, and `.opal_normalize_bounds()`
accepts the SC22 bounds, which checks lengths and block order.

**For the other variants (reordered map names, `par_sel` dims, explicit `log_B0` level), by
argument, not by test:**

* RTMB orders the active vector by the parameter list's block order and the factor codes
  within a block. The map's entry order and dims do not affect it.
* `.opal_canonical_map()` compares exactly codes (plus labels) per block in parameter
  order. Equal canonical maps therefore give the same active vector.

This is sound. The negative side is W3.

### Verdict

Two weakened: W1 (supplied bounds after the build) and W2 (calendar coverage of quarterly
compositions and four indices). Both are cheap to restore. W3 is an older gap, worth one
negative build. Everything else is at the same strength or stronger.
