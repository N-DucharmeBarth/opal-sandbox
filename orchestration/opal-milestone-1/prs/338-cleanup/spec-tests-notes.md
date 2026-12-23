# 338 cleanup: spec test author notes (2026-12-18)

Fork branch `tmp-338-spec-tests` (head 84432ce, base upstream dev 361e3e9). Five
files `test-spec-338-{catch,makeadfun-args,rename,errors,docs}.R` plus
`helper-spec-338.R` (stored-object, snippet and bundled-object helpers). 55 tests,
about 50 s in all. Run on dev: 23 pass, 32 fail (every failure is unimplemented behaviour
unless listed under "dev failures that are not the feature").

Run: `Rscript run.R <opal checkout> tests/testthat/test-spec-338-<x>.R` with
`pkgload::load_all` (NOT_CRAN=true, OPAL_SOURCE_ROOT set).

## Failures on dev, by group
* A1 (4 tests): wording is still the one "cannot be evaluated" sentence for -Inf; one warning, not two.
* A4 (6): -Inf and NA cells in a stored object build, fit, profile and rebuild-read without `opal_data_catch_invalid`.
* A5 (1): a negative-changes-fleet cell is skipped, not compared with 0.
* A2/A3 (3): the printed snippet fails for both reproductions; legacy opal_from_fit()/opal_save() give no recovery advice.
* B (6): linear name is an unknown distribution; old name still reserved; spec and Rd unchanged.
* C index q (3), bounds layout (4): no classed errors.
* C opal_check (2): failure line says "max gradient"; the BLAS probe runs after a non-"gradients are high" estimability error with a PD Hessian.
* C summary Rd (1): no at_bounds in @return.
* D (2) and E (1): docs/README/benchmark script text not changed.

## Passing on dev (regression value only)
Per-value NA/NaN/Inf wording, A5 with a right prediction, A6 bundled data and opaka diagnosis,
opal_read check count, hint with label spellings, rebuild builds once (already true on dev), weights zero-length message
(already without `c(ll = NA)`), Hessian-error recording, BLAS probe runs when the Hessian is not PD,
`opal_data` rejects fractional years, benchmark_updated_metadata keeps the top-level metadata.

## Spec ambiguities found while writing (for the orchestrator)
1. **A6 says opal_baseline holds -1 in catch. On dev it does not**: `opal_baseline_data` has no invalid catch (#324 changed fleet 12, step 265 to 0); `wcpo_bet_data` holds the -1 (fleet 12, kind negative). Tests assert the dev facts.
2. A2 mentions class `opal_makeadfun_unsupported_args`; no such class exists, only the constant `.opal_makeadfun_unsupported_args` (the opal_read error is a plain error). Not tested as a class.
3. C opal_bounds_layout: for opal_obj() the check can only run when the runtime exists, so tests compose `opal_build(opal_obj(..., bounds = bad))`; same for opal_update(). If the worker raises it at opal_obj() time that also passes.
4. C opal_obj_index_q_length through opal_update(parameters = ) is inferred (the design names opal_obj() only).
5. C "the failure line": taken as the opal_fit(verbose = 1) closing line "check failed (max free-parameter gradient ...); see the warning". If the worker changed another line (opal_check's own error message), the test needs re-pointing.
6. E "benchmark runner sets OPAL_BENCHMARK_LAYER": only dev/run-benchmark-ab.R sets it today; the test asserts that and the AMD/Intel note in dev/update-benchmark-baseline.R. The instructions runner is not specified.
7. D held review nits (backlog items) and "verb examples" are not specified enough to test; not covered.
8. Time cost: `opal_diagnose()` on io_yft takes 27 s, opal_baseline's runtime 15-25 s, so io_yft and wcpo_bet are covered by data-level and build-guard tests (stored objects fail before a runtime is built), not by evaluation.
9. wcpo_bet has no `n_index` in its data, so the log_cpue_q rule is tested on opakapaka, io_yft and opal_baseline.
