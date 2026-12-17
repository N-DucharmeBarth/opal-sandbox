# #319 R-side benchmarks: pre-PR review

Branch `319-r-side-benchmarks` (fork) at `b4c84fb`, base upstream `dev` `80a27ec`.
Diff `upstream/dev...b4c84fb`: `dev/run-benchmark-ab.R`, `dev/update-benchmark-baseline.R`,
`tests/testthat/{helper-benchmark.R,test-benchmark-models.R,test-performance-gates.R}`,
`tests/testthat/_benchmark/baseline.rds`. No package code changes.
Reviewer: Claude (Opus), 2026-12-17. Line numbers are at `b4c84fb`.

**Counts:** blocking 0, should-fix 6, nit 4, design questions 4.

## Blocking

None.

## Should-fix

### S1. A HEAD that lacks a case's export or data set skips the case silently
`tests/testthat/helper-benchmark.R:161-178`, `dev/run-benchmark-ab.R:15-21`.
`benchmark_missing_datasets()` returns rows for either library, and the A/B
runner drops every listed case. The harness comes from HEAD, so a missing
export or data set on HEAD is a harness or package bug, not an old BASE.
* **Failure scenario:** a PR renames or unexports `opal_setup()` (or drops
  `io_yft_obs`) but leaves the harness alone. Both gated setup cases are then
  skipped with a "Skipped cases" note, and `timing-ab` passes.
* **Verified:** a fake library pair with BASE exporting `opal_setup` and HEAD
  not gives `opaka_setup | head | opal_setup`. That case is skipped, not
  failed. The data-set half of this is pre-existing (#321), but this PR
  extends it to the two gated cases.
* **Not affected (checked):** a HEAD `opal_setup()` that throws is not
  masked. The export is present, so the case runs. `measure()` has no
  `tryCatch`, and `callr::r()` passes the child's error up, so
  `benchmark_ab_main()` stops and the step fails.
* **Fix:** in `run-benchmark-ab.R`, `stop()` when any `skipped$version == "head"`,
  and skip only BASE rows. Add a test with the fake libraries swapped.

### S2. The needed-exports table leaves out `biology` for `io_yft_data` and `io_yft_legacy`
`helper-benchmark.R:129-139` (table), `:186-201` (inputs).
`benchmark_r_side_inputs("io_yft")` always calls `opal::biology()`, for every
io_yft case. The table lists `biology` only for config, setup and build.
* **Failure scenario:** a full-profile A/B dispatched with `base_ref` between
  `e02a4df` (opal_from_legacy, 2026-12-14) and `1bfe8c2` (biology, #246,
  2026-12-15). Every io_yft data set and `opal_data`/`opal_from_legacy` are
  present, so `io_yft_data` and `io_yft_legacy` are not skipped. The BASE
  child then fails on `opal::biology` and the whole A/B errors instead of
  skipping.
* **Verified:**
  * `1bfe8c2^` exports `opal_data`, `opal_from_legacy`, `opal_obj` and
    `opal_config`, has `io_yft_obs` and has no `biology`.
  * Fake libraries with those exports leave both cases compared.
  * Smoke (PR) runs are not affected.
* **Fix:** build `biology()` only inside `config()` (lazily), or add
  `"biology"` to every io_yft R-side case. While there, `io_yft_legacy` does
  not need `io_yft_obs` (`benchmark_case_datasets()`). That harmless over-skip
  goes away if the inputs are built per operation.

### S3. The memory job fails once the internal adapter is renamed or removed
`helper-benchmark.R:253-259` (split), `:749-753` (`compare_to_baseline()`).
On a HEAD without `.opal_setup_inputs` (or one where `opal_setup()` no longer
calls it), the split is NA. `compare_to_baseline()` sets `valid = FALSE` for an
NA observation, and `pass <- valid & (...)` makes `adapter_seconds` and
`validation_seconds` fail, although they are "recorded, never gated".
* **Failure scenario:** DESIGN.md §8.1 calls the adapter temporary. The PR
  that removes or renames it fails the `memory` job with
  `opaka_setup adapter_seconds: NA vs baseline 0.087`, which says nothing
  useful.
* **Verified:** `compare_to_baseline()` on the committed `opaka_setup` rows
  with the split set to NA gives `pass = FALSE` for both split rows.
* **Fix:** in `compare_to_baseline()`, let a split metric with an NA
  observation pass (it is recorded). Or drop NA split values in
  `benchmark_child()` before they are returned. Add the NA case to the
  existing test.

### S4. `validation_seconds` subtracts medians of different iteration sets
`helper-benchmark.R:253-259`, `:626-629`.
* `median_seconds` is bench's median after `filter_gc = TRUE`.
* The adapter median uses `tail(seconds, length(measured$time[[1]]))`, and
  `measured$time` holds every timed iteration, including those bench filtered
  out.
* The two medians therefore cover different iterations. The difference is
  then clamped at 0, which hides a negative.
* **Failure scenario:**
  * In `opaka_setup` (3 timed iterations, some with a GC), the total comes
    from the non-GC iterations and the adapter median from all three.
    `validation_seconds` is biased low, or clamped to 0.
  * `io_yft_setup` is not affected: it collects garbage in every iteration,
    so bench turns filtering off.
* **Verified (bench semantics):** `bench::mark(..., iterations = 3, filter_gc = TRUE)`
  on an allocating expression gave `n_itr = 1` but `length(time[[1]]) = 3`.
  The size of the effect on the committed rows is not measured (plausible).
* **Fix:** take the adapter median over the iterations bench kept (rows of
  `measured$gc[[1]]` with no collections, when any remain). Or compute both
  totals from the traced iterations, by also tracing `opal_setup`.
  Mention in the summary that validation time is derived and means "setup
  minus adapter", not only validation.

### S5. CONTRIBUTING.md's benchmark section is now wrong
`.github/CONTRIBUTING.md:119-126, 168` (unchanged by the PR). It still says:
* PR timing has "four indicative cases" (now six: plus `io_yft_setup` and
  `opaka_setup`);
* the step takes "7–11 minutes" (the trimmed hosted runs: 11.4 and 12.6 min);
* the weekly suite has "17 cases" (now 25).

It does not describe the R-side cases, the skip rule for a BASE without a
function, the single cold run for `io_yft_setup` in `timing-ab`, or allocation
being NA there (gated by the memory job).
* **Failure scenario:** a maintainer who reads the docs to understand a
  `timing-ab` failure or a skipped case gets wrong numbers and no explanation.
* **Verified.**
* **Fix:** update the paragraph, and the case counts.

### S6. pr-draft.md and notes.md quote the pre-trim runs
`orchestration/.../319-r-side-benchmarks/pr-draft.md` ("Verification") and
`notes.md` ("Gate check", "CI time"). They cite:
* step time 16.8 min (pre-trim run 50017063861);
* the hook at +24.6% (run 50011148123, pre-trim code);
* "about +8 min".

The head `b4c84fb` was checked in run 50023515010 (`tmp-319-trim-exp`, the PR
head plus the hook and a matrix workflow):
* B-r1 / B-r2 (full smoke, no hook): step 754 s and 686 s against 533 s for
  the old smoke (S-r1), so +2.5 to +3.7 min. All gates passed.
  * `io_yft_setup`: ratios 1.02 and 1.00, CI upper 1.030 / 1.033.
  * `opaka_setup`: ratios 1.02 and 1.01, CI upper 1.083 / 1.038.
* B-hook: failed. `io_yft_setup` 1.26 (CI 1.255-1.280, +1.93 s; BASE 7.39 s
  unchanged), `opaka_setup` 9.79. Step 948 s.

**Verified** from the job logs. **Fix:** quote run 50023515010 in both files.
Add `tmp-319-ab-trim` and `tmp-319-trim-exp` to the branches the user should
delete; the notes list only three.

## Nits

* **N1** `dev/run-benchmark-ab.R:55`, `helper-benchmark.R:595-596`.
  `io_yft_setup` is special-cased by name in two files, and line 55 is
  about 120 characters. A helper (`benchmark_single_run_cases()`) used by
  both would keep the iteration count and the warm-up rule together.
* **N2** `dev/update-benchmark-baseline.R:17`. A full refresh run with
  `OPAL_BENCHMARK_FULL_FITS=false` lacks `io_yft_fit_evals`, so it counts as a
  subset and keeps the old top-level metadata (`git_sha`, `timestamp_utc`,
  `iterations`). Compare against the cases this run was asked for
  (`benchmark_cases()`), or warn. Plausible; the hosted refresh uses
  `FULL_FITS=true`.
* **N3** Baseline provenance.
  * #321 (0c32ea4) also added its run URL to the top-level
    `hosted_artifacts`. `benchmark_updated_metadata()` and this baseline
    don't: run 50008904131 is only in `measurement_runs[[3]]$workflow$run_url`.
  * The run's `git_sha` `b73adb4` exists only on `tmp-319-memory`, which is
    to be deleted. #321's `1c27b29` (on `tmp-321-memory-baseline`) has the
    same problem.
  * The memory layer at `4a64d07` behaves like `b4c84fb`, since the later
    changes are timing-ab only, but its `source_md5` for `helper-benchmark.R`
    no longer matches.
  * Suggest appending `run$workflow$run_url` to `hosted_artifacts` on a
    subset update, and one line in pr-draft naming the measured harness
    commit.
* **N4** Test gaps. The tests cover none of:
  * the A/B NA skip and `enforced = FALSE` for the split
    (`run-benchmark-ab.R:109-134`);
  * the warm-up and iteration choice per layer;
  * a HEAD-missing case (after S1).

  `benchmark_library_exports()` reads only one-name `export(x)` lines; an
  `exportPattern()` or multi-name line would cause a false skip. roxygen never
  writes those, so this is a comment at most.

## Design questions (DESIGN.md §2, 6, 7, 8)

* **D1 (§8.1, temporary adapter).** The split depends on tracing an internal
  that stage 1b is meant to remove. Should `opal_setup()` record its phase
  times itself (an internal timing attribute or option), so the split
  survives the adapter's removal? Or should the split be dropped with the
  adapter (then S3's fix is what's needed)?
* **D2 (issue scope).** The issue's problem statement also names the verbs and
  `prep_lf_data()` / `prep_wf_data()`. The proposed case list, and this PR,
  leave them out. Follow-up issue?
* **D3 (gate statistics).** With five pairs, the bootstrap CI under-covers.
  B-r1 gave `opaka_setup` a lower bound of 1.010 for identical package code.
  The gate fails only when the lower bound exceeds 1.10, so false failures
  need about 10% systematic drift; none were seen in 4 no-hook runs. Two runs
  cannot give a rate. The margin, not the CI, is what protects the gate.
  `opaka_setup` is 0.2 s, so more iterations there (for example 10 instead of
  3) would cost about 2 s per measure and tighten it.
* **D4 (cold vs warm).** `timing-ab` now measures `io_yft_setup` cold (one run,
  no warm-up), while the memory job and baseline measure it warm. On hosted
  runners the cold A/B medians, 6.2-7.4 s, are not slower than the warm
  baseline, 7.4 s, on another runner. So the first-call costs are small, and
  BASE and HEAD pay the same. But a HEAD change that adds a one-time cost (a
  lazily built cache) is gated in `timing-ab` and not in the memory layer.
  That is defensible (users pay it once per session), but it should be
  stated in CONTRIBUTING (S5).

## Checked and clean

* **Gate validity (item 1).**
  * Each measure runs in a fresh `callr` child, and rounds alternate
    BASE/HEAD, so there is no carry-over between cases or revisions.
  * The inputs and `opal_config()` run outside the timed call, so the cold
    run times `opal_setup()` plus its own first-call loading only.
  * No-hook CI half-widths for `io_yft_setup` are 2-4%, far inside the 10%
    gate.
  * The hook (`a7053c0`, and the `inject` file in `197cb91`) traces
    `opal_setup` only when the child's library is
    `OPAL_BENCHMARK_HEAD_LIBRARY`. The BASE medians did not move with it
    (7.39 s, in the range of the no-hook runs), so it fires on HEAD only.
* **Setup split on a BASE without the adapter (item 3).**
  `benchmark_trace_adapter()` returns NULL, the split is NA, the A/B skips NA
  split rows (`run-benchmark-ab.R:109-110`), and split rows are never
  enforced. Shown on v0.2.1 (`base-v0.2.1-ab-summary.md`).
* **Baseline integrity (item 4).** 172 rows = 136 old + 36 new:
  * The 136 old rows are `identical()` to `upstream/dev`'s, in the same order
    and with the same columns.
  * The new rows are 8 cases × 4 metrics, plus the split for the 2 setup cases.
  * The top-level metadata is identical except `measurement_runs`, which grew
    from 2 to 3 with the earlier runs kept.
  * The new run records git_sha, runner, run URL, CPU, cases (the 8 new
    ones), iterations 20 and `load_mode` installed.
  * `benchmark_updated_metadata()` matches 0c32ea4's rule for subsets (keep
    top, append run) and is tested.
* **Regular test time (item 5).** Benchmarks run only in
  `test-benchmark-models.R:433` behind `skip_if_not_benchmark()`. The new
  tests use fake libraries and pure functions. Without `OPAL_BENCHMARK`:
  `test-benchmark-models.R` 0.8 s and `test-performance-gates.R` 0.6 s,
  269 expectations, 0 failures, 1 skip (the benchmark test).
* **Contract sweep of the new harness code.**
  * `benchmark_operation_pattern()` keeps `io_yft_fit_evals` → `io_yft`,
    because the alternation backtracks.
  * Unknown operations still stop.
  * `benchmark_case_exports()` returns `character()` for engine cases.
  * `benchmark_updated_metadata()` handles NULL and history-less metadata.
  * `quiet()` muffles warnings and messages, not errors.
  * The `untrace` is skipped only when the child dies anyway.
  * Remaining breaks are S1-S4 and N2/N4.
* **Downstream.** Nothing else reads the baseline or the case list, apart from
  the benchmark scripts, the workflow and CONTRIBUTING (S5).
  `run-benchmark-instructions.R` uses its fixed four cases, so the new cases
  stay out of Valgrind. `combine-benchmark-baseline.R` is unaffected.
* **Full suite** (`NOT_CRAN=true`, `OPAL_SOURCE_ROOT` set, R 4.6.2, at
  `b4c84fb`): 78 files, 12106 expectations, 0 failures, 0 errors, 6 skips.
  Test time 991 s; slowest files `test-opal-baseline.R` 149 s and
  `test-opal-setup.R` 144 s. R CMD check was not re-run: the PR changes no
  package code, and the worker's check had 2 existing NOTEs.
