# opal #177: committed-baseline peak-RSS tolerance (PLAN)

Status: **plan only, nothing implemented yet.** Issue:
[N-DucharmeBarth-NOAA/opal#177](https://github.com/N-DucharmeBarth-NOAA/opal/issues/177)
("Memory job: committed-baseline peak-RSS gate fails on runner noise (IO
yellowfin)").

* Base: opal `dev` at `69c7a09` (merge of #176).
* opal branch: `177-memory-rss-tolerance`, off `dev` (created in the local
  clone; it reaches opal as a `git am` series exported here, like #172/#174).
* Approach: the issue's option 1. Committed-baseline peak RSS gets a +20%
  limit; every same-runner A/B comparison (`timing-ab`) keeps 10%.

## Where the gate is today

`tests/testthat/helper-benchmark.R`, `compare_to_baseline()` (line ~519):

```r
peak_noise <- result$metric == "peak_rss_bytes" &
  result$observed - result$baseline < 5 * 1024^2
...
result$pass <- valid & (recorded | peak_noise |
                        result$observed <= result$baseline * (1 + tolerance))
improved <- valid & result$ratio < 1 - tolerance
```

Callers and their `same_runner` value:

| Caller | Comparison | `same_runner` | Effect of the change |
| --- | --- | --- | --- |
| `test-benchmark-models.R` (`memory` job) | HEAD vs committed `baseline.rds` | `FALSE` | peak RSS limit 10% -> 20% |
| `dev/run-benchmark-ab.R` (count rows, raw rows) | HEAD vs BASE, one runner | `TRUE` | none (10%) |
| `dev/run-benchmark-instructions.R` | instructions vs committed | `FALSE` | none (no RSS rows) |

So keying the wider limit on `metric == "peak_rss_bytes" & !same_runner`
changes exactly the `memory` job's RSS rows and nothing else.

## Patch 1: the gate

`tests/testthat/helper-benchmark.R`

1. New helper next to `benchmark_tolerance()`:

   ```r
   # Committed-baseline peak RSS varies about +/-10% between hosted runners
   # (#177), so it is a creep check at 20%; same-runner A/B keeps `tolerance`.
   benchmark_rss_tolerance <- function() {
     value <- suppressWarnings(as.numeric(Sys.getenv("OPAL_BENCHMARK_RSS_TOL", "0.20")))
     if (length(value) != 1L || !is.finite(value) || value < 0)
       stop("OPAL_BENCHMARK_RSS_TOL must be a finite non-negative number")
     value
   }
   ```

   (Env override only; no new workflow input. It lets a dispatch or a local
   run tighten or relax it without editing code.)
2. `compare_to_baseline(observed, baseline, tolerance = benchmark_tolerance(),
   same_runner = FALSE, rss_tolerance = benchmark_rss_tolerance())`:
   validate `rss_tolerance` like `tolerance`; compute a per-row limit

   ```r
   limit <- ifelse(result$metric == "peak_rss_bytes" & !same_runner,
                   max(tolerance, rss_tolerance), tolerance)
   ```

   (`max()` so a dispatch with `tolerance=0.25` never makes RSS stricter than
   the rest), and use `limit` in both the pass test and the `improved`
   message. Using it for `improved` too stops the `memory` job asking for a
   baseline refresh whenever a case reads low on one runner (`bet_trajectory`
   at 0.866-0.90 in the issue's table).
3. Return a `limit` column (the fraction) after `ratio`, so the job's failure
   text and `summary.md` show the threshold that applied. Check that adding a
   column does not break `dev/run-benchmark-ab.R` (it subsets
   `c("case", "metric", "baseline", "observed", "ratio", "pass")` for raw rows
   but binds the full count rows: either add `limit` there as well or drop it
   from the count rows so the `rbind()` columns match) and `write_benchmark_results()`.
4. `test-benchmark-models.R` failure message (line ~416): use
   `100 * failures$limit` instead of `100 * benchmark_tolerance()`, so an RSS
   failure reports "limit +20.0%".
5. `benchmark_metadata()$peak_rss_method`: append "; committed-baseline limit
   max(tolerance, 20%), same-runner A/B limit tolerance".

## Patch 2: tests

* `test-benchmark-models.R`, "benchmark comparison gates memory and
  structure...": the existing 20 MiB -> 26 MiB case (+30%) still fails;
  add a committed-baseline +15% on a 100 MiB baseline that passes, +21% that
  fails, and the same +15% with `same_runner = TRUE` that fails. Keep the
  5 MiB floor checks (they are below both limits). Add the "improved"
  message: 0.85 x on RSS gives no refresh message committed, but does with
  `same_runner = TRUE`.
* `test-performance-gates.R`, "15 percent memory and fit-count regressions
  fail...": its committed `peak_rss_bytes` row is at 40 MiB x 1.15 = +6 MiB,
  so it now passes committed. Update `expect_identical(committed$pass, ...)`
  to include `peak_rss_bytes`, and keep the same-runner expectation that all
  rows fail. The floor block (`+5 MiB - 1` passes, `+5 MiB` fails at a 40 MiB
  baseline) must now use `same_runner = TRUE` or a larger baseline, since 5 MiB
  of 40 MiB is under 20%; rewrite it so the floor and the 20% limit are each
  tested at the value where they bind.
* `rss_tolerance = -1` and `OPAL_BENCHMARK_RSS_TOL=abc` error.
* No baseline refresh: `baseline.rds` is unchanged (the #174 refresh is
  current).

## Patch 3: docs

`.github/CONTRIBUTING.md`:

* "Known limitations", "Peak RSS on large models" (line ~353): replace the
  368 MB figure with about 180-200 MiB (since #172), and state the two
  limits: committed baseline +20% (and 5 MiB), because hosted runners differ
  by about +/-10% for the same tree (#177's table); same-runner A/B +10% for
  the four smoke cases. Say what that misses: 10-20% RSS increases in
  non-smoke cases (BET, makeadfun, sdreport, trajectories) until they add up
  to 20%; and the issue's option 3 (same-runner A/B for every memory case) as
  the follow-up if one slips through.
* Line ~158, ~202, ~209 and ~318 mention the 10% threshold for memory; make
  each say which comparison it means, and mention `OPAL_BENCHMARK_RSS_TOL`
  next to the `tolerance` dispatch input.
* `NEWS.md`: one line under the development version if benchmark changes
  are recorded there (check the #174 entry's convention first).

## Verification

Locally (sandbox container, `shared/setup/install-r-opal.sh`, R 4.6.2):

1. `testthat::test_local(filter = "performance-gates|benchmark-models")` with
   the measuring test skipped (as for #174), plus the full `test_local()`.
2. Series applies to a clean checkout of `69c7a09`
   (`git worktree add --detach`, `git am`, `git diff --quiet` against the
   branch).

Hosted (the user dispatches from an opal Codespace, `timing_profile=smoke`;
cancel the `instructions` job in each):

3. **Noise**: push `177-memory-rss-tolerance` and dispatch `benchmark.yaml`
   three times. Acceptance: `memory` passes in all three; record each run's
   CPU model and `io_yft_gr`/`io_yft_fn` ratios in this README.
4. **Committed gate still catches +25%** (throwaway branch
   `177-validate-rss-memory`, never merged): a VALIDATION ONLY patch to
   `benchmark_child()` that, when `tests/testthat/_benchmark/inject` reads
   `rss:bet_fit:0.25`, allocates and touches (`raw` vector filled with
   `as.raw(1)`) 25% of that case's committed `peak_rss_bytes` before the
   measured run, inside the case's child only. The `memory` job has only the
   HEAD library, so this injection need not check `OPAL_BENCHMARK_HEAD_LIBRARY`.
   Acceptance: `memory` fails on `bet_fit peak_rss_bytes` alone, with
   "limit +20.0%".
5. **A/B still catches +15% on `io_yft_gr`** (throwaway branch
   `177-validate-rss-ab`): the same hook with `rss:io_yft_gr:0.15`, applied
   only in the child that loads `OPAL_BENCHMARK_HEAD_LIBRARY` (as in
   `174-multistart-count-gate/validation/`), dispatched with
   `-f base_ref=69c7a09`. Acceptance: `timing-ab` fails on `io_yft_gr
   peak_rss_bytes` (about 1.15 vs limit 1.10); `memory` passes (+15% < 20%).
   Note: `timing-ab` runs the HEAD harness for both libraries, so the HEAD-only
   condition is what keeps BASE clean; check the hook is on the branch before
   dispatching.
6. After 4 and 5 the user deletes both throwaway branches.

Size the injected block from `baseline.rds` inside the hook (read it with
`readRDS(file.path(benchmark_root(), "tests/testthat/_benchmark/baseline.rds"))`)
rather than hard-coding MiB, so it stays right if the baseline is refreshed.

## Deliverables in this folder (when implemented)

* `0001-...patch` (gate + tests), `0002-...patch` (docs), exported with
  `git format-patch` from `177-memory-rss-tolerance`.
* `validation/0001-VALIDATION-ONLY-...patch` (RSS injection hook), never
  merged.
* This README, rewritten from plan to record: base commit, what each patch
  does, apply commands for the Codespace, and the local and hosted results
  (run ids, CPU, ratios).
* `issue-draft-*.md` only if a comment on #177 is wanted (Claude cannot post
  to opal).

## Open questions for the user

* 20% or another value? The issue's table tops out at 1.116 on one CPU model;
  20% leaves about 8 points over the worst observed reading. 15% would leave
  only ~3.
* Keep the env override `OPAL_BENCHMARK_RSS_TOL`, or hard-code 0.20 (the
  issue's "one line")?
