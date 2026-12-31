# Benchmarks measure the new engine too (#301)

## What this changes

The benchmarks measured the engine of opal 0.2.0 only. Now 17 cases run the new one (`opal_setup(cfg, engine = "event_walk")`) beside them, on the same models: set-up, build, objective, gradient, fit and report. No code of the package changes.

* **`<model>_walk_<operation>`** is the case `<model>_<operation>` on the new engine. The models are Opakapaka, IO yellowfin and the bundled bigeye.
* **`opaka_random_walk_*`** is Opakapaka with random recruitment deviations. No benchmark had random effects before. It guards the size of the tape and the memory, which is where such a model gets into trouble, and the time of the inner optimisation.
* **On pull requests** four of them are timed: objective and gradient of Opakapaka, gradient of IO yellowfin, gradient with random deviations. The measuring step takes 14 to 23 minutes instead of 10 to 15; the whole job about 28% longer.
* **Left out there:** the objective of IO yellowfin (its gradient contains it), the set-up of the new engine (the present set-up cases make its inputs too), builds, bigeye and fits. They run weekly, and the memory job has them all.
* **The daily instruction counts** have the objective and gradient of the new engine for Opakapaka and IO yellowfin.
* A base version without the new engine skips these cases, and the summary says so.
* **Baseline:** 120 new rows from a hosted run. The memory rows of the present cases are unchanged; the instruction counts of all cases are from the new run (the four present ones within 0.5%).

**Checked on hosted machines** ([run](https://github.com/N-DucharmeBarth/opal/actions/runs/53008333713)):

* Six runs with equal code on five types of processor: every case passes, ratios 0.97 to 1.03.
* An engine made slower on purpose fails its fixed-effect cases (1.31 to 1.40 times) and no case of the 0.2.0 engine.
* The case with random deviations fails on time (1.21 times) when the added work is on the deviations, and on the size of its tape alone when it is not ([run](https://github.com/N-DucharmeBarth/opal/actions/runs/53015814074)).
* The checks as a pull request has them pass on equal code, and the memory job passes against the new baseline (same run).

### NEWS entry

None: nothing changes for users.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## What could go wrong

* The build of a model is still not timed on pull requests. IO yellowfin's on the new engine passed all six runs, but its interval reached 0.88 to 1.10.
* The memory of a new case can differ between GitHub's machines by about 10%, as for the present ones; the limit against the baseline is 20%.
* `opaka_setup` (an existing case) allocates 9.5% more than its baseline on the branch this is based on, and the limit is 10%. The next change of set-up may fail it.

No vignette changes.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes, tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed (none changed)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HVjjpKXaLJk2AGgfN
