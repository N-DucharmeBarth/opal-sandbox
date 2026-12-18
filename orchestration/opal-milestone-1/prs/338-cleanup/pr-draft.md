# Milestone 1 cleanup: catch validation, recovery advice, composition reservation rename (#338)

Closes #338.

The cleanup PR of milestone 1: the follow-ups of the 0.2.3 release review (#338), the held review nits, the rename of the reserved composition distribution and a few small classed errors. No engine change; no bundled fit changes.

## What changes

**Catch validation and messages (#338)**
* The non-finite catch message is worded per value. NA, NaN and `+Inf`: "cannot be evaluated". `-Inf`: "is treated as no catch for the whole fleet, which changes the model". Both groups present give two warnings (and one error text with both sentences). The error names the way out for a stored object, `opal_update(x, data = )`.
* Catch validation (class `opal_data_catch_invalid`) now also runs wherever new values of the model are evaluated with stored data. **Refusing:** `opal_build()` and so `opal_fit()`, `opal_mcmc()`, `opal_jitter()`, `opal_multistart()`, `opal_grid()` and `opal_project()`; `opal_profile()` (once, before any point, whatever `prior_mapped_only` is); `opal_read(rebuild = TRUE)`; for a legacy `opal_fit`, `opal_read()`, `opal_from_fit()` and `opal_save()`. **Not refusing (inspection):** `opal_read(rebuild = FALSE)`, `opal_diagnose()`, `opal_check()`, `opal_report()`, `opal_rtmb()`, `opal_osa()`, `opal_catchability()`, `opal_data_weights()`, `summary()`, the `plot_*()` functions, `project_selectivity()` (selectivity only) and `opal_update(priors = , lambdas = )`. The error says how to correct the cells: `opal_update(x, data = )` for an `opal_obj`; for a legacy fit, whose estimates belong to the invalid catch, correct `x$data$catch_obs_ysf`, rebuild it unfitted with `opal_obj()` and fit it again.
* `max_relative_catch_error` compares `"negative-changes-fleet"` cells with 0, as it does the warning-only cells. `passes` does not change.
* `.opal_read_check_args()` drops the unsupported `makeadfun_args` entries by position, then renames the rest, so two abbreviations of one argument (`p` and `prof`) no longer drop the wrong entry; the printed snippet runs. Later entries naming an argument already named (`r` and `ri`) are dropped with a note.
* `opal_from_fit()` (and so `opal_save()` of a legacy fit) gives the same recovery advice as `opal_read()`.

**Reserved composition distribution.** `"dirichlet_multinomial_saturating"` is now `"dirichlet_multinomial_linear"` (SS3 `CompError 1`, concentration n x theta x p). `"dirichlet_multinomial"` is documented, in `?weights` and CONFIG-SPEC, as the saturating form (`CompError 2`). Unreleased, so no deprecation.

**Classed errors and messages**
* `opal_obj()` and `opal_update()`: `opal_obj_index_q_length` when `length(parameters$log_cpue_q)` is neither 1 nor the engine's index count (`data$n_index`, or the largest CPUE index when that is higher).
* `opal_bounds_layout`, raised when the object is built (`opal_build()`, so `opal_fit()`; the layout is known only then), for supplied bounds whose length is not the number of estimated parameters or a data frame in another order, naming the parameters.
* The `opal_read()` recovery hint resolves model labels with `.opal_stored_model()` (so `"WCPO-BET"` and `"OPAL_BASELINE"` keep their model) instead of an inline lowercase list.
* `opal_check()` names "the free parameters" in the failure line, as the passed line does; the Hessian-test catch is documented as taking any error of `.opal_hessian_pd()`.
* `summary.opal_obj()` `@return` describes `at_bounds`.
* `opal_read(rebuild = TRUE)` builds the runtime once at `opal.runtime_cache_size = 0`.

**Docs.** `?opal_data` and the argument docs state that `year` is the integer calendar year, within-year timing is `month` or `season` (NA for annual data), never a model step or a fractional year, and that `opal_config(dt, year_start_month)` maps calendar time to steps; a "Time in opal" paragraph and a quarterly example; a one-line note in the verb examples. The README quick start passes `newton_steps = 5L` so it passes `opal_check()` (the default is unchanged).

**Left for later** (stay in the backlog): #244 review 3 test gaps (the `verb_form_reset` wording and N1/N2 are already fixed on dev), the #242 Copilot re-review nits (unequal `init` on a shared element; spec row placement), #279 N2 comment reflow, #246 test message noise, and the #246 DQ about a kept dispersion row. Done: #242 review 3 N1 (objective level after `weights(multinomial)`, CONFIG-SPEC), N3 (a random flag on a fixed row is ignored) and N4 (section 8.4 wording); N2 was already fixed on dev.

**Tooling.** The benchmark baseline's top-level metadata names the CPU models of the runs it combines (hosted runners mix AMD and Intel); a test that `dev/run-benchmark-ab.R` sets `OPAL_BENCHMARK_LAYER`.

## Performance

`opal_build()` and `opal_obj()` run one scan of the catch array and one length check more. Medians of two runs each (this container; `bench::mark`, setup and build of the benchmark's `opaka` and `io_yft` configurations), dev 361e3e9 versus this branch:

| Case | dev time | branch time | dev mem_alloc | branch mem_alloc |
|---|---|---|---|---|
| opaka `opal_setup()` | 0.215 s | 0.218 s | 14.7247 MB | 14.7247 MB |
| opaka `opal_obj()` | 8.0 ms | 7.5 ms | 1.3895 MB | 1.4127 MB |
| opaka `opal_obj()` + `opal_build()` | 0.792 s | 0.832 s | 225.472 MB | 225.482 MB |
| io_yft `opal_setup()` | 6.65 s | 6.93 s | 1644.930 MB | 1644.935 MB |
| io_yft `opal_obj()` | 35.6 ms | 34.2 ms | 9.5669 MB | 9.5669 MB |
| io_yft `opal_obj()` + `opal_build()` | 12.25 s | 12.42 s | 28461.43 MB | 28461.52 MB |

No change beyond the run-to-run noise in time; memory differs by at most 0.09 MB (0.0003%) on the largest case.

## Tests

* `test-spec-338-*.R` and `helper-spec-338.R`: written from the specification by a second session (fork `tmp-338-spec-tests`, 970f7be), then trimmed for time. They cover every item above.
* `test-cleanup-338.R`: the `opal_data_weights()` non-finite guard and the recovery-note names. `test-benchmark-models.R`: the `cpu_models` metadata.
* Edits to test-biological-validation.R, test-makeadfun-args-reserved.R and test-opal-setup.R for the new wording. The new files take about 27 s together; rows are in `_test-times.csv` (local timings, to refresh from the `test-times` artifact).
* `opal_update(data = , parameters = )` raises `opal_obj_index_q_length` as `opal_obj()` does (one helper).

## NEWS

* Invalid observed catch (NA, NaN or infinite) is checked wherever new values of the model are evaluated with stored data: `opal_build()` and so `opal_fit()`, `opal_mcmc()`, `opal_jitter()`, `opal_multistart()`, `opal_grid()` (which records the error per scenario) and `opal_project()`, `opal_profile()` and `opal_read(rebuild = TRUE)` reject it with `opal_data_catch_invalid`, and for a legacy fit so do `opal_read()`, `opal_from_fit()` and `opal_save()`. Reading, `opal_diagnose()`, `opal_check()`, `opal_report()`, `opal_rtmb()`, `summary()`, the `plot_*()` functions, `project_selectivity()` and `opal_update(priors = , lambdas = )` still work on such an object. The message says that `-Inf` is treated as no catch for the whole fleet, which changes the model, and that the other values cannot be evaluated, and how to correct the cells (`opal_update(x, data = )`; for a legacy fit, whose estimates belong to the invalid catch, correct `x$data$catch_obs_ysf`, rebuild it unfitted with `opal_obj(x$data, x$parameters, x$map, ...)` and fit it again). `max_relative_catch_error` compares `"negative-changes-fleet"` cells with 0.
* The recovery advice for a `makeadfun_args` entry that opal does not support drops the right entry when two abbreviations name one argument, and is given by `opal_from_fit()` and `opal_save()` of a legacy fit as well as by `opal_read()`.
* The reserved composition distribution `"dirichlet_multinomial_saturating"` is renamed `"dirichlet_multinomial_linear"` (SS3 `CompError 1`); `"dirichlet_multinomial"` is the saturating form (`CompError 2`).
* New classed errors `opal_obj_index_q_length` (`parameters$log_cpue_q` of the wrong length) and `opal_bounds_layout` (supplied bounds that do not match the estimated parameters).
* `?opal_data` states that `year` is the calendar year and timing within it is `month` or `season`.
* The README quick start passes `newton_steps = 5L`.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KS7Gaei9BWqHi64q2
