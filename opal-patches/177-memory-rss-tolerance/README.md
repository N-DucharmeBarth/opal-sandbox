# opal patches: committed-baseline peak-RSS tolerance (#177)

For [N-DucharmeBarth-NOAA/opal#177](https://github.com/N-DucharmeBarth-NOAA/opal/issues/177)
("Memory job: committed-baseline peak-RSS gate fails on runner noise (IO
yellowfin)"). Implements the issue's option 1: the `memory` job's peak-RSS
comparison against the committed baseline fails above +20% instead of +10%;
every same-runner A/B comparison (`timing-ab`) keeps 10%. A validation-only
patch injects peak-RSS increases for the hosted checks and must never be
merged.

**Status:** merged. [N-DucharmeBarth-NOAA/opal#179](https://github.com/N-DucharmeBarth-NOAA/opal/pull/179)
merged into `dev` on 2026-12-04 as `c01a578`, with `0001` as `5fab016` and
`0002` as `5a21693`; all PR checks passed on `5a21693`. Copilot's review
raised three points: two answered without a change (the test already pins
`OPAL_BENCHMARK_TOL`; `ifelse()` is safe there) and one fixed by `0002`.
The throwaway branches `bench-177-rss-*` and the PR branch are deleted.

## Base

`N-DucharmeBarth-NOAA/opal` `dev` at `69c7a09` (merge of #176). Branch
`177-memory-rss-tolerance`; with `0001` applied it is at `608f835`.

## Decisions (discussed before implementing)

* **20%.** The same tree read 0.999-1.116 × one baseline for `io_yft_gr`
  across nine hosted runs; 20% leaves about 8 points over the worst reading,
  15% only about 3.
* **Fixed value**, as the argument default `rss_tolerance = 0.20` of
  `compare_to_baseline()`; no environment override. A larger dispatched
  `tolerance` still widens it (`max(tolerance, rss_tolerance)`).
* **Option 3** (same-runner A/B for every case's peak RSS) is not
  implemented; `CONTRIBUTING.md` describes what it would take.

## Commits

`0001` Gate committed-baseline peak RSS at +20%; same-runner A/B keeps 10%:

* `tests/testthat/helper-benchmark.R`, `compare_to_baseline()`: new argument
  `rss_tolerance = 0.20` (validated like `tolerance`). Each row gets a
  `limit`: `max(tolerance, rss_tolerance)` for `peak_rss_bytes` when
  `same_runner = FALSE`, otherwise `tolerance`. The limit is used for both
  the pass test and the "refresh the baseline" message (so a runner that
  reads low, such as `bet_trajectory` at 0.87-0.90 in the issue, no longer
  asks for a refresh), and is returned as a new `limit` column after
  `ratio`. The 5 MiB floor is unchanged. `benchmark_metadata()$peak_rss_method`
  records both limits.
* Callers: the only committed-baseline RSS comparison is the `memory` job
  (`test-benchmark-models.R`), whose failure message now prints each row's
  limit ("limit +20.0%" for RSS) instead of `benchmark_tolerance()`. Every
  `compare_to_baseline()` call in `dev/run-benchmark-ab.R` passes
  `same_runner = TRUE`, so `timing-ab` is unchanged; its count rows drop the
  new column so they still bind with the other A/B rows.
  `dev/run-benchmark-instructions.R` compares instruction rows only.
* Tests: committed +15% on 100 MiB passes, +21% fails, same-runner +15%
  fails (limits 0.20 and 0.10 returned); `tolerance = 0.25` widens the RSS
  limit; `rss_tolerance = 0.10` restores 10%; a 0.85 reading gives no refresh
  message committed but does same-runner; invalid `rss_tolerance` errors.
  `test-performance-gates.R`: the 15% regression test now expects committed
  peak RSS to pass, and tests the 5 MiB floor where it binds (same-runner at
  40 MiB, committed at 20 MiB) and the 20% limit at 40 MiB (1.20 passes,
  1.201 fails).
* `.github/CONTRIBUTING.md`: the "Peak RSS on large models" limitation
  becomes "Peak RSS against the committed baseline": IO YFT cases are about
  180-200 MiB since #172 (not 368 MB), runners differ by about ±10%, the
  committed limit is 20% and 5 MiB, the smoke cases stay at 10% same-runner,
  what that misses (10-20% rises in non-smoke cases; refreshes reset the
  reference), how to get a same-runner RSS comparison of every case for a PR
  (dispatch with `base_ref` and `timing_profile: full`), and a note on
  option 3: its two possible shapes, their costs, and the calibration it
  would need first. The tolerance and unit-test paragraphs mention the 20%
  limit. `NEWS.md` has a #177 entry.
* No baseline refresh: `baseline.rds` is unchanged.

`0002` CONTRIBUTING: the full A/B profile has no peak RSS for
`io_yft_fit_evals` (Copilot review on #179). `timing-ab`'s full profile
leaves `io_yft_fit_evals` out of the timing cases and keeps only the
optimizer-path metrics of its single count measurement, so the advice to
dispatch with `base_ref` and `timing_profile: full` gives a same-runner
peak-RSS comparison for every case except that one. Documentation only.

`validation/0001` (**never merge**): if `tests/testthat/_benchmark/inject`
holds `rss <case> <fraction>`, that case's benchmark child allocates and
touches a raw block of `<fraction>` × the case's committed `peak_rss_bytes`
before the case's setup (some cases, `bet_fit` among them, peak during setup)
and holds it until the peak is read, so only peak RSS
rises (allocation and structural size are measured inside the timed
expression and do not see it). It applies in the `memory` job (where
`OPAL_BENCHMARK_HEAD_LIBRARY` is unset) and, in `timing-ab`, only in the
child that loads `OPAL_BENCHMARK_HEAD_LIBRARY`, because `timing-ab` runs the
HEAD harness for both libraries.

## Apply

In the opal Codespace terminal (after `unset GITHUB_TOKEN` and
`gh auth login`, once per terminal):

```bash
sandbox=/tmp/opal-sandbox; [ -d "$sandbox" ] || git clone -b claude/stoic-darwin-3i4riz https://github.com/N-DucharmeBarth/opal-sandbox "$sandbox"; git -C "$sandbox" pull --ff-only
```

```bash
git fetch origin dev && git checkout -b 177-memory-rss-tolerance 69c7a09 && git am /tmp/opal-sandbox/opal-patches/177-memory-rss-tolerance/0001-*.patch && git push -u origin 177-memory-rss-tolerance
```

`0002` goes on top of the PR branch (head `5fab016` when it was written):

```bash
git -C /tmp/opal-sandbox pull --ff-only && git checkout 177-memory-rss-tolerance && git pull --ff-only origin 177-memory-rss-tolerance && git am /tmp/opal-sandbox/opal-patches/177-memory-rss-tolerance/0002-*.patch && git push origin 177-memory-rss-tolerance
```

## Hosted checks

Smoke profile, as on PRs. Each dispatch also starts the hours-long
`instructions` job, which these checks do not need: cancel it.

1. **Noise** (acceptance 1: `memory` passes on the #176 tree across repeated
   runs). Three dispatches of the patched branch; they do not cancel each
   other:

   ```bash
   for i in 1 2 3; do gh workflow run benchmark.yaml --repo N-DucharmeBarth-NOAA/opal --ref 177-memory-rss-tolerance -f timing_profile=smoke; done
   ```

   Expected: `memory` passes in all three; the job summaries give each case's
   ratio and limit.

2. **Deliberate increases** (acceptance 2), one throwaway branch each, BASE =
   the patched branch (same package, so only the injection differs). The
   chain stops at the first failing step, so it never dispatches a branch
   without the hook:

   * `bench-177-rss-bet-fit`: `rss bet_fit 0.25`. Expected: `memory` fails
     on `bet_fit peak_rss_bytes` alone (about +25%, limit +20.0%). The block
     is 25% of the committed value, so on a runner that reads more than about
     4% below the baseline the total stays under +20% and `memory` passes;
     if so, the other cases' ratios in the same run show the runner offset.
   * `bench-177-rss-io-yft-gr`: `rss io_yft_gr 0.15`. Expected: `timing-ab`
     fails on `io_yft_gr peak_rss_bytes` (about 1.15, limit 1.10). `memory`
     sees +15% of the committed value on top of runner noise, so it may pass
     or fail; only the `timing-ab` result is the check.

   ```bash
   base=$(git rev-parse origin/177-memory-rss-tolerance) && for spec in "bet-fit bet_fit 0.25" "io-yft-gr io_yft_gr 0.15"; do set -- $spec; git checkout -b bench-177-rss-$1 "$base" && git am /tmp/opal-sandbox/opal-patches/177-memory-rss-tolerance/validation/0001-*.patch && grep -q "VALIDATION ONLY (#177)" tests/testthat/helper-benchmark.R && echo "rss $2 $3" > tests/testthat/_benchmark/inject && git add tests/testthat/_benchmark/inject && git commit -m "VALIDATION ONLY (#177): inject rss $2 $3; never merge" && git push origin bench-177-rss-$1 && gh workflow run benchmark.yaml --repo N-DucharmeBarth-NOAA/opal --ref bench-177-rss-$1 -f timing_profile=smoke -f base_ref="$base" || { echo "Stopped at $1"; break; }; done; git checkout 177-memory-rss-tolerance
   ```

   Afterwards delete the throwaway branches:

   ```bash
   git push origin --delete bench-177-rss-bet-fit bench-177-rss-io-yft-gr
   ```

## Verified (local)

R 4.6.2 with opal's locked packages (`shared/setup/install-r-opal.sh`),
AMD EPYC, 2026-12-03.

* `testthat::test_local(filter = "performance-gates|benchmark-models")` on
  `608f835`: all pass (the measuring test is skipped without
  `OPAL_BENCHMARK=true`).
* Full `testthat::test_local()` on `608f835`: no failures; 4 skips
  (benchmark measurement, fresh-process loading, two self-tests, all gated
  by environment variables) and the usual composition-bin warnings.
* Validation hook (`ac6326a`, opal installed into a scratch library,
  `run_benchmarks(cases = "bet_fit")`, inject `rss bet_fit 0.25`, i.e.
  +48.5 MiB of the committed 194.0 MiB):

  | Child | `bet_fit` peak RSS | Allocation, structural size |
  | --- | --- | --- |
  | no injection | 216.0 MiB | 9.589e6, 6040 bytes |
  | `memory` job (no HEAD library set) | 263.0 MiB | unchanged |
  | `timing-ab` BASE library | 210.5 MiB | unchanged |
  | `timing-ab` HEAD library | 263.4 MiB | unchanged |

  `compare_to_baseline()` of the injected runs against the uninjected one:
  ratio 1.218 and 1.219, limit 0.2, both fail. A first version allocated the
  block after the case's setup and raised `bet_fit`'s peak by only ~1 MiB,
  because `bet_fit` peaks during setup; the hook now allocates before it.
* Both patches apply to a clean checkout of `69c7a09` (`git worktree add
  --detach`, `git am`, `git diff --quiet` against `608f835` and `ac6326a`).

## Verified (hosted)

2026-12-04, smoke profile, head `5fab016`. Throwaway branches
`bench-177-rss-bet-fit` (`7475c1e`) and `bench-177-rss-io-yft-gr` (`18cbeac`)
are the hook plus the inject file on `5fab016`, with `base_ref=5fab016`.
Ratios are against the committed baseline (`memory`) or BASE on the same
runner (`timing-ab`, median of five rounds).

| Check | Run | CPU (`memory` / `timing-ab`) | Result |
| --- | --- | --- | --- |
| PR push, `memory` 1 of 3 | 47235512323 | not read | `memory` and `timing-ab` pass (artifact host refused by this session's network) |
| `memory` 2 of 3 | 47236288394 | EPYC 9V45 / EPYC 7763 | passes; peak RSS 0.95-1.10 (`opaka_gr` 1.104, `bet_fit` 1.103, `opaka_fn` 1.101); `io_yft_*` 1.03-1.04; A/B 0.96-0.99 |
| `memory` 3 of 3 | 47236294429 | EPYC 9V74 / Xeon 8573C | passes; peak RSS 0.92-1.06; `io_yft_*` 0.97-1.04; A/B 0.99-1.01 |
| `rss bet_fit 0.25` | 47236357656 | EPYC 9V45 / EPYC 9V45 | `memory` fails on `bet_fit peak_rss_bytes` alone (1.396, limit 0.2); other cases 0.92-1.11; `timing-ab` passes (`bet_fit` is not a smoke case) |
| `rss io_yft_gr 0.15` | 47236376003 | EPYC 9V45 / EPYC 9V45 | `timing-ab` fails on `io_yft_gr peak_rss_bytes` alone (1.432; other cases 1.00); `memory` also fails on it (1.214) |

* **Acceptance 1 holds**: `memory` passed on all three runs of the tree.
  Run 47236288394 would have failed the old 10% gate: `opaka_gr` (1.104,
  about +6 MiB) and `bet_fit` (1.103, about +20 MiB) are both over 10% and
  over 5 MiB, on unchanged code. The noise is not only the IO YFT cases.
* **Acceptance 2, `bet_fit`**: caught. The block was 48.5 MiB (25% of the
  committed 194.0 MiB); the run read 1.396, versus 1.103 uninjected on the
  same CPU model in 47236288394.
* **Acceptance 2, `io_yft_gr`**: caught, but by more than intended. The
  block was 29.9 MiB (15% of the committed 199.5 MiB), yet HEAD's median
  peak RSS rose 89.6 MiB (BASE 207.7, HEAD 297.3 MiB; the other three smoke
  cases 1.00). R raises its garbage-collection trigger in proportion to the
  live heap, so a live block lets more garbage accumulate before each
  collection; `io_yft_gr` makes a lot of garbage (20 repeated gradient
  calls), so its peak rose about three times the block. `bet_fit`, which
  peaks while building the tape, rose by about the block. This is how a
  real increase in live memory would behave too, but it means this run shows
  a 43% increase being caught, not 15%. A run with `rss io_yft_gr 0.05`
  (about 10 MiB, expected peak about +15%) would test the 10% limit itself.
