# Benchmarks: the peak memory of equivalent code no longer fails by a step of R's heap

## What this changes

The timing A/B on pull requests compares the peak memory (RSS) of BASE and HEAD. It failed #442 on `io_yft_fn` and `io_yft_gr` (+10%, limit 10%), although the model there uses no more memory: 223.2 against 223.1 MB in use after the build.

**Why.** When R collects, or lets its heap grow, depends on the last quarter of a megabyte that was in use before. So the same code has levels of peak RSS: 186 to 238 MiB for `io_yft_fn`. Each revision stayed on one level in every round, so more rounds did not help, and a change that only makes the package a little larger could move it to another one. Both cases reach their peak while the object is built, so they showed the same step twice.

**Now.** Each round holds another small amount of memory from before the case is built: 0, 0.25, 0.5, 1 and 2 MB, the same for BASE and HEAD. The median of the rounds is then one over several levels. The limit of 10%, the medians, the metrics and the `memory` job are as before. Nothing is waived, and no case takes longer. The amount is in the new column `held_mb` of `rounds.csv`.

**What it finds and misses.** From hosted measurements of `io_yft_fn` at 128 amounts, for dev and for the branch of #442 (median level 212 and 211 MiB), resampled:

| | one level for each revision (before) | five rounds (pull request) |
| --- | --- | --- |
| equivalent code fails | 11% | 1.3% |
| peak up by 15 MiB is caught | 35% | 24% |
| peak up by 25 MiB is caught | 60% | 67% |
| peak up by 35 MiB is caught | 79% | 94% |

The 1.3% is the average over revisions. The five amounts give `dev` ad188e19 low levels (median 203 MiB, 213 over all amounts), and against that BASE equivalent code fails in 5%; #361 did.

So a rise of the peak below about 15% can still pass, and about one comparison in 75 of equivalent code can still fail; `io_yft_fn` and `io_yft_gr` then fail together. Allocation and the sizes of the tape are gated as before and do not depend on this. The numbers are for these two cases; the other cases of a pull request moved by 3% or less between the five amounts, except `io_yft_walk_gr` (8%).

## Checked

* On hosted machines, with this harness and five rounds (`io_yft_fn` and `io_yft_gr`):

| | runs | result | HEAD / BASE |
| --- | --- | --- | --- |
| the two revisions that failed in #442 | 3 and one of all smoke cases | pass | 0.98 to 1.02 |
| dev and #442 with dev merged in | 3 | pass | 1.01 to 1.04 |
| dev and #361 (127db977), equal memory | 1 | `fn` passes, **`gr` fails** | 1.09 and 1.10 |
| 25 MB more in R's heap | 3 | fail | 1.33 to 1.39 |
| 25 MB more in native memory (a tape) | 3 | fail | 1.19 to 1.24 |

* New tests, 5 seconds: the amounts are the same for BASE and HEAD and are held from before the build to the last run; the A/B script passes the recorded rounds of equivalent code, and fails those of both rises and of #442 as it was. Six mistakes made on purpose in the harness were all noticed.
* The eight test files that use the harness or read CONTRIBUTING pass (1,085 checks, 0 failures, 7 skipped). The whole suite was not run: no file under `R/` changes.

No NEWS entry: nothing changes for users.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [ ] `devtools::check()` passes locally (not run: only the benchmark harness, its tests and CONTRIBUTING change)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (none)
- [x] Roxygen documentation regenerated if signatures changed (none changed)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KTmyX1Y4STRsU4tFS
