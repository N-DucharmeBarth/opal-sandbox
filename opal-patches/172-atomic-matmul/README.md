# opal patches: review fixes for the atomic composition products (#172)

Follow-up commits for
[N-DucharmeBarth-NOAA/opal#173](https://github.com/N-DucharmeBarth-NOAA/opal/pull/173)
(Copilot's implementation of issue #172: tape the catch-at-age × PLA products
in the composition likelihoods as atomic RTMB matrix products). The PR's
code matches the issue; these commits tidy the helper and make its tests able
to fail. The study behind the issue is `benchmarks/gradient-refactor/` on the
`claude/opal-nlminb-benchmark-plan-2nu702` branch of this repository.

**Status:** all three patches were applied to the PR branch (head
`f77a561`) and merged into opal `dev` on 2026-12-02 (`b89f1ea`). CI on the
merge passed (`[ FAIL 0 | WARN 32 | SKIP 5 | PASS 3886 ]`, as before plus the
new tests). The PR's last `timing-ab` run failed only the Opakapaka
fit-count gate (see below); the follow-up is opal#174.

## Base

`N-DucharmeBarth-NOAA/opal` `copilot/tape-catch-at-age-products` at
`f462cd8` ("Apply the package AD overload convention to the helper"), the
PR head.

## Commits

1. `0001` Drop the unused `"[<-" <- ADoverload("[<-")` from `.opal_matmul()`
   (`R/utils.R`; the helper makes no subassignment) and give the #172 entry
   in `NEWS.md` the date prefix used by the other entries.
2. `0002` `tests/testthat/test-atomic-matmul.R`:
   * Every scalar/atomic pair (Opakapaka and IO yellowfin AGE-SF, mapped and
     unmapped; the synthetic weight-composition models, legacy and schemes)
     checks that the atomic tape is smaller than the scalar one. Before, the
     agreement tests would still pass if `options(opal.atomic_matmul = FALSE)`
     stopped working, because both objects would be atomic.
   * IO yellowfin: the scalar tape is checked to be above 2.5 million
     operations as well as the atomic tape below 1.2 million.
   * The perturbed parameter vectors were ±1e-4 and 2e-4 along one direction
     (`sin(seq_along(par))`); they are now `0.02 * sin(k * i + k)`,
     k = 1, 2, 3: three independent directions.
   * A comment notes that `obj$report()` evaluates the model without a tape,
     so the report comparison covers only the numeric path of the helper.

3. `0003` (applied on top of the PR branch once `0001`-`0002` were pushed,
   at `56df161`) refreshes the benchmark baseline,
   `tests/testthat/_benchmark/baseline.rds` (binary, `--binary`), and the
   calibration note at the top of `tests/testthat/test-benchmark-models.R`.
   Source: hosted run 46862279595 (`update_baseline: true`, smoke timing
   profile) at `56df161`, memory artifact 15592754914 and instruction
   artifact 15593822563 (AMD EPYC 9V45, R 4.6.2, RTMB 2.0, TMB 1.9.25),
   combined with `dev/combine-benchmark-baseline.R`. New values as a
   fraction of the old (same 136 rows): tape sizes 0.28-0.39, instruction
   counts 0.41-0.46, peak RSS 0.42-0.98; structural sizes and allocations
   unchanged; fit counts 0.95-1.04. The old baseline was measured on an EPYC
   9V74, so its timing rows are not a like-for-like comparison (cases this
   change does not touch are also about 27% faster); timing and count rows
   are recorded, not gated against the baseline.

## Apply

```bash
cd /path/to/opal
git fetch origin copilot/tape-catch-at-age-products
git checkout copilot/tape-catch-at-age-products
git am /path/to/opal-sandbox/opal-patches/172-atomic-matmul/*.patch
```

The first two patches are already on the PR branch (`56df161`); to add only
the baseline refresh:

```bash
git am /path/to/opal-sandbox/opal-patches/172-atomic-matmul/0003-*.patch
```

## Verified

R 4.6.2 with the package versions of opal's `renv.lock` (RTMB 2.0,
TMB 1.9.25; `shared/setup/install-r-opal.sh`), opal installed from the
patched tree. The same checks on R 4.5.3 with TMB 1.9.23 gave the same
results.

* The series applies with `git am` to a clean checkout of `f462cd8` and
  gives a tree identical to the one it was exported from.
* `test-atomic-matmul.R`: 3 tests, 105 expectations, 0 failures (about 70 s,
  nearly all of it building the IO yellowfin objects).
* Tape sizes (operations): Opakapaka 191,020 scalar, 74,009 atomic; IO
  yellowfin AGE-SF 2,880,989 scalar, 899,982 atomic.
* With `.opal_matmul()` changed to ignore the option, the new tape check
  fails (the option-off Opakapaka tape is then 74,009 operations), so it
  catches the case it was added for.
* `test-likelihoods-length.R`, `test-likelihoods-schemes.R`,
  `test-likelihoods-weight.R`, `test-model-weight-integration.R`,
  `test-composition-schemes-reporting.R` and `test-osa-residuals.R`: 0
  failures, 0 errors.
* Not run locally: the full test suite and `R CMD check`. On the PR branch
  at `56df161`, CI passed R-CMD-check, test-coverage, selftest, pkgdown,
  document and the memory job; `timing-ab` failed only the Opakapaka
  fit-count gate (BASE `dev` 205/130/128 fn/gr/iterations, HEAD
  241/146/144), as on `f462cd8` before these patches.
* `0003`: applies with `git am` to a clean checkout of `56df161` and gives
  a tree identical to the one it was exported from;
  `test-benchmark-models.R` (101 expectations, the live benchmark skipped
  without `OPAL_BENCHMARK=true`) and `test-atomic-matmul.R` pass against the
  new baseline.

## Opakapaka fit-count gate

The PR's `timing-ab` gate fails HEAD when its two-pass `nlminb` fit of the
Opakapaka quickstart model needs more than 10% more objective calls,
gradient calls or iterations than BASE on the same runner. The atomic
product changes the objective and gradient in the last digit, which changes
`nlminb`'s path, not where it ends:

* On CI HEAD needed 241 objective calls against BASE's 205 (+18%); locally
  (R 4.6.2) the same fit needed 213 against 228 (-7%).
* From 10 jittered starts the median HEAD/BASE count ratio is 1.01 (range
  -17% to +14%); final objectives agree within 6e-9 (one start reaches the
  other of the model's two optima, 1832.41 against 1831.67, which BASE also
  reaches from other starts).
* The fit still takes about a third of the time (opaka_fit median 0.34x).

Refreshing the baseline does not change this gate, which compares BASE and
HEAD. Issue #172 says to report the counts in the PR rather than change the
code; a more robust gate (several starts, or gating on the final objective)
belongs in a separate issue.

## Not done / notes

* The unmapped rebuild in the test calls `MakeADFun(cmb(opal_model,
  fit$data), ...)` directly, without `.opal_runtime_data()`, `random` or
  `makeadfun_args`. Both sides of each comparison are built the same way, so
  it is still a valid A/B; it only matters for fits with
  `lambdas$prior_mapped_only`.
