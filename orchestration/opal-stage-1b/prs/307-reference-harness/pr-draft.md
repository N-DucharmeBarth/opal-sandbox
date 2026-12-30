# Reference harness against opal 0.2.1

## What this changes

Adds a test harness that runs opal 0.2.1 (tag `v0.2.1`) from its own library in a child R process and compares it with the current package. Stage 1b replaces the 0.2.0 engine, and its equality tests need that reference after the engine is gone. Tests, CI and `dev/` scripts only; nothing under `R/` changes.

**What is compared.** Objective and gradient, spawning biomass, the unfished trajectory, both depletions, recruitment, predicted catch, B0 and the ADREPORT values, at the start values and at a perturbed vector, for Opakapaka, IO yellowfin, `opal_baseline` and `wcpo_bet`. For the current engine the whole report is compared too. All of it is bit for bit equal to 0.2.1.

**It fails when it should.** A copy of the model whose unfished recruitment ignores the deviates keeps the same objective and gradient, and the harness reports the unfished trajectory, unfished recruitment and dynamic depletion.

**Without the library** Opakapaka is compared with stored 0.2.1 values (relative tolerance 1e-6), and the test still shows as skipped, with the reason. The three larger models need `OPAL_EXTENDED_TESTS=true`. On CRAN nothing is evaluated. To install the library once: `Rscript dev/install-reference-library.R`.

**CI.** A new job, `reference.yaml`, installs 0.2.1 and runs every `test-reference-*.R` file with all four models (about 5 minutes of tests locally, plus set-up). A skipped test fails the job.

Please check these in particular:

* **The job fails if 0.2.1 cannot be installed.** #307 asks for a skip there. A job that compared nothing would be green and look like a pass, so the skip is kept for local runs only.
* The larger models are left out of the coverage run, which has no reference library. The `reference` job runs them.
* `run_benchmarks()` now starts its child through a small shared function, `benchmark_child_process()`, with the same settings. The 0.2.1 child takes the caller's BLAS thread settings instead: with a different number of threads, the gradient of a model with random effects differs in the last digits (4e-13).
* `wcpo_bet` cannot run as shipped, so the harness adds the length compositions of fisheries 8 and 9 and starts at `log_B0 = 15`, as `test-biological-validation.R` does.

**Checked** on Linux with R 4.6.2, all on 13aaad5e: the reference tests with the library (all four models), without it and in the CRAN setting, and with the library on a merge with `dev` (0163d856); a separate set of 75 tests written from the design alone, six of which are included here; the full test suite; and `R CMD check` (no errors or warnings; 2 NOTEs, neither from files changed here). The last commit after it changes one comparison rule, messages and tests; the reference tests ran again on it, all four models, with no failures.

On Windows (R 4.6.2), an independent review at 0d096b8b found all four models bit for bit equal to 0.2.1. It also found a harness test that failed there and an installation problem in `dev/install-reference-library.R`. Both have been fixed since; the fixes have not been run on Windows.

The new workflow has not run on a hosted runner yet, and the two new rows in `_test-times.csv` are local measurements.

NEWS: none.

Closes #307

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [x] `devtools::check()` passes locally (run as `R CMD check`, without vignettes and manual)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed; one new reference file)
- [x] Backward compatibility considered, and any breaking change documented (no package code changes)
- [x] Roxygen documentation regenerated if signatures changed (none changed)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HxAj7oAisPXT19tb8
