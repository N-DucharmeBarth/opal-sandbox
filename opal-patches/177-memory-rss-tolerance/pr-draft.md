Gate committed-baseline peak RSS at +20%; same-runner A/B keeps 10%

## What this changes

Closes #177.

The `memory` job compares each case's peak RSS with the committed baseline
and failed above +10% (and +5 MiB). Hosted runners differ by about ±10% for
the same tree, so the IO yellowfin cases (about 180-200 MiB since #172) failed
unchanged code at random: `io_yft_gr` read 0.999-1.116 × one baseline across
nine runs, and #176 failed twice in a row at 1.100 and 1.116.

* `compare_to_baseline()` (`tests/testthat/helper-benchmark.R`) gets
  `rss_tolerance = 0.20`. Peak RSS compared with the committed baseline
  (`same_runner = FALSE`) now fails above `max(tolerance, rss_tolerance)`,
  still with the 5 MiB floor. The same limit decides the "refresh the
  baseline" message, so runners that read low no longer ask for a refresh.
  Each row reports the limit it was checked against in a new `limit` column,
  and the `memory` job's failure message prints it ("limit +20.0%").
* Same-runner comparisons are unchanged: every `compare_to_baseline()` call
  in `dev/run-benchmark-ab.R` passes `same_runner = TRUE`, so `timing-ab`
  still gates peak RSS of the four smoke cases (`opaka_fn`, `opaka_gr`,
  `io_yft_fn`, `io_yft_gr`) at 10%. Its count rows drop the new column so all
  A/B rows keep the same columns.
* Tests in `test-benchmark-models.R` and `test-performance-gates.R` cover the
  20% committed limit, 10% same-runner, a wider dispatched `tolerance`, the
  refresh message, invalid `rss_tolerance`, and the 5 MiB floor where it
  binds.
* `.github/CONTRIBUTING.md`: the peak-RSS limitation now gives the current IO
  YFT size (not 368 MB), both limits, what the 20% limit misses (10-20% rises
  in cases outside the smoke profile), how to compare every case's peak RSS
  on one runner for a PR (dispatch with `base_ref` and `timing_profile:
  full`; every case except `io_yft_fit_evals`), and a note on #177's option 3 (a same-runner gate for every case),
  which is not implemented. `NEWS.md` has a #177 entry.

No baseline refresh: `tests/testthat/_benchmark/baseline.rds` is unchanged.

## Numerical impact

Benchmark harness and documentation only; the package code is unchanged.

- [x] No change to model output
- [ ] Changes model output (described above)

## Validation

Locally (R 4.6.2, opal's locked packages): the full `testthat` suite passes.
A validation-only hook (never merged) that adds 25% of `bet_fit`'s committed
peak RSS raised it by 48.5 MiB in the `memory`-job and HEAD children only (not
BASE), leaving allocation and structural size unchanged, and the comparison
failed at ratio 1.22 against limit 0.20.

Hosted (`benchmark.yaml`, smoke profile):

| Check | Run | CPU | Result |
| --- | --- | --- | --- |
| `memory` on this branch, 1 of 3 (PR push) | 47235512323 | | passes |
| `memory` on this branch, 2 of 3 | 47236288394 | EPYC 9V45 | passes; peak RSS 0.95-1.10, `io_yft_*` 1.03-1.04 |
| `memory` on this branch, 3 of 3 | 47236294429 | EPYC 9V74 | passes; peak RSS 0.92-1.06, `io_yft_*` 0.97-1.04 |
| `bet_fit` +25% (throwaway branch): `memory` fails | 47236357656 | EPYC 9V45 | fails on `bet_fit` alone, 1.396 (limit +20%) |
| `io_yft_gr` +15% of baseline, HEAD only (throwaway branch): `timing-ab` fails | 47236376003 | EPYC 9V45 | fails on `io_yft_gr` alone, 1.432 HEAD/BASE (limit 1.10) |

Run 47236288394 shows the problem this fixes: on unchanged code `opaka_gr`
(1.104) and `bet_fit` (1.103) were over the old 10% limit and the 5 MiB floor.
In the `io_yft_gr` check the 29.9 MiB block raised peak RSS by 89.6 MiB:
R's garbage-collection trigger grows with the live heap, so a garbage-heavy
case (repeated gradient calls) peaks higher by a multiple of the extra live
memory. The run shows a 43% increase being caught; the 10% same-runner limit
itself is covered by the unit tests.

## Checklist

- [ ] `devtools::check()` passes locally (not run; `testthat::test_local()` passes)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (no outputs changed)
- [x] Backward compatibility considered, and any breaking change documented (`compare_to_baseline()` is an internal test helper; its new argument has a default, and its result gains a `limit` column)
- [x] Roxygen documentation regenerated if signatures changed (no exported signatures changed)
