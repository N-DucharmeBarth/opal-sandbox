# Pre-PR review: `284-blas-check-wider` (#284)

Head e0e3bde on `upstream/dev` 7b0d350; one commit, 7 files, +229/-33. The
reviewer did not write the code. This is a report only.

**Counts:** blocking 0, should-fix 3, nit 5, design questions 2.
Contract sweep: 5 findings (S2, N1, N2, N3, D1). Item checks: 3 (S1, S3, N4).

## Contract sweep

These are the assumptions the change and its consumers make, and the input
tried against each. Cases marked "ok" end in a correct result.

| Assumption | Input or state tried | Result |
| --- | --- | --- |
| The probe errors are swallowed and the failure path's own error survives | `.opal_blas_faulty()` mocked to `stop()` | ok for the messages. But `opal_check()` records `metrics$blas = character()`, the "healthy" value (**N2**) |
| A NaN or NA result is a fault | NA in the cross product (drift test); `bad()` uses `!isTRUE(error <= tol)` | ok |
| The library name may be empty | `extSoftVersion()[["BLAS"]] == ""` is guarded by `nzchar()` | ok |
| The probe runs only after a failure | at-bounds fit, full Hessian not PD, free block PD (passing check) | **S2**: probed, fault recorded, nothing said |
| Every path probes at most once per call (PR text) | `opal_fit(verbose = 1, newton_steps = 3)` with polish `not_pd` and a failed check | **N1**: 2 probes in one call; `memo` is never passed in production |
| `opal_check()` probes whenever a factorisation fails | `.opal_hessian_pd()` mocked to error with dpotrf (the tryCatch error branch) | **N3**: no probe, no advice |
| Called inside a tryCatch | `get_cor_pairs()` and projection stops are inside error handlers; `opal_check()` probe inside `tryCatch` | ok |
| Repeated calls | 3 `opal_check()` calls on a faulty machine | 3 probes (no cross-call memo). 0.28 s each; acceptable |
| Random effects | attach-time non-finite objective with `rdev_y` (new test), `optimHess` branch of `opal_check()` | ok |
| Readers of `metrics` | `.opal_fit_columns()` reads scalars by name; `print()`/`summary()` read `at_bounds`/`max_gradient*`; no metric-name whitelist; `.opal_validation_version` unchanged (additive field) | ok; `blas` is never shown (D2) |
| #288 at-bounds warning order | at-bounds warning still first, classed `opal_converged_at_bounds` | ok |
| Error-message formats matched by tests | `test-diagnostic-utilities.R:64`, `test-projection-workflows.R:44` (unanchored prefix), `test-fit-verbose.R:50` (progress line); sandbox: no consumers (one comment) | ok |
| `check-blas.R` exit codes used by `setup-opal-env` | healthy run, a gemm fault injected, an R error; `source()`/`sys.source()` | 0 / 2 / 1 as before; sourcing defines the functions only (**verified**) |
| Condition classes | `stop_on_failure = TRUE` with a fault | `simpleError`: no class (**D1**) |

## Blocking

None.

## Should-fix

### S1. The drift test does not compare the matrices or tolerances (verified)

`tests/testthat/test-blas-check.R:4-37`. Both sides get the same mocked
`results(a, b)`, but each builds its own `a`, `b` and tolerances. The only
perturbation is 1e-5 or 1e-12 on `ab[1,1]`, plus NA and NULL. I ran the real
test file against mutated copies of `check-blas.R`. It **still passes** in four
of six cases:

* the matrix changed (`sin(i * 0.7)` -> `sin(i * 0.71)`);
* both tolerances 100x tighter (1e-8 -> 1e-10);
* the syrk/chol tolerance 1e5x looser (1e-8 -> 1e-3);
* the script's own `blas_results()` without its `tryCatch` around `chol()`.
  The test never calls the script's `blas_results`.

It fails, as it should, for other sizes (`c(40L, 100L)`) and for an inverted
NaN rule. So the "same checks, matrices and tolerances: a test compares them"
claim in both file headers and in the PR text holds only for the fault names
and gross errors.

**Fix:**
1. Have the mocked `results` record its `(a, b)` arguments, and
   `expect_identical()` the recorded inputs of the script and the package.
2. Perturb each of `ab`, `s` and `r` at about 0.5x and 2x its tolerance,
   relative to the reference maximum (so a tolerance change flips the result).
3. Run the script's `blas_results` against `.opal_blas_results` on real BLAS
   and on a mocked failing `chol`.

### S2. A passing at-bounds check runs the probe and records a fault without saying so (verified)

`R/opal-lifecycle.R:807-810` probes on `!positive_full`. With #288,
`positive_full` can be FALSE while the check passes: a strictly active
parameter is removed from the Hessian test. I reproduced this with the #288
quickstart `at_bound` fixture and `.opal_hessian_pd` mocked FALSE for the full
Hessian only (as in `test-converged-at-bounds.R`), with the probe mocked faulty:

* `passes = TRUE`, one probe, `metrics$blas = "Cholesky factorisation (n = 40)"`;
* no warning mentions BLAS;
* `print()` and `summary()` do not show it.

This contradicts "only after the failure" (PR text). It also costs about 0.3 s
on every check of such fits (multistart and grid runs check every fit).

**Fix:** probe on `!positive` (the criterion that fails the check) or the
estimability error only. Alternatively, keep `!positive_full` and add the
advice to the at-bounds warning when `length(blas) > 0`.

### S3. `metrics$blas` is not documented in `opal_check()` (verified by reading)

`R/opal-lifecycle.R:~726-741`. The roxygen lists `status`, `at_bounds`,
`kkt_masked`, `max_gradient`, `positive_hessian_full` and
`lambda_identifiability`, but not the new `blas`. Only NEWS mentions it, and
its three states need explaining: absent (not probed), `character()` (probed,
healthy) and faults.

**Fix:** add one sentence and re-document.

## Nits

* **N1. The PR text says "each function runs them at most once", but the memo
  is dead code (verified).** One `opal_fit(..., verbose = 1L)` whose polish
  stops `not_pd` and whose check fails probed twice. No production caller
  passes `memo`. Either thread one memo from `opal_attach_fit()` through the
  polish and the check, or drop the `memo` argument and its test and reword
  (notes.md already says each path probes once).
* **N2. A probe that errors is recorded as healthy (verified).**
  `.opal_blas_check()` returns `character()` on error, so
  `metrics$blas = character()` reads as "probed, no fault". Record
  `NA_character_`, or leave `blas` unset, when the probe itself failed.
* **N3. `opal_check()`'s error branch never probes (verified with a mocked
  dpotrf error).** Low likelihood: `.opal_hessian_pd()` catches `chol()`
  errors and pre-checks non-finite values. Optional: probe in the `error =`
  handler too.
* **N4. The drift test is skipped under `R CMD check` (verified).** `.github`
  is in `.Rbuildignore`, so the test runs only from a source tree
  (`devtools::test`; probably `covr::package_coverage` in test-coverage,
  which runs the source `tests/`; not run here). Say so in the PR text. It
  could switch to `OPAL_SOURCE_ROOT` after #243, as notes.md says.
* **N5. The fixed-effect non-finite objective at attach**
  (`R/opal-fit.R:~677`, the second branch) gets no note. This is consistent
  with the issue's scope (random effects only); listed for completeness.

## Design questions (non-blocking)

* **D1. (DESIGN §8, conditions table)** The BLAS diagnosis is message text on
  unclassed conditions. The sibling diagnostic in the same function (#288's
  at-bounds warning) is classed, and §8 makes validation messages
  `opal_<id>` + `opal_condition`. A class such as `opal_blas_faulty` on the
  check warning and the three errors would let `opal_multistart()`, grids and
  case-study scripts detect the fault without matching text. #274's start
  check error would need the same.
* **D2. (DESIGN §2, diagnostics)** The issue's optional item ("so a user can
  confirm a machine is healthy") is not met: healthy fits are never probed,
  and `blas` is not shown by `print()` or `summary()`. Options are an
  exported `opal_blas_check()`, or a line in `print()` when `blas` is present.

## Checked and clean

* **Advice text drops no remedy.** The start-check message is byte-identical:
  the #274 tests in `test-random-effect-validation.R` pass unchanged. Every
  new message keeps `OPENBLAS_CORETYPE (e.g. to Haswell)` and "another BLAS
  library". `get_cor_pairs()` and the projection keep their
  `check_estimability()` sentence; the attach error keeps its explanation.
* **Probe cost.** `.opal_blas_faulty()` takes 0.28 s here (OpenBLAS 0.3.34;
  the script alone takes 0.035 s); it is "well under a second". It runs only
  on the listed paths, apart from S2. Memoisation: see N1.
* **CI script.** Exit 0 when healthy, 2 on an injected fault, 1 on an R
  error (**verified**), as `setup-opal-env` expects. `sys.nframe() == 0L`
  holds under `Rscript --vanilla file` and not under `source()` or
  `sys.source()`. It still uses base R only.
* **Test integrity.** The new file passes 29 of 29. Each change, reverted on
  its own and installed into a separate library, fails its test (**verified**,
  6 variants):
  * `opal-fit.R`: attach;
  * `utils.R`: `get_cor_pairs`;
  * `projections.R`: MVN;
  * the polish hunk: polish;
  * the `opal_check()` probe: 4 expectations;
  * the warning text only: 1 expectation.

  No leaks: `Sys.getenv()` is identical before and after; the only changed
  options are set by package loading (spam, TMB); the package tree is clean.
  Mocks are `local_`. No existing expectation was loosened or skipped.
* **Downstream.** The helpers are internal (no NAMESPACE or Rd change). No
  `opal_globals()` need (namespace functions). Nothing in `dev/`,
  `data-raw/`, the vignettes or the sandbox case studies reads `metrics$blas`
  or matches the changed messages.
* **Full suite** (installed head, `NOT_CRAN=true`, `test_dir`): 0 failures,
  0 errors, 3 skips (benchmark, selftest), 10761 passes.
* **`R CMD check`** (`--no-manual --ignore-vignettes`,
  `_R_CHECK_FORCE_SUGGESTS_=false`): Status 2 NOTEs (the hidden
  `.renvignore` file and undeclared `utils` `head`/`tail`; both predate this PR,
  as #274 found). Tests: 0 failures, 7 skips, 10730 passes. The drift test
  is among the skips ("check-blas.R is not available", N4).

## Fix check (fork `tmp-284-review-fixes` 388e01f on e0e3bde)

**Counts:** blocking 0, should-fix 0, nit 2 (new). S1, S2, S3, N1 and N2 are
resolved. N3, N4 (now stated in the PR text), N5, D1 and D2 are left for the
user, as notes.md says.

### Resolved

* **S1 (verified).** I reran my mutants of `check-blas.R` against the new
  drift test. All seven now fail it:
  * the matrix changed: 1 failure;
  * both tolerances 1e-10: 3;
  * the syrk/chol tolerance 1e-3: 4;
  * the gemm tolerance 1e-6 (new mutant): 2;
  * no `tryCatch` around chol: test error;
  * sizes 40/100: 6;
  * the NaN rule inverted: 2.

  The test now records `(a, b)` on both sides, perturbs `ab`, `s` and `r` at
  0.5x and 2x their tolerance, and compares the two results functions. For
  `r`, the `[1, 1]` perturbation is exact in `crossprod(r)[1, 1]`.
  `.opal_blas_results()` now calls `.opal_chol()`, a plain `chol()` wrapper,
  so the check is unchanged.
* **S2 (verified).** The probe condition is now `!positive` or an
  estimability error. On the #288 `at_bound` fixture with the full Hessian
  not positive definite, the check passes with 0 probes and no `blas`. The
  new test in `test-converged-at-bounds.R` fails with the old condition.
* **S3 (verified).** `metrics$blas` is documented with its three states.
  `roxygen2::roxygenise()` (8.1.1, as in `Config/roxygen2/version`) leaves
  the tree clean. With the Rd reset to e0e3bde, it regenerates
  `man/opal_check.Rd` byte-identical to the hand edit, so `document.yaml`
  should not add a commit.
* **N1.** The memo and its test are gone. The PR text now says each failure
  path probes once and a call whose polish and check both fail probes twice.
  That matches the 2 probes I measured earlier.
* **N2 (verified).** A probe that errors gives `NA_character_`, gives no
  advice, and the failure warning says the BLAS check itself failed. The
  start check (`.opal_blas_found()`) treats NA as not found, so its
  "start from other values" advice stays.

### Each fix reverted (verified, separate installs)

| Fix reverted | Fails |
| --- | --- |
| `!positive_full` restored | the at-bounds probe test (`test-converged-at-bounds.R`) |
| `.opal_blas_check()` returns `character()` on error | 2 tests (advice, `opal_check()` probe) |
| NA warning branch removed | the `opal_check()` probe test |
| `.opal_chol()` back to `chol()` in `.opal_blas_results()` | the drift test |

### Short contract sweep of the new probe condition

| Case | Result |
| --- | --- |
| Estimability error other than "gradients are high", Hessian PD (mocked) | passes, 1 probe, fault recorded, no BLAS text (**F1**) |
| "gradients are high" error, Hessian PD | 0 probes, `blas` absent: ok |
| At-bounds fit, real `check_estimability()` (its own gradient test sees the active gradient) | 0 probes: ok |
| Random effects (`rdev_y`), Hessian not PD | fails, 1 probe, advice in the warning: ok |
| `scope = "mcmc"` without a posterior | error path, no probe, no `blas`: ok |
| `stop_on_failure = TRUE` with a fault | error with the advice: ok (unclassed, D1) |

### New nits

* **F1. A passing check can still probe through the estimability clause
  (verified, with a mock only).** `R/opal-lifecycle.R:814`: with a positive
  definite Hessian, an estimability error other than "gradients are high"
  probes, and a found fault is recorded but not reported. In practice the
  other errors come from a non-finite Hessian or gradient (`eigen()` on
  NA/Inf, or `if (NaN > 0.01)`), which already fail the check, so this is
  hard to reach. Optional: drop the clause, or require `!passes`.
* **F2. The PR text's Verification paragraph still lists "the memo"**
  (`pr-draft.md`, line 59), whose test was removed. Reword to "a check
  that errors (NA)".

### Tests (NOT_CRAN=true, installed 388e01f)

| File | Failures | Passes |
| --- | --- | --- |
| `test-blas-check.R` | 0 | 44 |
| `test-converged-at-bounds.R` | 0 | 72 |
| `test-random-effect-validation.R` (covers the changed start-check branch) | 0 | 91 |

## Copilot round check (PR 315; fork `tmp-284-copilot-fixes` 05a2fbe on 388e01f)

**Counts:** blocking 0, should-fix 0, nit 1 (new). C1 and C2 are fixed, and
the fix check's F1 is resolved by C2. The replies are accurate apart from G1.

### C1 and C2 (verified)

* **C1.** `opal_check()` now wraps each `.opal_hessian_pd()` call (full and
  reduced) in a `tryCatch`. An error fails the test, is kept in
  `metrics$hessian_error`, and appears in the failure warning ("The Hessian
  test failed: ..."). The probe runs, and the record keeps all its metrics
  (`record$error` is NULL). This works with random effects (the `optimHess`
  Hessian) and when only the reduced at-bounds test errors.
* **C2.** On a passing check with faults (reachable only through the
  estimability clause), a separate warning now says "... which makes the
  estimability check fail". A healthy probe gives no warning.
* **Replies.** Both describe the change and its tests correctly, and both
  carry the footer. See G1 for one wording point.

### No double warning (verified)

A failing check with faults gives exactly one warning naming the BLAS
library:

* not positive definite (W1);
* not positive definite plus an estimability error (W2);
* the Hessian test erroring, with random effects (R1);
* at bounds with the reduced test erroring (A1): 2 warnings in all, the
  at-bounds one and the failure one, with BLAS named once.

The pass-only warning is guarded by `record$passes`.

### `metrics$hessian_error`

It is set only when a Hessian test errored. `.opal_fit_columns()`
(`opal_compare()`/`opal_multistart()`) reads named scalars only.
`print()`/`summary()` read `at_bounds` and `max_gradient*`. `opal_grid()`
reads `summary()$checks`. The #288 fields are unchanged. Nothing else reads
`hessian_error`, and there is no metric-name whitelist.

`roxygen2::roxygenise()`, with the Rd reset to 388e01f, regenerates
`man/opal_check.Rd` identical to 05a2fbe.

### Short contract sweep of the new catch

| Case | Result |
| --- | --- |
| Healthy fits: quickstart interior, quickstart at bound, small RE, small FE | pass as before, 0 probes, no `blas`, no `hessian_error`; only the at-bounds warning (H2) |
| Random effects, Hessian test errors (LAPACK message) | fails, 1 probe, metrics kept, one warning with the error and the advice |
| An error that is not a factorisation error (`object 'foo' not found`) inside `.opal_hessian_pd()` | fails as before (it used to fail through `record$error` with empty metrics). Now the metrics are kept, the message is "The Hessian test failed: object 'foo' not found", and the probe runs (**G1**) |
| Passing check, estimability error, probe itself errors | `blas = NA`, no warning: consistent with the NA design (the advice needs faults) |

### Each fix reverted (verified, separate installs)

| Fix reverted | Fails |
| --- | --- |
| The catch around the Hessian test | the factorisation-error test |
| The "The Hessian test failed" text | the same test |
| The pass-only warning | the estimability-warning test |

### New nit

* **G1. The catch takes any error, not only factorisation errors.** See
  `R/opal-lifecycle.R:798-801`, the comment and the C1 reply ("a
  factorisation that errors"). A bug in `.opal_hessian_pd()` would now be
  reported as a failed Hessian test, with a BLAS probe, instead of as the
  check's error. Pass or fail is unchanged and the message keeps the
  original text, so this is harmless. Optionally, say "an error in the
  Hessian test" in the comment, roxygen and reply.

### Tests (NOT_CRAN=true, installed 05a2fbe)

| File | Failures | Passes |
| --- | --- | --- |
| `test-blas-check.R` | 0 | 54 |
| `test-converged-at-bounds.R` (healthy-check regression) | 0 | 72 |
| `test-hessian-pd.R` (healthy-check regression) | 0 | 38 |
