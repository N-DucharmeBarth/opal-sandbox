# 338 cleanup: accepted design (2026-12-18 08:20)

The worker's design message, as accepted by the orchestrator, followed by the
rulings and amendments. Base: fork `dev` 361e3e9; worker branch
`338-milestone-1-cleanup`.

No exported signature changes. Defaults unchanged. All new conditions use
`.opal_abort(id, text)`, so the class is `opal_<id>`.

## A. #338

**A1 message wording** (`.opal_catch_observation_warning()`,
`.opal_validate_catch_observations()`, R/opal-validation.R). `invalid_catch$kind`
stays "non-finite" for all four values; columns unchanged. Non-finite cells are
split by value into two groups:
* NA, NaN, +Inf: "... The model cannot be evaluated with this value / these values."
* -Inf: "... -Inf is treated as no catch for the whole fleet, which changes the model."
* When both groups are present, the warning is two separate strings, in that
  order. The `opal_data_catch_invalid` error is one message with the two
  sentences in the same order and wording. Both still end "give the cell(s) a
  finite catch, or 0 for no catch".
* The warning is still emitted whatever the check decides, and still fails
  `catch_observations_valid` for all four values.

**A2 duplicates** (`.opal_read_check_args()`, R/opal-io.R). The printed snippet
drops entries by index (positions taken before renaming), then sets
`names(args)` to the resolved names of the kept entries. The snippet is the same
for `list(p = NULL, prof = "log_B0")` and `list(r = TRUE, ri = FALSE, intern = TRUE)`.
`eval(parse(text = <printed snippet>))` runs without error on both and yields an
object. Message structure and `opal_makeadfun_unsupported_args` unchanged.

**A3.** `opal_from_fit()` of an `opal_fit` calls `.opal_read_check_args(x, "<source>")`
before conversion, with the same remedy text as `opal_read()`. `source` is
`"readRDS(file)"` for opal_read; for opal_from_fit/opal_save it is
`"<the legacy fit object>"` (snippet starts from `y <- x`). So
`opal_save(legacy_fit_with_profile_args, f)` and `opal_from_fit(...)` end in the
"recover its configuration ... drop the entry" advice, not "Rebuild the object
without it." `opal_read()` keeps one check (no double check).

**A4 (user decision: validate on every evaluating path).**
`.opal_validate_catch_observations(x$data)` (class `opal_data_catch_invalid`,
same text as in opal_obj) also runs in:
1. `opal_build()`, both branches (so `opal_fit()`, sampling and anything that builds);
2. `opal_profile()`, once, up front, before the loop (every path fails with the same classed error);
3. `opal_read(rebuild = TRUE)`, before building.

It does NOT run in `opal_read(rebuild = FALSE)`, `opal_update()` without `data`
(priors, lambdas ...), `opal_diagnose()`, `opal_check()`, `opal_report()`,
`opal_rtmb()` or `summary()`. A stored -Inf object reads, diagnoses (check
fails, warning) and updates priors/lambdas; it fails to build, fit, profile and
rebuild-read with `opal_data_catch_invalid`.

**A5.** In `.opal_diagnose_report()`, `target` is 0 for cells of kind "negative"
and "negative-changes-fleet"; `max_relative_catch_error` compares the engine's
zero removal for both. `passes` unchanged ("negative-changes-fleet" still fails
`catch_observations_valid`). ?opal_diagnose @details updated.

**A6.** opal_baseline still holds -1 in catch (warns only, kind "negative").
opaka and io_yft are clean: `catch_observations_valid` TRUE, `invalid_catch` 0
rows, `warnings` character(0). No bundled data change.

## B. Rename
`"dirichlet_multinomial_saturating"` becomes `"dirichlet_multinomial_linear"`
(SS3 CompError 1; concentration n x theta x p; effective n = (1 + n theta)/(1 + theta)).
Still reserved: using it gives the same reservation error with the new name,
`stage = "not scheduled"`, id `stage_distribution`. Docs state that
`"dirichlet_multinomial"` is the saturating form (CompError 2, effective n =
n(1+theta)/(n+theta)). The old name is no longer reserved: it is an unknown
distribution (no deprecation).

## C. Classed errors and messages
* `opal_obj()`: `parameters$log_cpue_q` of length not 1 and not `data$n_index`
  (checked when parameters are supplied and n_index >= 1) errors with class
  `opal_obj_index_q_length`: "`parameters$log_cpue_q` has length <k> but
  `data$n_index` is <n>; give one value per index." A length-1 value is
  recycled (no error). Raised before the runtime is built.
* `opal_obj()` / `opal_update()` / `opal_build()`: supplied bounds whose length
  does not match the active `object$par` error with class `opal_bounds_layout`
  (replacing the unclassed "Stored bounds do not match `opt$par`."). Text names
  the counts and the estimated parameters (first 5 and how many more) and
  points to get_bounds(). Same class for the data-frame form when the length is
  the problem. "Stored bounds are invalid." (NA or lower > upper) unchanged.
* `opal_read()` recovery hint resolves aliases via `.opal_stored_model(m)`
  ("WCPO-BET", "OPAL_BASELINE"); the snippet stays runnable (tested by eval).
* `opal_check()` (fit scope): the failure line reads "max free-parameter
  gradient ..."; `metrics$hessian_error` recorded for any `.opal_hessian_pd()`
  error; with a positive definite Hessian, an estimability error that is not
  "gradients are high" no longer triggers the BLAS probe (`metrics$blas`
  absent). A passing check stays passing.
* `summary.opal_obj` @return names `at_bounds` (docs only).
* `opal_read(rebuild = TRUE)` builds the runtime once at
  `options(opal.runtime_cache_size = 0)`.
* `weights()` with a zero-length vector: message must not show `c(ll = NA)`;
  class unchanged.

## D. Docs
`?opal_data` and argument docs: "`year` is the integer calendar year;
within-year timing is `month` (1-12) or `season`; NA for annual data. Never a
model step or fractional year (1992.25). `opal_config(dt, year_start_month)`
maps calendar time to model steps." A "Time in opal" paragraph. README quick
start: `newton_steps = 5L` (default unchanged). Held backlog nits.

## E. Benchmark tooling
`dev/update-benchmark-baseline.R`: a case-subset run keeps the baseline's
top-level metadata; the AMD/Intel mix noted. A test that the runner sets
OPAL_BENCHMARK_LAYER.

## Orchestrator rulings and amendments
1. The `opal_build()` check is intended: a stored built -Inf object fails
   `opal_fit()` with `opal_data_catch_invalid`, and the message's remedy works
   for a stored object.
2. Class names `opal_obj_index_q_length` and `opal_bounds_layout` accepted.
3. New error ids are registered where the catalogue test expects them
   (CONFIG-SPEC §9; test-opal-setup-catalogue.R).
4. opal_build() mem_alloc and time measured for opaka and io_yft against dev.

## Corrections (08:30, from the spec test author against dev)
* A6: opal_baseline's data is clean on dev; the -1 catch is in wcpo_bet's data (fleet 12). wcpo_bet is the warning case; opal_baseline, opaka and io_yft are clean.
* A2: no class `opal_makeadfun_unsupported_args` exists on dev; existing behaviour kept, not tested by class.
