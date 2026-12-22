# Review: #288 convergence at bounds (`288-converged-at-bounds`)

Reviewer session, 2026-12-15. Fork branch `288-converged-at-bounds` at
51a3dbf (one commit), base `upstream/dev` 5a24c5c. Read: `CLAUDE.md`,
`opal-patches/ORCHESTRATION.md`, the plan, the issue draft (#20 on the
milestone 1 branch), the worker's `notes.md`, `pr-draft.md` and `trial.R`
(e54aa43). R 4.6.2; head and base installed in separate libraries.

Counts: **0 blocking, 3 should-fix, 5 nits, 2 design questions**.
The change implements the agreed design. All 7 new tests and the 2 changed
#183 tests fail on 5a24c5c and pass at 51a3dbf. Full suite and R CMD check:
see "Suite and check" at the end.

## Should-fix

### S1. A parameter at a bound with a rounding-level gradient is dropped from the Hessian test (plausible)

`R/opal-lifecycle.R:759-762`. `held` counts any parameter within tolerance
of a bound with `gradient > 0` (lower) or `< 0` (upper), however small the
gradient. The Hessian criterion then ignores it, and when every parameter is
held it is skipped (`all(held) -> TRUE`). The KKT second-order argument for
dropping a parameter needs a strictly active bound (a multiplier clearly
non-zero). A weakly active parameter (gradient about 0) still needs positive
curvature. Without it, a flat (unidentified) parameter that sits at its bound
with a gradient of 1e-14 passes the check. Before this PR it failed on the
Hessian.

Reproduced (the decision, not a real flat model): on the quickstart interior
optimum (`newton_steps = 5`), bounds were moved onto the fitted values on the
outward side of each parameter's gradient. Then 126 of 127 parameters are
"held" with gradients of 1e-16 to 1e-11, `max_gradient_kkt` is 0, and
`positive_hessian` is TRUE without any Hessian test. The warning lists 126
parameters. The quickstart Hessian happens to be positive definite, so the
result is right here. On a model with a flat parameter parked at a bound it
would not be (the worker's test 5 mocks exactly that path).

Fix: keep the strictly active rule for the gradient criterion. Test the
Hessian on the free parameters plus the weakly active ones, for example
those held with `abs(gradient) <= gradient_tolerance`, whose gradient passes
anyway. Optionally list only strictly active parameters in the warning.
Add a test: a parameter at a bound with gradient 1e-12 and a mocked
non-positive-definite Hessian must fail.

### S2. `metrics$status` is "converged" for fits that fail (verified)

`R/opal-lifecycle.R:770`. `status` depends only on `any(held)`. A fit with
`convergence = 1`, or one failing the gradient, Hessian or biology criteria,
still gets `"converged"` or `"converged at bounds"`. Reproduced: the README
quickstart fit with defaults on 51a3dbf has `passes FALSE`, `status
"converged"`. The PR's own test 3 asserts `status == "converged"` for a
failed check (`test-converged-at-bounds.R:73`), and test 4 asserts
`"converged at bounds"` with `convergence = 1`. Users who read `status` and
skip `passes` get a wrong answer.

Fix: set `status` from `passes` (`"converged"`, `"converged at bounds"`,
`"not converged"`), or rename it to something like `bounds_status`
(`"interior"`/`"at bounds"`). Adjust tests 3 and 4 and the docs to match.

### S3. `opal_profile()` keeps its own raw-gradient rule (plausible)

`R/opal-sensitivity.R:73-84`. The profile table's `passes` is
`max(abs(gr)) <= 1e-3`, with no KKT mask. A profile point whose conditional
fit puts a nuisance parameter on a bound (common at extreme profile values)
fails there, though `opal_check()` would now pass it. This is the same fix
not applied to a sibling. Either use `.opal_kkt_gradient()` there (and
report `max_gradient_kkt` next to `max_gradient`), or file a follow-up issue
and name it in the PR text. Not run: no profile fixture puts a parameter on
a bound.

## Nits

* N1. `R/opal-lifecycle.R:714`: `#` instead of `#'`. roxygen drops the
  paragraph break, so in `man/opal_check.Rd:79-80` the lambda-identifiability
  paragraph runs on from the at-bounds one (verified; re-running roxygen gives
  the committed Rd, so there is no `document.yaml` churn).
* N2. `R/opal-lifecycle.R:497`: `format(at_bounds$bound_value, digits = 6)`
  formats the vector together, so values are padded and switch to a shared
  notation. Verified: `"log_B0 at its upper bound ( 8.41163e+00)"` when
  several are held. Use `vapply(..., format, digits = 6)` or `signif()`.
* N3. The warning, the `summary()`/`print()` line and the progress line list
  every held parameter: 126 names in N2's case, mostly `init_rdev_a[i]`. Cap
  the list, for example the first 5 and then "and k more", and keep
  `metrics$at_bounds` complete.
* N4. `R/opal-lifecycle.R:443`: a failed at-bounds fit's progress line reports
  the raw `max_gradient`. The deciding value is `max_gradient_kkt`.
  `opal_multistart()`'s table (`max_gradient`, `positive_hessian`,
  `check_passed`) can likewise show gradient 11 with `check_passed TRUE`,
  and has no status column.
* N5. `R/opal-mcmc.R:95-99`: the at-bounds warning comes before
  `.opal_obj_flag(check, ...)` and the other argument checks, so a call with
  invalid arguments warns and then errors. Move it after the validation.

## Design questions (not blocking)

* D1. `positive_hessian` changes meaning (free block) under the same name,
  and `positive_hessian_full` is added. Stored records and `opal_compare()`
  columns mix the two meanings across versions without a validation-version
  bump. Keeping `positive_hessian` = full and adding
  `positive_hessian_free` would avoid that. The agreed design allows either
  reading; the NEWS entry should say which one was chosen.
* D2. (DESIGN §2, principle 3) The fix advice in the warning is good. The
  issue also asked for an `opal_sdreport()`-style warning; opal has none, and
  the worker covered it with the estimability wording. Fine. Note it in the
  PR text as covered.

## Answers to the specific checks

1. **Edge cases**
   * Mapped-off parameters: `par`, `gradient`, `x$bounds` (normalised to
     `object$par`) and the labels (`.opal_expand_parameter_names(names(par))`)
     all use the estimated layout, so they line up. The quickstart map has
     mapped-off elements, and the labels came out right (`log_cpue_q[1]`,
     `init_rdev_a[i]`).
   * Random effects: verified with `small_opal_object(random = TRUE)` and
     `log_B0`'s lower bound 0.3 above its optimum. The fit passes with
     status "converged at bounds", the warning names `log_B0`, and the
     records' `kkt_masked` is `log_B0`. The Hessian is `optimHess()` of
     the Laplace marginal over the fixed effects only, so the free block is
     a fixed-effect block. The inner Hessian is not involved.
   * Every parameter at a bound: no error; passes with Hessian skipped (see S1).
   * NaN gradient: `.opal_kkt_held()` gives FALSE (not held),
     `max_gradient_kkt` is NaN, `is.finite()` fails the check. Correct.
   * Infinite bounds: tolerance 1e-8 when both are infinite (never held),
     `1e-8 * max(1, |bound|)` for a half-infinite range, as agreed. Note that
     1e-8 × 1e6 = 0.01 for a bound at 1e6, as designed.
   * Inward gradient at a bound: not held, fails (test 3; verified it fails
     on base too).
2. **Callers of the KKT helpers** (default tolerance now relative):
   * The Newton polish passes `bound_tolerance = 1e-8` explicitly, so it is
     unchanged. A parameter between 1e-8 and 1e-6 × range from its bound is
     free for the polish and held for the check. A polish step toward
     the bound is clipped onto it (`room`), so the two do not conflict.
   * Optimisation records (`.opal_optimise_attach()`, phase records
     `R/opal-phases.R:349,378`): `kkt_masked`/`max_gradient_kkt` now use the
     relative tolerance, the same rule as the check, which is the right
     choice (worker's open question 1). Only diagnostics change, and with
     nlminb's exact bound hits no test differs. `opal_compare()`'s
     `n_kkt_masked` can differ between fits recorded before and after;
     mention it in NEWS.
   * Multistart: warnings are captured into `table$warning` (not thrown), and
     selection uses `check_passed`, so at-bounds fits can now be selected as
     intended. See N4 for the table.
   * Profile: does not call the helpers (S3).
3. **Changed #183 tests** (`test-gradient-kkt.R`): the near-bound case is
   replaced at the new scale (1e-7 held, 2e-6 not, range 1). It still tests
   both sides and fails on base. The active-bound check test swaps
   `expect_false(passes)` + "check failed" for `expect_true(passes)` + the
   classed warning, and adds `status` and `at_bounds` assertions. Every other
   expectation is kept (raw > tol, KKT < tol, `kkt_masked`). Replaced, not
   weakened.
4. **Stored fits / `opal_read()`**: old records lack `status`/`at_bounds`;
   `summary()`, `print()` and `opal_mcmc()` guard with `is.data.frame()`, so
   they are unaffected. Re-checked the package's stored fits on 51a3dbf:
   `assessment_example.rds`, `io_yft_age_sf_fit.rds` and
   `opaka_quickstart_fit.rds` are interior, with the same result and no
   warning. `mcmc_fit.rds` and `opaka_mcmc_fit.rds` are not `opal_read()`
   files ("Invalid or modified Opal file payload"; this predates the PR, as
   they are read by other paths). With no version bump, a stored record that
   failed only because of a bound stays "failed" until it is re-checked, as
   agreed.
5. **Quickstart side observation**: reproduced on dev 5a24c5c (opal 0.2.1),
   so it was there before this PR. `opal_obj(opaka_quickstart_inputs()...) |> opal_fit()` with
   defaults: `convergence 0`, `max_gradient 5.77e-3`, Hessian positive
   definite, check **fails** with the warning "The fit check failed; results
   are retained." (plus nlminb's "NA/NaN function evaluation"). With
   `newton_steps = 5L` it passes (9.0e-12). User impact:
   * README "Quick start" (`README.md:182-190`, also the pkgdown home page)
     fits with the defaults, so a new user's first example warns that the
     check failed. Affected.
   * `vignettes/quickstart.qmd` uses `newton_steps = 5L` and explains the
     defaults' tolerance problem. Not affected.
   * `vignettes/assessment-tools.qmd:116` (the `opal_example_inputs()` model
     with defaults) passes (8.7e-5). Not affected.
   Suggest a separate small docs issue: add `newton_steps = 5L` to the README
   example. Not this PR.

## Checked and found clean

* The design is implemented as agreed: tolerance 1e-6 × range or
  1e-8 × max(1, |bound|); gradient criterion `max_gradient_kkt`; Hessian on
  the free block, with `positive_hessian_full` kept; other criteria unchanged;
  a classed warning with the fix advice; `print`/`summary`; `opal_mcmc()`
  warning; no validation version bump.
* The warning fires after the record is sealed, so the record survives
  `stop_on_failure = TRUE`.
* Interior fits: `max_gradient_kkt == max_gradient`, `positive ==
  positive_full`, no warning (test 1; also all 3 interior stored fits).
* Test hygiene: `local_mocked_bindings()` is scoped; no options, env vars,
  RNG, files or `setwd()`; there is a file-level fit cache, but it is
  read-only.
* Roxygen output matches the committed `man/opal_check.Rd`.
* No change to fitted values (`checked$fit$opt` identical; test 2).

## Suite and check

* Full suite at 51a3dbf (`NOT_CRAN=true`, installed package): 0 failed,
  0 errors, 3 skipped, 10406 passed. This matches the worker.
* `test-converged-at-bounds.R` against 5a24c5c: all 7 tests fail or error.
  `test-gradient-kkt.R` against 5a24c5c: the 2 changed tests fail (2 and 4
  failures), and the unchanged one passes.
* R CMD check (`--no-manual --ignore-vignettes`, built without vignettes):
  examples OK, tests OK, Status 2 NOTEs. Both NOTEs were already on dev
  (`.renvignore` hidden file; `head`/`tail` undeclared globals in the
  composition helpers).
* Scripts: edge cases and the quickstart reproduction were run from a
  scratch script against `/tmp/lib-head` (51a3dbf) and `/tmp/lib-base`
  (5a24c5c). They are not committed.

## Fix check: d6496a9 (fork `tmp-288-review-fixes`, one commit on 51a3dbf)

Reviewer session, 2026-12-15. Worker notes read at sandbox e299564.

Counts: **0 blocking, 0 should-fix open, 1 new nit (optional)**. S1, S2,
S3 and N1-N5 are resolved. N4's `opal_multistart()` table part was left
unchanged on purpose (out of scope); that is fine.

| Finding | Result | Evidence |
| --- | --- | --- |
| S1 | fixed | `R/opal-lifecycle.R:782`: `active <- held & abs(gradient) > gradient_tolerance`; only `active` parameters leave the Hessian test and fill `at_bounds`; `kkt_masked` still lists every held one. New test 8 (log_B0 parked on a bound at the interior optimum, full Hessian mocked non-PD) fails, with status "not converged"; it has 4 failures on 51a3dbf. My earlier vertex case (126 of 127 parameters held with gradients below 1e-11) now has 0 `at_bounds` rows, the full Hessian is tested, and there is no warning (verified). |
| S2 | fixed | `status` is set after `passes`: "not converged", "converged at bounds" or "converged". Tests 3 and 4 now expect "not converged", and test 4 still checks that `log_B0` is in `at_bounds`. Both fail on 51a3dbf. |
| S3 | fixed | `opal_profile()` uses `.opal_kkt_gradient()` with the candidate's bounds (the same layout as its `par`); `passes` uses `max_gradient_kkt <= 1e-3`; the new column is in both the success and the error rows, so `rbind` still works. Documented in Details. Callers: `plot_opal_profile()` uses only `value`, `delta` and `passes`; the assessment-tools vignette shows the table with `kable` (one more column); `test-assessment-tools.R` profile tests pass. No case-study or `dev/` caller. New test 10 fails (and errors) on 51a3dbf. |
| N1 | fixed | `#'`; `man/opal_check.Rd` has the paragraph break back. Roxygen regenerates `opal_check.Rd` and `opal_profile.Rd` unchanged (verified). |
| N2 | fixed | Values are formatted one by one (verified: "(8.41163)", "(7e+05)"). Covered by test 9. |
| N3 | fixed | `.opal_at_bounds_names()` shows the first five, then "and k more", in the warning, the summary line and the progress line; `metrics$at_bounds` stays complete. Test 9 (errors on 51a3dbf). |
| N4 | fixed (progress line) | A failed check's line now gives `max_gradient_kkt` (verified). Multistart table not changed (accepted). |
| N5 | fixed | `opal_mcmc()` warns after validating `check`, `check_args`, `...` and `sampler`. Verified: `check = "bad"` and `sampler = "nope"` error with no at-bounds warning. Not tested; a test is optional. |

New nit (optional): on a fit that fails on another criterion, the
progress line now reads "check failed (max gradient 5.16e-12); see the
warning" (verified with `convergence = 1`). The tiny gradient next to
"failed" can puzzle a reader. "max gradient of the free parameters", as on
the passed line, or no gradient, would read better.

Behaviour note, not a finding: a parameter at a bound whose outward
gradient is below `gradient_tolerance` (for example 1.9e-4 in the
random-effect case of the first review) is no longer warned about and has
status "converged". The PR text and NEWS describe this correctly.

Tests (`NOT_CRAN=true`, installed package, touched and related files only):

* d6496a9: `test-converged-at-bounds.R` 10 tests, 0 failures (53
  expectations); `test-gradient-kkt.R` 3 tests, 0 failures;
  `test-assessment-tools.R` 13 tests, 0 failures.
* 51a3dbf (all fixes reverted): tests 2, 3, 4 and 8 fail, and tests 9 and 10
  error. Tests 1 and 5-7 pass, as expected, since they are unchanged.
  The worker's notes say "5 of 10"; I count 6 (test 2 fails on the summary
  wording). Each new or changed test fails without its fix.
* Full suite and R CMD check not re-run (scope); the worker reports 0
  failures, 10420 passes and the same 2 NOTEs.

## Copilot round check: cb57809 (fork `tmp-288-copilot-fixes`, one commit on d6496a9)

Reviewer session, 2026-12-15. Comments: `copilot-292.md` (sandbox
5190bac); worker's replies and notes: sandbox 6522121.

Counts: **0 blocking, 0 should-fix, 1 nit (optional)**. All five fixes do what their
comments ask, and the five replies are accurate.

| Comment | Result | Evidence |
| --- | --- | --- |
| C1 (wording of a failed check) | fixed | `passed` argument to `.opal_at_bounds_warning()`. Verified: with `convergence = 1` the warning reads "The fit has parameters at bounds: log_B0 at its upper bound (8.36163). Its gradient points out of the bounds: ..." and does not say "converged" or "constrained optimum". Passing checks keep the old text. |
| C2 (`at_bounds` from every held parameter) | fixed | `at_bounds` and `status` use `held`; only the Hessian reduction uses `active`. This keeps the substance of S1 (a weakly active parameter's curvature is still tested). Verified on my vertex case: 126 rows, status "converged at bounds", the full Hessian tested, the warning and print shortened to 5 names plus "and 121 more". Docs updated. |
| C3 (`opal_mcmc()` without a current check) | fixed | `.opal_fit_at_bounds()` uses the current check's `at_bounds` if it has one. Otherwise it uses the stored final-point gradient (no runtime built), or else a gradient from `opal_rtmb(x, fresh = TRUE)`. Cache (#270), verified: on both paths the cache's `order` stays at 4 entries and `checked` at 4. A fresh runtime is never `.opal_cache_put()`, and its checked-id record is the same id that the sampler's own fresh runtime records on the next line. The caller's cached runtime is the same object with an unchanged `last.par`. The only cost is one extra tape for a fit that has no stored gradient (made with `opal_attach_fit()` or before #183), and only when MCMC is run. |
| C4 (`summary()$checks$fit` plain) | fixed | `checks$fit` is again "passed"/"failed"/"not run"/"stale". The names are in `summary()$at_bounds` and printed by `print.summary.opal_obj()`. Consumers grepped in opal `R/`, `vignettes/`, `dev/`, `data-raw/` and `inst/`, and in the sandbox case studies and shared code: `checks$fit` is read only by `opal_grid()` (`R/opal-sensitivity.R:181`) and `opal_grid_mcmc()` (`:202`), both exact "passed" comparisons that now work. `checks$mcmc` readers (`:204`, `:225`, `R/opal-posterior.R:84`) never changed. The status strings and `at_bounds` are read only inside the #288 code. The io-yft vignette's "passed"/"failed" strings are its own. The sandbox has no consumers. The tests use `checks$fit` only in `test-biological-validation.R` ("stale"), which passes. |
| C5 (profile with an infinite raw gradient) | fixed | `is.finite(kkt$max_gradient)` added. The test mocks `.opal_kkt_gradient()` (scoped). |

Nit (optional): the `summary.opal_obj` `@return` says only "a compact
list"; it could name the new `at_bounds` field (character, the current fit
check's parameters at bounds).

Behaviour note (as Copilot asked; not a finding): every held parameter is
now warned about, including those with a rounding-level outward gradient,
as SS3 does. The random-effect case from the first review (`log_B0`,
gradient 1.9e-4) warns again.

Tests (`NOT_CRAN=true`, installed package):

* cb57809: `test-converged-at-bounds.R` 14 tests, 0 failures (69
  expectations); `test-gradient-kkt.R` 3/3; `test-assessment-tools.R` 13/13;
  `test-biological-validation.R` 3/3.
* d6496a9 (fixes reverted): 7 of the 14 tests fail (1 also errors). C1 and C4
  are in "fails on the other criteria", C4 in "passes with a warning" and the
  `opal_grid()` test, C2 in "weakly active" and "small outward gradient", C3
  in the `opal_mcmc()` test, and C5 in the profile test. Every new or changed
  test fails without its fix. The worker's notes say 8; I count 7.
* Roxygen regenerates the committed Rd files unchanged. The full suite and
  R CMD check were not re-run (scope); the worker reports 10438 passes and
  the 2 NOTEs already on dev.
