# Pre-PR review: `274-start-check-newton` (#274)

Head 3b2c370 on `upstream/dev` 3efc6f8; diff 4 files, +108/-6. Reviewer did
not write the code. Report only.

**Counts:** blocking 0, should-fix 1, nit 6, design questions 1.

## Blocking

None.

## Should-fix

### S1. PR text blames "Cooperlake kernels" in general; the evidence supports "this OpenBLAS on this CPU" (plausible)

`pr-draft.md` (Cause), `notes.md` (Cause, probe 3), and the NEWS entry.
The text says OpenBLAS 0.3.20 "selects its Cooperlake kernels, which give wrong
results". OpenBLAS 0.3.20 predates Sapphire/Emerald/Granite Rapids model IDs
and, for an unknown Intel model, guesses the core from the CPUID flags
(AVX-512 BF16 gives Cooperlake). The Xeon 8573C (Emerald Rapids, which the
notes say also has AVX-512 and AMX) would then also run the Cooperlake
kernels, and probe 1 found it healthy (2 jobs, 9 iterations). The probes did
not log the OpenBLAS core on the 8573C, so this is not settled either way.
Here (OpenBLAS 0.3.34, `OPENBLAS_CORETYPE=Cooperlake`) the check passes.
If the 8573C does run Cooperlake, the fault is a property of 0.3.20's
kernels or parameters *on the 6973P-C* (cache or topology dependent blocking,
for example), not of the Cooperlake kernels as such. The fix and the check do
not depend on this; only the wording does.
**Fix:** reword to "on this CPU, the kernels OpenBLAS 0.3.20 selects
(Cooperlake) give wrong results", in the PR text, notes and NEWS, or record
`OPENBLAS_VERBOSE=2` on an 8573C runner to support the stronger claim.

## Nits

* **N1. The exact check's healthy path has not run on the other hosted CPUs
  (plausible gap, low risk).** Probe 4 ran `setup-opal-env` only on 6973P-C
  jobs, and probe 3 (other matrices) also only there; probe 1 ran on the
  other CPUs but had no BLAS check. Numerically it cannot false-positive:
  here the relative errors are 4e-16 to 1.4e-15 against the 1e-8 tolerance
  (seven orders of margin; condition numbers 317 and 1571), and the check
  passes with each of `OPENBLAS_CORETYPE` Prescott, Core2, Nehalem,
  Sandybridge, Haswell, Zen, SkylakeX and Cooperlake, threaded and with one
  thread (**verified**). After the PR opens, confirm each CI job logs
  "BLAS check passed".
* **N2. `.github/actions/setup-opal-env/action.yml` Check BLAS step:** exit
  status 1 also comes from an R error, so any failure of the script is
  reported as an OpenBLAS fault and Haswell is set. Harmless: the second run
  would fail too and fail the step. Optionally, have the script exit 2 on a
  fault and test for that.
* **N3. `check-blas.R` duplicates `.opal_blas_faulty()`.** This is necessary
  (the script runs before renv restores) and both files say so. Drift risk
  only; keep the two in one commit when either changes.
* **N4. `R/opal-object.R` advice:** if `extSoftVersion()[["BLAS"]]` is empty
  (some R builds), the message reads `(... (n = 40); )`. Cosmetic.
* **N5. `instructions` job (pr-draft benchmark paragraph):** cachegrind
  synthesises its own CPUID without AVX-512, so under valgrind OpenBLAS
  probably selects Haswell-class kernels on any AVX-512 runner already. The
  "would count Haswell kernels rather than the baseline's" caveat likely
  overstates the difference (plausible, not checked). No code change.
* **N6. New test, line 1:** `expect_identical(.opal_blas_faulty(), character())`
  makes the test suite fail on a machine with a faulty BLAS (a 6973P-C
  without the variable). This is arguably what we want. If it is
  intentional, a short comment would help.

## Design questions (non-blocking)

* D1. (DESIGN §2, diagnostics) A faulty BLAS also breaks fixed-effect work
  (`sdreport` Hessian inversion) and the article's other chunks, but opal
  diagnoses it only on a twice-failed random-effect start check. A cheap
  `.opal_blas_faulty()` call in `opal_check()` or the `sdreport` failure
  path would cover the rest. The worker raised this as an open question; it
  is reasonable as a follow-up issue rather than in this PR.

## Checked and clean

* **BLAS self-check correctness:** deterministic matrices, the BLAS-free
  references (`colSums` of element-wise products) are independent of BLAS,
  and the tolerances are relative to the largest element. A 1e-6
  perturbation of one Cholesky element is detected at both sizes
  (**verified**). It runs in 0.3 s. `--vanilla` skips the repository's
  `.Rprofile` (renv) and setup-r's site profile. Base R only, and works on
  oldrel.
* **Composite action in every workflow:** used by R-CMD-check (3 R versions),
  pkgdown, render-rmarkdown, document, test-coverage, selftest,
  copilot-setup-steps and benchmark (memory, timing-ab, instructions); all
  on `ubuntu-22.04` (weekly-dev-report does not use it). The step comes after
  `setup-r`, so `Rscript` is on the PATH. `if ! ...` stays safe under the
  composite bash's `-e`. The re-check failing fails the step.
  `GITHUB_ENV` written in a composite step applies to all later steps of the
  job, including the vignette/article steps. No workflow sets
  `OPENBLAS_CORETYPE` itself. On a healthy runner, nothing is written.
* **timing-ab:** the action comes from the HEAD (merge) checkout; the BASE
  and HEAD installs and `dev/run-benchmark-ab.R` children inherit the same
  environment, so the A/B stays like for like. The workflow-level
  `OPENBLAS_NUM_THREADS=1` still catches the fault (the one-thread Cholesky
  fails, probe 3). `run-benchmark-instructions.R`'s `system2(env = ...)`
  adds to the inherited environment, so the variable reaches the valgrind
  children.
* **opal error path:** `.opal_blas_faulty()` runs only when both attempts
  failed in the inner stage (the old advice condition). The 0.2.1 retry,
  its success message, the hessian-stage stop and the `reason` text are
  unchanged. Stored-fit rebuilds and refits (`check = FALSE`) never reach
  `.opal_runtime_start_check()`. No exported API or contract change, and no
  Rd/NAMESPACE change needed (internal).
* **Test integrity:** the new test passes on the head (file: 19 tests, 0
  failures). It fails on `upstream/dev`'s `R/opal-object.R` (object not
  found). It also fails with `.opal_blas_faulty()` kept and the advice
  wiring disabled (**verified**, both). No leaks: `Sys.getenv()` and
  `options()` are identical before and after the file, the mock is
  `local_`, the package tree is clean afterwards, and no existing
  expectation was loosened.
* **Evidence for the diagnosis:** 6973P-C runners failed on 21 of 21
  occasions, other CPUs passed on 45 of 45 (probe 1). The BLAS faults and the
  Haswell, SkylakeX and Prescott remedies agreed on 6 of 6 runners (probe 3),
  and probe 4 ran the PR's own commit. The case against a retry (with
  `tol10 = -Inf` it fails 7 of 7 times; TMB does not support `super = FALSE`)
  is supported. The probe scripts match the tables. See S1 for the one
  over-generalisation.
* NEWS stays in `pr-draft.md` (no `NEWS.md` edit), as the orchestration
  rules require.
