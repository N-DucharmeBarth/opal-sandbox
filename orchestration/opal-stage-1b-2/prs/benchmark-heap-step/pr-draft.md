# Benchmarks: the peak memory of equivalent code no longer fails by a step of R's heap

## What this changes

The timing A/B on pull requests compares the peak memory (RSS) of BASE and HEAD. It failed #442 and #452 on `io_yft_fn` or `io_yft_gr` (+10%, limit 10%), although the models use no more memory: in use after the build are 223.2 against 223.1 MB (#442) and 249.9 against 249.9 MB (#452).

**Why.** When R collects, or lets its heap grow, depends on the last quarter of a megabyte that was in use before. So the same code has levels of peak RSS: 186 to 238 MiB for these cases. Each revision stayed on one level in every round, so neither more rounds nor another run helped, and a change that only makes the package a little larger could move it to another level.

**Now, two steps, for peak RSS only:**

1. Each round holds another small amount of memory from before the case is built: 0, 0.25, 0.5, 1 and 2 MB, the same for BASE and HEAD. The median of the rounds is then one over several levels.
2. A case whose median is over the limit is measured at ten more amounts (0.15, 0.35, ..., 1.95 MB) for both revisions, and the median of all its rounds decides. It is decided once; there is no third step. The log and the summary give both medians.

The limit of 10% is as before, and so are the times, the allocation, the other metrics, the `memory` job, and the cases that run R code only (gated on RSS and R heap together), except that their rounds hold the amounts too. Every round is in `rounds.csv`, with `held_mb` and `step`. The second step adds 4 to 5 minutes for each IO YFT case that needs it, so the time limit of the measuring step on pull requests goes from 30 to 60 minutes; it takes 13 to 22 now.

**What it finds and misses.** Percent of comparisons that fail, resampled from the same 192 hosted measurements (`io_yft_fn` and `io_yft_gr`; `dev` and the branches of #442 and #452, median level 213 MiB):

| BASE | gate | no rise | peak +15 MiB | +25 MiB | +35 MiB |
| --- | --- | --- | --- | --- | --- |
| average | today | 11 | 36 | 59 | 78 |
| | **this** | **<0.1** | **7** | **57** | **93** |
| `dev` ad188e19 | today | 14 | 47 | 79 | 97 |
| | **this** | **<0.1** | **37** | **92** | **100** |

`dev` ad188e19 has low levels at the amount of today's gate and at those of the first step, so more fails against it, rightly or not. **What this can still miss:** a rise of the peak below about 15%. Today's gate catches more of the rises of 15 MiB, but it also fails 11 to 14% of comparisons without any rise. Allocation and the sizes of the tape are gated as before and do not depend on levels.

## Checked

On hosted machines with five rounds, `io_yft_fn` and `io_yft_gr`, HEAD / BASE of the deciding median:

| | runs | result | HEAD / BASE |
| --- | --- | --- | --- |
| #452 against its `dev` | 1 | pass, first step | 1.07 |
| #442 against its `dev` | 1 | pass, first step | 0.98 and 1.01 |
| #361 with `dev` and #442, against `dev` with #442 | 1 | pass, first step | 0.99 and 1.00 |
| 25 MB more in R's heap | 2 | fail after both steps | 1.32 to 1.35 |
| 25 MB more in native memory (a tape) | 2 | fail after both steps | 1.18 to 1.21 |

No pair of equivalent code needed the second step in these runs, because a change of the harness moves the levels as well. So the hard case was measured by itself: #452 with the harness of an earlier version of this branch, which had failed it, at all fifteen amounts, three times for both cases. After five amounts HEAD is 4 to 10% above BASE, one of the six over the limit; after fifteen it is 1 to 3% above.

* The tests (37 checks, 6 seconds) run the A/B script on recorded rounds: that hard case is over the limit after five rounds and passes after fifteen, and both rises fail. They also check that there is no second step within the limit, no third step, and that only peak RSS uses the second one. 14 mistakes made on purpose in the harness were all noticed (six in the first version, eight in the second step).
* The eight test files that use the harness or read CONTRIBUTING pass (1,103 checks, 0 failures, 7 skipped). The whole suite was not run: no file under `R/` changes.

No NEWS entry: nothing changes for users.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [ ] `devtools::check()` passes locally (not run: only the benchmark harness, its tests, its workflow and CONTRIBUTING change)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (none)
- [x] Roxygen documentation regenerated if signatures changed (none changed)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KTmyX1Y4STRsU4tFS
