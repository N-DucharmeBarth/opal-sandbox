# Gemini review of PR 334 (#319) at bb4c0ad (user-run, 2026-12-17)

Condensed by the orchestrator from the review the user pasted; the line numbers are Gemini's, at bb4c0ad.

## B1 (blocking): a biology() test runs the full io_yft pipeline in regular tests
test-benchmark-models.R:580-588 ("only the operations that use biology() call it") mocks `opal::biology` to stop, then runs these unmocked:
* `benchmark_r_side_operation("io_yft","data")()`: the full `opal_data(io_yft_obs)`;
* `"legacy"`: the full `opal_from_legacy(io_yft_data, ...)`;
* `"config"`: `opal_config()` builds the calendar, settings, timing and structure tables before forcing the lazy `biology` argument;
* `"setup"`: builds config a second time.

Effect: test_file takes 6.0 s with these lines against 2.0 s without (10.5 s cold under devtools::test()).
Fix: mock `opal_data`, `opal_from_legacy`, `opal_config` (forcing biology), `opal_setup` and `opal_obj` with `local_mocked_bindings()`, or mock `benchmark_r_side_inputs()` with 1-row fixtures. Test all five operations (data, legacy, config, setup, build) in under 0.02 s.

## S1: local A/B lacks OPAL_BENCHMARK_LAYER
dev/run-benchmark-ab.R:2-10, helper-benchmark.R:659-667, CONTRIBUTING.md:225-228.
* CI sets OPAL_BENCHMARK_LAYER=timing-ab (benchmark.yaml:93); the script does not. Locally, `memory` is TRUE (Rprofmem probe over 1.64 GB) and `warm` is TRUE (a warm-up run of io_yft_setup).
* Fix: `Sys.setenv(OPAL_BENCHMARK_LAYER = "timing-ab")` at the start of benchmark_ab_main(), and add the variable to CONTRIBUTING.md:228.

## S2: benchmark_updated_metadata()
helper-benchmark.R:861-864, 912-923; dev/update-benchmark-baseline.R:17-25.
1. Locally, without GITHUB_RUN_ID, benchmark_metadata() sets workflow$run_url to NA_character_. `!is.null(run$workflow$run_url)` is then TRUE, and NA is appended to hosted_artifacts. The test at test-benchmark-models.R:678 omits `workflow`, so it misses this.
2. A subset run including opaka_fit replaces opaka_fit's count rows, but keeps top$opaka_count_measurement from the old baseline. test-benchmark-models.R:351 then fails.
Fix: append only when the URL is a single non-NA, non-empty string. On a subset run with run$opaka_count_measurement, update top$opaka_count_measurement.

## S3: a HEAD without .opal_setup_inputs() is silent, then breaks the baseline tools
helper-benchmark.R:266-269, 316-319, 827-832, 935-954; dev/combine-benchmark-baseline.R:29.
* Rename `.opal_setup_inputs()` on HEAD:
  * the unit tests pass;
  * memory passes (compare_to_baseline() treats is.na(observed) as pass);
  * timing-ab passes (benchmark_ab_skips_metric() treats head NA like base NA).
* At a baseline refresh, results then hold NA values for adapter_seconds and validation_seconds, so benchmark_check_baseline() errors "Baseline rows must be unique, finite and non-negative", and test-benchmark-models.R:361 fails.
* Conversely, if the 4 split rows are missing from baseline.rds, benchmark_check_baseline() passes, but compare_to_baseline() then fails the split rows (baseline NA, observed finite).

Fix:
* emit the split rows only when the adapter trace exists;
* require the split metrics on *_setup exactly when `.opal_setup_inputs` exists;
* warn in timing-ab when head is NA and base is not;
* or allow NA split metrics explicitly in benchmark_check_baseline() and test :361.

## S4: filter_gc on R-side cases
helper-benchmark.R:660-686. opaka_setup's timed iterations have 0, 1 and 1 GCs; filter_gc then keeps only iteration 1, the first call through the trace() wrappers. io_yft_* have GCs in every iteration, so bench warns and does not filter. A HEAD that adds a little allocation flips BASE (filtered) and HEAD (unfiltered) discontinuously.
Fix: `filter_gc = !benchmark_is_r_side(case)`.

## S5: untested paths
Each of these passes all unit tests:
* breaking benchmark_trace_adapter() (wrong function name, or a broken timer);
* reverting b4c84fb (the single-run guard);
* reverting `memory <- !(benchmark_is_r_side(case) && layer == "timing-ab")` to TRUE.

Fix: fast tests of benchmark_trace_adapter() around a mocked opal_setup that calls .opal_setup_inputs. It records adapter and total, and stop() restores both bindings. Plus a test of benchmark_child("io_yft_setup", iterations = 1) with mocked benchmark_load, benchmark_operation and bench::mark, under the timing-ab and memory layers: timing-ab gives memory FALSE and one run with no warm-up; memory gives memory TRUE with a warm-up.

## S6: gate power and the CONTRIBUTING claim
helper-performance.R:1-22; run-benchmark-ab.R:120-121; CONTRIBUTING.md:378-384.
* With 5 rounds, a bootstrap draw selects one round at least 3 times with probability 5.8%, which is above 2.5%. So one noisy pair (ratio <= 1.10) can lift the lower bound below 1.10.
* Simulated:
  * false failures: 0% for CV <= 8%;
  * +2 s on io_yft_setup (7.4 s, +27%): detected 100% at CV 2%, 89.6% at CV 5%, 56.4% at CV 8%, and 62% with runner spikes;
  * on an 11 s runner (+18%): detected 40% at CV 5%.
* CONTRIBUTING says smaller slowdowns are caught by the daily instruction counts. That holds only for the opaka/io_yft fn and gr cases, not for the setup cases.
* Fix: correct the text, and consider 7 rounds for io_yft_setup alone (about +30-45 s).

## Nits
* N1, helper-benchmark.R:660/687: register adapter_trace$stop() with on.exit().
* N2, helper-benchmark.R:309-310: use pmax(0, (total - adapter)[keep]). proc.time() elapsed is not monotonic, and a negative value fails compare_to_baseline().
* N3, test-benchmark-models.R:504: the test reads the caller's OPAL_BENCHMARK_CASES. Unset it with on.exit() or withr::local_envvar(), as test-performance-gates.R:14-21 does.
* N4, four strings:
  1. CONTRIBUTING.md:124, "the unchanged memory suite": the suite grew from 18 to 26 cases and from 136 to 172 rows.
  2. CONTRIBUTING.md:135 and helper-benchmark.R:207-208, 657, 662 say "in the PR timing-ab". The single-run and no-probe behaviour applies to every timing-ab profile (weekly and manual too).
  3. helper-benchmark.R:129, "(opal_setup() is 0.2.2)": release 0.2.2 (main) does not export opal_setup(). dev's DESCRIPTION is simply still 0.2.2.
  4. run-benchmark-ab.R:25: the stop message "No timing case has its data sets in both libraries" should say "data sets or functions", as lines 20 and 168 do.

## Design questions (notes only)
1. Stage 1b removes the adapter. Should adapter_seconds be retired, or renamed (e.g. to inputs_seconds) and kept?
2. The R-side helpers branch only on io_yft and opaka. Use a per-model registry before bet or blue shark R-side cases arrive.
3. The smoke budget as models are added:
   * build each library's cfg once per run rather than in every round;
   * catch_method is pinned to "harvest_rate", so the Pope and continuous-F setup paths are not covered.
