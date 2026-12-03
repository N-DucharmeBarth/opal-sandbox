<!-- Posted as N-DucharmeBarth-NOAA/opal#177. Title: -->
# Memory job: committed-baseline peak-RSS gate fails on runner noise (IO yellowfin)

## Problem

The `memory` job compares each case's peak RSS (Linux `VmHWM` of the
benchmark child minus a fresh idle process) with the committed baseline and
fails above +10% (and +5 MiB). For the IO yellowfin cases (about 180-200 MiB
since #172) the run-to-run spread on hosted runners is about as wide as the
tolerance, so unchanged code fails at random.

On #176 (a harness-only change that does not touch the IO yellowfin cases)
the PR push failed `memory` twice in a row on `io_yft_gr` alone:
1.100 and 1.116 × the baseline (run 47070887874, attempts 1 and 2). Seven
other runs of the same tree passed.

## Evidence

Peak RSS as a ratio of the #172 baseline (run 46862279595, AMD EPYC 9V45).
`eee199a` is #176 with its review fixes; `09d7447` and `9736351` differ from
it only in benchmark-harness code that does not run in these cases.

| Run | Commit | CPU | `io_yft_gr` | `io_yft_fn` | `io_yft_trajectory` | `bet_trajectory` |
| --- | --- | --- | --- | --- | --- | --- |
| 47030428129 | `09d7447` | EPYC 9V45 | 1.011 | 1.010 | 1.014 | 0.981 |
| 47034915599 | `9736351` | EPYC 9V74 | 1.057 | 0.981 | 1.045 | 0.901 |
| 47070887874 #1 | `eee199a` | EPYC 9V45 | **1.100** | 1.097 | 1.074 | 0.866 |
| 47070887874 #2 | `eee199a` | EPYC 9V45 | **1.116** | 1.045 | 1.075 | 0.890 |
| 47074947377 | `eee199a` | EPYC 7763 | 1.057 | 1.041 | 1.065 | 0.901 |
| 47074982878 | `eee199a` | EPYC 9V74 | 1.062 | 1.035 | 1.036 | 0.959 |
| 47075265259 | `eee199a` | EPYC 9V74 | 1.077 | 1.038 | 1.042 | 0.948 |
| 47076336670 | `eee199a` + test hook | EPYC 9V45 | 1.001 | 0.981 | 0.952 | 0.990 |
| 47076351949 | `eee199a` + test hook | EPYC 9V74 | 0.999 | 0.980 | 0.951 | 0.994 |

* The same tree gives `io_yft_gr` from 0.999 to 1.116, and on one CPU model
  (EPYC 9V45) from 1.001 to 1.116: the spread is not only between CPU models.
* Locally (one machine, one installed package), alternating the harness of
  `dev` (`0f66098`) and of `eee199a` four times each gave `io_yft_gr` peak
  RSS 169.2 MiB (range 165.3-171.8) and 169.4 MiB (162.9-172.6): no effect
  of the change, and a within-machine spread of about ±3%.
* The #174 baseline refresh (run 47075265259, EPYC 9V74) records
  `io_yft_gr` at 199.5 MiB (1.077 × the #172 value), which gives the next
  few PRs more headroom but does not reduce the noise: a refresh on a
  low-reading runner would bring it back.

The same-runner A/B (`timing-ab`) already gates peak RSS BASE versus HEAD
for the PR smoke cases (`opaka_fn`, `opaka_gr`, `io_yft_fn`, `io_yft_gr`),
taking the median over five rounds on one runner. Those comparisons were
0.98-1.02 for the IO yellowfin cases and 0.99-1.07 for Opakapaka in three
hosted runs with the same package on both sides (47076336670, 47076351949
and #176's final run 47083185344): the same-runner A/B is much tighter than
the committed-baseline comparison, though the small Opakapaka cases (about
60 MiB) can still move several percent.

`CONTRIBUTING.md` ("Known limitations") also still describes the IO YFT
cases as 368 MB; since #172 they are about 180-200 MiB, so the 10% term
(not the 5 MiB floor) now sets the threshold.

## Options

1. **Wider committed-baseline tolerance for peak RSS** (e.g. +20%, keeping
   the 5 MiB floor). One line in `compare_to_baseline()`. The committed
   baseline becomes a creep check; 10% detection on PRs comes from the
   same-runner A/B, which already covers the smoke cases. Cost: misses
   10-20% RSS increases in cases outside the smoke profile (BET, makeadfun,
   sdreport, trajectories) until they accumulate.
2. **Median of several measurements.** Run each case's child three times in
   the `memory` job and gate the median. Reduces single-run outliers
   (attempt #2 above), but not runner-to-runner offsets, and roughly
   triples the job's time (now about 6 minutes of measurement).
3. **Same-runner A/B for all memory cases.** Install BASE in the `memory`
   job too and gate HEAD/BASE peak RSS on one runner, as for counts and
   timing. Removes the cross-runner offset; the largest change, and doubles
   the job's time.
4. **Leave as is and re-run on failure.** Hides real regressions in the
   noise and trains reviewers to re-run.

## Recommendation

Option 1 now (+20% for `peak_rss_bytes` against the committed baseline,
documented in `CONTRIBUTING.md` together with the corrected IO YFT size),
keeping the 10% same-runner A/B gate on the smoke cases. Consider option 3
later if an RSS regression outside the smoke cases slips through.

## Acceptance

* `memory` passes on the #176 tree across repeated hosted runs (e.g. three
  dispatches).
* An injected RSS increase of 25% on a non-smoke case (e.g. `bet_fit`) still
  fails `memory`; an injected 15% increase on `io_yft_gr` still fails
  `timing-ab`.
