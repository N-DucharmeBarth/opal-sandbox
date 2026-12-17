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

## Fix check (9d8bdf1 on `tmp-319-review-fixes`, on top of b4c84fb)

Reviewer: the same session, 2026-12-17. Scope: diff `b4c84fb..9d8bdf1`, a
mutation check per fix, `test-benchmark-models.R`, and hosted run
50034069066 (`tmp-319-review-ab`, which is 9d8bdf1 plus a temporary
workflow). At 9d8bdf1, `test-benchmark-models.R` has 0 failures.

| finding | status | mutation check |
| --- | --- | --- |
| S1 HEAD-missing stops | fixed (`benchmark_base_skips()`, runner l.15-18) | revert → 2 failures. Caught. |
| S2 biology requirement | fixed: `biology()` is built only in `config()` and the table is per operation | revert (biology eager in the inputs again) → **0 failures**. Not caught (F1). |
| S3 NA split passes | fixed in `compare_to_baseline()`, plus a "Not comparable" note in the summary | revert → 1 failure. Caught. |
| S4 per-iteration split | fixed: `opal_setup()` is also traced, and the median covers bench's kept iterations | a) difference of medians instead of median of differences → **0 failures** (F2). b) `keep` ignored → 1 failure. c) `benchmark_kept_iterations()` always TRUE → **0 failures** (F2). |
| S5 CONTRIBUTING | fixed (six cases, R-side paragraph, skip rule, 25 cases) | – (see F4 for the step time) |
| S6 notes / pr-draft | not part of the fork diff; not re-checked here | – |
| N1-N4 | fixed (`benchmark_single_run_cases()`, `benchmark_full_case_set()`, the run URL in `hosted_artifacts`, more tests) | – |

Baseline: the results are `identical()` to b4c84fb's. The only metadata
change is `hosted_artifacts`, which gains run 50008904131.

### Question 1: which cases need `biology`
**Both statements are true, of different commits:**
* At b4c84fb, `benchmark_r_side_inputs("io_yft")` called `opal::biology()`
  eagerly for every io_yft case, so `io_yft_data` and `io_yft_legacy` needed it
  (the S2 finding).
* At 9d8bdf1, `biology()` is called only inside `config()`, which only the
  config, setup and build operations use.

**Verified by running the cases at 9d8bdf1** with `opal::biology` mocked to
`stop()` (load_all):
* `io_yft_data` and `io_yft_legacy` run;
* `io_yft_config` stops ("biology called").

The data sets match too: `io_yft_data` loads only `io_yft_obs`, and
`io_yft_legacy` loads only the three bundled lists, without `io_yft_obs`. The
new table is correct.

### New findings
* **F1 (should-fix, cheap): S2's code half has no test.** The table test only
  compares the table with itself. Fix: one test that mocks
  `opal::biology` to `stop()` (`local_mocked_bindings(.package = "opal")`)
  and runs `benchmark_r_side_operation("io_yft", "data")()`, about 0.5 s.
  Better, and still cheap: for each R-side case, mock every opal export
  outside its requirements to `stop()` and build its operation, so the table
  is checked against what the cases really call.
* **F2 (should-fix, cheap): S4's test cannot tell its fix from the old
  formula.** In the test's numbers, the median of the differences equals the
  difference of the medians:
  * totals (10, 11, 20), adapters (2, 3, 4): both give 8;
  * with `keep`: 10.5 - 2.5 = 8 again.

  `benchmark_kept_iterations()` is not tested at all. Fix:
  * use numbers where the two differ, for example adapters (1, 5, 9) and
    totals (10, 8, 20), where the median of differences is 9 and the
    difference of medians 5;
  * add a test of `benchmark_kept_iterations()` on a small fake bench result
    (a list column `time` of length 3, and `gc` with a `level0` column
    `c(0, 1, 0)`).

  The real path works: at 9d8bdf1, `opaka_setup` under `bench::mark()` gave
  adapter 0.061 s + validation 0.121 s, against bench's median of 0.182 s.
* **F3 (nit): the validation hooks no longer work as written.** The hook used
  for the gate checks (a7053c0, 197cb91) calls `trace("opal_setup")`.
  `benchmark_trace_adapter()` now traces `opal_setup` too, after the hook, and
  a second `trace()` replaces the first. A re-run of those hooks on 9d8bdf1
  would silently not slow anything. The gate itself is unaffected: real
  package slowdowns are inside `opal_setup()`. A future gate check should put
  the delay in the package (an R/ edit on the throwaway branch) or apply the
  hook after the adapter trace.
* **F4 (nit): CONTRIBUTING gives the step as "11–13 minutes" (twice).** Run
  50034069066 took 15.9 min. Write "11–16 minutes".

### Question 2: skipping the runner's inline unit tests
* **Per-layer warm-up and iteration choice:** acceptable without a unit test.
  The hosted runs show it (`io_yft_setup` takes one run per measure, about
  17 s including child start), and a mistake there costs time, not
  correctness.
* **The A/B NA-skip (`run-benchmark-ab.R:111-119`):** worth one cheap test.
  The hosted run does **not** cover it. Its BASE, 80a27ec, has the adapter,
  so no split value was NA. The only run through that path is the worker's
  local v0.2.1 run, made before 9d8bdf1 changed the block by adding
  `not_comparable`. Fix: move the condition into a helper,
  `benchmark_ab_skip_metric(case, metric, base, head)`, and test the four
  cases:
  * split NA → skip and record;
  * R-side `mem_alloc` NA → skip;
  * engine `mem_alloc` NA → not skipped;
  * `median_seconds` NA → not skipped.

  The alternative is to re-run the local v0.2.1 A/B at 9d8bdf1.

### Question 3: timing-ab headroom (recommendation for the user)
Run 50034069066 (one runner) took 15.9 min of the 20 min PR step limit:
* `io_yft_fn` and `io_yft_gr` took about 4.7 min each, against 3.0-3.3 min
  in the earlier runs. The extra time is mostly a slower runner, not the new
  cases.
* The setup cases took 3.8 min: `io_yft_setup` 2.9, `opaka_setup` 0.9.
* The margin is 4.1 min (20%). A runner 25% slower than this one would time
  out.

**Recommendation: keep both setup cases gated, and raise the PR step timeout
from 20 to 30 min in the same PR.** This is one expression in
`.github/workflows/benchmark.yaml:193`, and CONTRIBUTING's "20-minute PR
timeout" changes with it. Reasons:
* `io_yft_setup` is the case the issue was written for: about 7 s, 5 s of it
  in the adapter, and every validation rule adds to it. Option (a) drops that
  gate to save about 2.9 min, and keeps the 0.2 s Opakapaka case, which
  exercises less of the adapter.
* A timeout is not a wrong verdict, but it turns a PR red until someone
  re-runs it. The risk comes mostly from runner speed on cases that were
  already there; option (a) would cut the margin's exposure by only 2.9 of
  the 15.9 min.
* The no-hook CIs are narrow, 2-4% half-width, so `io_yft_setup` is a sound
  gate. The time is the only cost.

**Fallback.** If the user does not want the timeout changed, option (a) is
the safer default: gate only `opaka_setup` on PRs, and keep `io_yft_setup` in
the weekly and dispatched full profile. The user should then add a
`timing_profile: full` dispatch to the checklist of PRs that touch
`opal_setup()` or the adapter.

## Fix check 2 (PR 334: bb4c0ad → 89acf3f on `tmp-319-memory-fix`)

Reviewer: the same session, 2026-12-17. **Verdict: go for the code.** The
pr-draft needs a doc-only clean-up (G1) before its text goes into the PR body.

### Checks
* **Mutations.** Each change below was made on 89acf3f, and
  `test-benchmark-models.R` plus `test-performance-gates.R` were run.

  | mutation | result |
  | --- | --- |
  | (worker's) eager `biology()` in the inputs | 10 failures: caught |
  | (worker's) `filter_gc = TRUE` for R-side cases | 1 failure: caught |
  | (worker's) trace `stop()` a no-op | 3 failures: caught |
  | (own) `io_yft_setup` rounds back to 5 | 1 failure: caught |
  | (own) update-script refusal removed | 3 failures: caught |
  | (own) A/B skip of an absent split row removed | 2 failures: caught |
  | (own) runner no longer sets `OPAL_BENCHMARK_LAYER=timing-ab` | 0 failures (G3) |

  Unmutated: 385 expectations, 0 failures, 1 skip (the benchmark run), 3.4 s.
* **Baseline.**
  * 172 rows. The 136 rows from upstream `dev` are `identical()`, and every
    other row is one of the 36 R-side rows. The keys are the same as at bb4c0ad.
  * Only R-side values changed. Allocation is the same, within 1%; peak RSS
    went up (for example `io_yft_data` 7.1e7 → 1.95e8, `opaka_build`
    1.1e7 → 1.2e8). This matches the script-versus-test-run difference the
    commit message describes.
  * Top-level metadata: only `hosted_artifacts` and `measurement_runs`
    changed. Run 50008904131 was replaced by 50118805517.
  * `measurement_runs` entries 1-2 are identical. Entry 3 (`b73adb4`) was
    replaced by the update-mode run (`89b9fd5`, run 50118805517, job
    memory).
* **Refusal path.**
  * `OPAL_BENCHMARK_CASES=io_yft_setup` and `=opaka_fn,io_yft_setup`: the
    script stops before measuring, with the message naming the memory job's
    update mode. `baseline.rds` is unchanged (same md5).
  * With no selection, it leaves out the 8 R-side cases (18 cases, with a
    message).
  * An engine-only selection passes through.
* **Hosted runs on the same tree** (`tmp-319-run3`, which differs from
  89acf3f only by two tmp workflows):
  * memory, compare mode (`OPAL_BENCHMARK_UPDATE=false`): run 50134848380
    passed;
  * timing-ab: run 50134848151 passed, step 14.8 min against the 30 min limit.
* **No package code changed** (R/, man/, DESCRIPTION, NAMESPACE untouched).

### Findings
* **G1 (should-fix, doc-only): `pr-draft.md` is garbled.** On
  `claude/opal-milestone-1-319-r-side-benchmarks` (03b2dc5) it has:
  * two "Verification" sections;
  * a stray line starting `Performance rationale:` followed by a fragment of
    the "What changes" bullet, and "What changes" bullets repeated after it;
  * stale statements: "16.8 min (limit 20 min on PRs)", "+24.6%", "Baseline
    rows measured at harness commit 4a64d07" (the rows now come from run
    50118805517 at 89b9fd5), and "11.4 and 12.6 min ... 20 min limit".

  The final `Performance rationale: not applicable (no change to package
  code ...)` is correct and enough: the package code is unchanged, so no
  `performance-accepted` label is needed. Fix: keep one "What changes", one
  "Verification" (current runs: 50023515010 gate check, 50134848151 and
  50134848380, timeout 30 min, 7 rounds), the rationale line once, and NEWS.
  Remove the stray line, which a reader could take for the rationale.
* **G2 (nit).** The replaced `measurement_runs[[3]]` lists `cases` as all 25
  cases of the update-mode run, but only the 36 R-side rows were merged from
  it. A field such as `merged_cases` would say so. Optional.
* **G3 (nit).** `Sys.setenv(OPAL_BENCHMARK_LAYER = "timing-ab")` in
  `benchmark_ab_main()` has no test. `benchmark.yaml` sets the same variable
  for the timing-ab job, so it only matters for local runs.
