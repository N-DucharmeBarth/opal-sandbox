# Over-arching review 1: opal 0.2.2 release branch

Fork branch `release-0.2.2` at b5898ce, against upstream `main` e02006d
(0.2.1). The whole diff `e02006d..b5898ce` was reviewed as one release (31
files, +1784/-106): the five cherry-picks (#274 PR 283, #279 PR 286, #270
PR 290, #288 PR 292, #284 PR 315), the release commit e0cba6f and the
release-only text fix b5898ce. Read: `CLAUDE.md`, the 0.2.1 release devlog,
the release plan (orchestrator branch), the release worker's `notes.md`,
`release-pr-draft.md` and `fit-bundled.R` (576dd8c), and the five PRs'
reviews. Report only: nothing was pushed to the fork or upstream.

R 4.6.2 from `shared/setup/install-r-opal.sh`; 0.2.1 (e02006d) and 0.2.2
(b5898ce) built with `R CMD build --no-build-vignettes` and installed into
separate libraries on the same machine (4 cores, 15 GB). Scripts are next to
this file (`review-1-*.R`).

**Counts: blocking 0, should-fix 3, nit 6, design questions 1, pre-existing 1.**

The code is in good shape. All three should-fix findings concern the release
text or a label that is new in 0.2.2 and cheap to change before it ships. No
code change is needed for correctness.

## Blocking

None.

## Should-fix

### S1. NEWS does not say that `positive_hessian` changed meaning, and the compare and multistart tables now mix the two gradients (verified by reading and running)

`R/opal-lifecycle.R:799-813` and `R/opal-compare.R:20-31`. With #288,
`metrics$positive_hessian` is the Hessian test that decides the check: the
Hessian with the strictly active parameters left out. The full Hessian's
result moved to the new `positive_hessian_full`. NEWS lists
`positive_hessian_full` as new but does not say that the existing
`positive_hessian` changed. That is the 288 review's D1, which asked for one
NEWS sentence; it did not reach the release notes.

The readers make this visible. `opal_compare(what = "fit")` and
`opal_multistart()`'s table show `max_gradient` (the raw gradient over all
parameters), `positive_hessian` (the new meaning) and `check_passed`. For a
fit at bounds a row reads, for example, `max_gradient 1.43`,
`check_passed TRUE`. The tables have no `max_gradient_kkt` or `status`
column. Records stored by 0.2.1 and 0.2.2 also hold `positive_hessian` with
the two meanings under one validation version (see S2).

**Fix (text only):** add to the #288 NEWS entry: "`positive_hessian` is now
the result of the Hessian test that decides the check (the parameters held
at a bound left out); the full Hessian's result is `positive_hessian_full`.
`opal_compare()` and `opal_multistart()` still show `max_gradient` over all
parameters, so a fit that converged at bounds can show a large
`max_gradient` with `check_passed` TRUE." A `max_gradient_kkt` column in
those tables is a follow-up for `dev`, not for this release (it changes
their column layout).

### S2. Fit checks stored by 0.2.1 keep the old rule in 0.2.2 (verified)

`R/opal-validation.R:2`: `.opal_validation_version` stays
`"opal_validation_v3"`, so a check record written by 0.2.1 is still
current in 0.2.2. Reproduced: opal_baseline fitted and saved with 0.2.1, read
with 0.2.2 (`review-1-baseline.R`):

* `.opal_validation_current(y, "fit")` is TRUE; the record has no
  `status` or `at_bounds`, and `summary()` prints `Fit check: failed`
  without the at-bounds note;
* after `opal_check(y)` the summary reads `Fit check: failed (at bounds:
  log_B0)` and `status` is set.

So until the user runs `opal_check()` again, a fit that 0.2.1 failed only
because a parameter sat at a bound stays "failed" in `summary()`, in
`opal_grid()` and `opal_grid_mcmc()` (both read `summary(x)$checks$fit`,
`R/opal-sensitivity.R:181,202`) and in `opal_compare()`'s `check_passed`.
The release text says that fits saved with 0.2.0 or 0.2.1 "read unchanged",
which is true, but a user would expect the new rule to apply to them.

**Fix:** one NEWS sentence in the #288 entry: "Fit checks stored by an
earlier version keep their result; run `opal_check()` again to apply this
rule." The alternative, bumping the validation version so that every stored
check reads "stale", is a larger change than this maintenance release needs.
I recommend the sentence.

### S3. `status` reads "not converged" when the optimiser converged and another criterion failed (verified; the worker's review question)

`R/opal-lifecycle.R:834-835`, roxygen at `R/opal-lifecycle.R:724`, tests
`tests/testthat/test-converged-at-bounds.R:77,93,193`. My recommendation is
under "Review question: opal_baseline and `status`" below. In short: rename
the third value to `"check failed"` before 0.2.2 ships. `status` is new in
this release, so changing it later would be an API change.

## Nits

* **N1. NEWS #288 overstates the Hessian rule.** "the gradient and
  positive-definite Hessian criteria use the other parameters". The code and
  roxygen (`R/opal-lifecycle.R:717-721`) leave out only
  the strictly active parameters: a held parameter whose gradient is within
  `gradient_tolerance` stays in the Hessian test (288 review S1's fix).
  Suggested: "the gradient criterion uses the other parameters, and the
  Hessian test leaves out those whose gradient exceeds `gradient_tolerance`".
  This is the same kind of overstatement as Copilot's 0.2.1 catch.
* **N2. NEWS #279 counts are ambiguous and model dependent.** "(3 checks per
  fit before, `opal_profile()` with two values 4 before, now 2)" can be read
  as "a fit now 2". Measured here on the Opakapaka model with `rdev_y`
  random: a first fit 3 -> 1, `opal_profile()` with two values 6 -> 2 (the
  PR's fixture gave 4 -> 2). Suggested: "(a first fit: 3 before, now 1;
  `opal_profile()` with two values, e.g. 6 before, now 2)".
* **N3. NEWS #284 does not name the `hessian_error` metric** (a Hessian
  factorisation that errors is recorded and fails the test,
  `R/opal-lifecycle.R:824`) or the verbose Newton-polish note
  (`R/opal-lifecycle.R:377-379`). The roxygen documents `hessian_error`.
  Optional.
* **N4. The BLAS advice in a failed check always says "which makes the
  Hessian test fail"** (`R/opal-lifecycle.R:897`), also when the probe ran
  because the estimability check could not factorise the Hessian while the
  Hessian test passed and the check failed for another reason (plausible,
  not reproduced; needs a faulty BLAS). Wording only.
* **N5. Contract sweep, `opal.runtime_cache_size`:** `"4"`, `TRUE`, `2.5`,
  `-1`, `NA`, `c(1, 2)` all give a plain `simpleError` with a clear message
  at the first cache access (`opal_build()` before any optimisation); `Inf`
  and `0` work. Unclassed, as every error on `main` is (`.opal_abort()` is
  stage 1a). No action.
* **N6. `.opal_kkt_gradient()`'s default tolerance changed (1e-8 absolute
  -> relative to the bound range).** Besides the check, it changes the stored
  `optimisation$max_gradient_kkt`/`kkt_masked`, the phase records and
  `opal_profile()`'s new column in new fits (reporting only; the Newton
  polish keeps its explicit 1e-8, `R/opal-lifecycle.R:615`). Consistent with
  the check and covered by "a parameter within a small tolerance" in NEWS.
  No action.

## Pre-existing (not a 0.2.2 change)

**P1. opal_baseline's catch-reconstruction check always fails: one observed
catch is -1** (verified on 0.2.1 and 0.2.2). `opal_baseline_data$catch_obs_ysf`
has 4020 cells: 3052 positive, 967 zero and exactly one `-1`. The dynamics
treat a catch `<= 0` as no catch (`R/dynamics.R:264-294`), and the predicted
catch there is 0. `.opal_diagnose_report()` (`R/opal-validation.R:57-58`)
requires every observed catch to be `>= 0`, so `max_relative_catch_error` is
`Inf` and the biology check fails. Over the positive cells the error is
2.9e-14. Suggested follow-up issue (for `dev`): fix the bundled cell, or
treat observed catch `<= 0` as "no catch" in the reconstruction check
(compare only where the observation is positive, and require zero predicted
catch elsewhere), as the dynamics do.

## Review question: opal_baseline and `status`

*Is the failure pre-existing?* Yes. On 0.2.1 the check fails with
`catch_reconstruction` FALSE (P1), `convergence` 0, KKT gradient 6e-11 and a
positive definite Hessian; 0.2.2 gives the same, plus `log_B0` listed at its
upper bound. Gradient and Hessian criteria pass on both versions.

*Should `status` read "not converged" when only a non-convergence criterion
fails?* No. I recommend changing the label, not the rule:

* Keep `status` derived from `passes`. The 288 review's S2 showed that a
  `status` computed from the bounds alone said "converged" for failing fits,
  and users who read `status` without `passes` must not be told a failed fit
  is fine.
* Rename the third value from `"not converged"` to `"check failed"`. That
  is true for every failure: the optimiser (convergence code, gradient,
  Hessian), the bounds, the population or the biology. "not converged" is
  wrong whenever the optimiser converged and another criterion failed, as
  for opal_baseline (biology), a fit whose report has negative numbers
  (`valid_population`), or one outside its bounds.
* Alternatives considered: a `status` computed only from the optimisation
  criteria (convergence, KKT gradient, decisive Hessian), with `passes`
  as the overall verdict. That is more informative but puts a second verdict
  next to `passes` that can disagree with it, which is the confusion S2 of
  the 288 review removed. If the user wants that information, a separate
  field (for example `failed`, the names of the criteria that failed) is
  clearer than overloading `status`.
* Cost now: one string in `R/opal-lifecycle.R:834`, the roxygen line, three
  test expectations, `man/opal_check.Rd`. The same change is needed on `dev`
  (via the main-into-dev merge or a small PR). After release it would be a
  change to a documented value.

## 1. Code review (five areas, contract sweep first)

### Contract sweep

Consumers of the changed fields and functions, and the input tried against
each assumption:

| Assumption | Input or state tried | Result |
| --- | --- | --- |
| `summary()$checks$fit` is `"passed"`/`"failed"`/`"stale"`/`"not run"` (string equality in `opal_grid()`, `opal_grid_mcmc()`, `opal-reference-points.R`, `opal-posterior.R`) | at-bounds fit, failed check, 0.2.1 record | ok: the at-bounds note is a separate `at_bounds` field, printed only by `print.summary.opal_obj()` |
| `.opal_fit_columns()` reads scalar metrics by name | new `at_bounds` (data frame), `blas` (0, 1 or n values, or NA), `status` | ok: non-scalars become NA; `positive_hessian` changes meaning (**S1**) |
| A stored check record is judged by the current rule | 0.2.1 record read in 0.2.2 | stays current with the old verdict (**S2**) |
| `opal_mcmc()` finds at-bounds parameters | record without `at_bounds` (0.2.1 or `check = FALSE`) | ok by reading: `.opal_fit_at_bounds()` falls back to the stored gradient, then a fresh runtime |
| The cache option is a non-negative whole number | `"4"`, `TRUE`, `2.5`, `-1`, `NA`, `c(1, 2)`, `Inf`, `0` | error before optimisation or works (**N5**) |
| A held parameter needs a bound within tolerance | equal bounds, one infinite bound, both infinite | tolerances 0, 1e-8 x magnitude, 1e-8: ok; equal bounds give "held" (as a fixed value should) |
| The start check ran before `.opal_refit_runtime()` (#279 precondition) | every caller (`opal_attach_fit()`, `.opal_optimise()`), cache size 0, `opal_clear_cache()` between calls | ok: `opal_build()` records `checked` only after a passing check; a cleared cache checks again |
| `opal_profile()`'s table columns | error rows and fitted rows | both carry `max_gradient_kkt`; `plot()` uses `value`/`delta` only |
| Error messages matched by tests or the sandbox | BLAS notes are appended after the existing sentences | ok: prefixes unchanged |

### Bugs, consistency, downstream, tests, design

* **Bugs.** None found beyond the above. Checked: the cache's `order` and
  the two environments stay in step under eviction, a lowered limit, a
  suspended store (legacy constructor inside `opal_attach_fit()`, restored by
  `on.exit` on error) and `opal_clear_cache()`; `opal_rtmb(fresh = TRUE)`
  never stores; a fixed-effect object is rechecked after eviction (one
  evaluation, as documented); `.opal_obj_has_random()` treats a fully
  mapped-off random block as fixed effects. `opal_check()`'s probe runs on
  the deciding Hessian only, so a passing at-bounds fit does not probe (284
  review S2, fixed).
* **Consistency.** The KKT rule is now shared by `opal_check()`,
  `opal_profile()`, `opal_mcmc()` and the progress line; the compare and
  multistart tables are the sibling left behind (S1, follow-up).
* **Downstream.** pkgdown reference: every non-internal Rd topic is listed
  and every listed name exists (checked by script; `check_pkgdown()` could not
  run, see section 6). No vignette text depends on the old rule;
  `assessment-tools.qmd` and `phased-estimation.qmd` render with 0.2.2
  without errors. `timing-ab`: the harness files touched
  (`helper-benchmark.R`) are the PRs' own, unchanged from `dev`.
* **Test integrity.** Not re-run against reverted code (each PR's review did
  that); the release adds no test and loosens none. `test-blas-check.R` is
  skipped under `R CMD check` (`.github` is build-ignored) and passes from
  the source tree (54 expectations, 0 failures).
* **Design.** See D1.

## 2. Cross-PR interactions

* **#270 cache x #279 start check once (verified).** Start checks and runtime
  constructions per step, Opakapaka with `rdev_y` random (table in section
  5): a first fit 3 -> 1, a fit of a built object 2 -> 0, `opal_jitter()` on
  the fit 1 -> 0, `opal_profile()` with two values 6 -> 2, refit and
  `opal_check()` 0 -> 0. Runtime constructions are unchanged (4, 3, 1, 10,
  3): #279 removes evaluations, not tapes. With the default limit the cache
  holds 4 runtimes throughout (0.2.1: 2 -> 18) and peak RSS is 2.8 GB against
  6.1 GB. The `checked` record survives eviction and is cleared by
  `opal_clear_cache()`; `opal_build()` then checks again (by reading and the
  #270 tests).
* **#288 at-bounds x #284 BLAS probe x #274.** The probe in `opal_check()`
  runs when the deciding Hessian test fails or the estimability check cannot
  factorise, not on a passing at-bounds fit; its advice joins the failure
  warning or, on a passing check, its own warning, after the at-bounds
  warning (order tested). #274's probe stays in the start check's failure
  path, which #279 now reaches once per fit; the 279 final review verified
  the diagnosis on every path that still checks. The at-bounds rule does not
  touch the start check.
* **`opal_check()` metrics and `summary()` readers.** See the contract sweep:
  `opal_grid()`, `opal_grid_mcmc()`, `opal_compare()`, `opal_multistart()` and
  `opal_profile()` read only scalar fields or the check string; the risks are
  S1 and S2.
* **Stored fits from 0.2.1 (verified, `review-1-read.R`).** The fixed-effect
  and random-effect fits saved by 0.2.1 read with `opal_read(rebuild =
  TRUE)` in 0.2.2 with no start check (stored-fit branch), objective
  identical after `opal_check()`, `opal_report()` works, and `blas` is absent
  (no failure). The old check records stay current (S2).

## 3. No stage 1a leak

* **Re-cherry-pick (verified).** `git cherry-pick -m 1 -x` of 6e7878b,
  11d5520, 5a24c5c, 7b0d350 and 249d89c onto e02006d, in merge order: all
  five apply without conflicts, and the tree equals 6e97738's exactly. The
  order matches `dev`'s first-parent history.
* **Symbols.** Every function the added R code calls (143 names) is base R,
  a package dependency or defined on the branch; every `.opal_*` helper the
  diff names is defined. `opal_update()` and `opal_phases()`, used in the
  advice and the tests, are on `main` (exported). No `opal_setup`,
  `opal_config`, `parameter_values`, `opal_catchability`, `by_*`,
  `.opal_abort` or `OPAL_SOURCE_ROOT` in the diff.
* **Files versus `dev`.** Every R, test and Rd file the release touches is
  identical to `dev` except the stage 1a hunks that stay there
  (`opal_obj(opal_setup())` and its `@param data`, the `parameter_values()`
  advice, NAMESPACE and `_pkgdown.yml` 1a entries, Rd "Other" links).
* **CI and docs.** `.github` gains only #274's Check BLAS step and
  `check-blas.R` (#284's version); `R-CMD-check.yaml` and `test-coverage.yaml`
  (#243's env), `CONTRIBUTING.md`, the PR template and `CONFIG-SPEC.md` are
  unchanged from `main`. No Rd, NEWS or README text names a stage 1a
  function.

## 4. NEWS and versions, claim by claim

| Claim | Against | Verdict |
| --- | --- | --- |
| Contract stays v6; fits saved with 0.2.0/0.2.1 read unchanged | `opal_model_contract_v6` untouched; 0.2.1 files read (section 2) | true; add S2's sentence |
| No fitted values change | five RE fits and the FE fit bit-identical (section 5); worker's three FE fits | true |
| #274: BLAS checked when the start check fails in the inner optimisation, also when retried; names the remedy | `R/opal-object.R:542-551` | true |
| #284: probe after a failed Hessian test, a Hessian that cannot be inverted (`get_cor_pairs()`, MVN projection), a non-finite RE attach objective; under a second; metric `blas` | `R/opal-lifecycle.R:819-822`, `R/utils.R:339`, `R/projections.R:124`, `R/opal-fit.R:674`; 0.3 s per probe (284 review) | true; also the estimability error and the verbose polish (N3) |
| #279: start check once; counts | measured 3 -> 1 and 6 -> 2 | true; wording (N2) |
| #279: `opal_jitter()` on a fitted object no longer evaluates the start | `R/opal-multistart.R:143`, measured 1 -> 0 | true (for fixed- and random-effect fits, as worded) |
| #279: `opal_read()` names how to recover a file | `R/opal-io.R:137-167` | true |
| #270: at most `getOption("opal.runtime_cache_size", 4)` runtimes, least recently used first; rebuilt when needed; `opal_clear_cache()` | `R/opal-cache.R`; measured 4 cached throughout | true |
| #288: tolerance `1e-6` of the range or `1e-8` of the magnitude | `.opal_bound_tolerance()` | true |
| #288: gradient and Hessian criteria use the other parameters | weakly active stay in the Hessian test | overstated (N1) |
| #288: warns (class), `print()` shows them, `opal_mcmc()` warns | tests and section 1 | true |
| #288: new metrics `status`, `at_bounds`, `positive_hessian_full`; `opal_profile()` column | roxygen | true; `positive_hessian`'s change missing (S1) |
| CI sets `OPENBLAS_CORETYPE=Haswell` where OpenBLAS is wrong | `action.yml` | true |

Versions: `DESCRIPTION` 0.2.2; README.Rmd and README.md name 0.2.2 and
`v0.2.2` in all five places; no other 0.2.1 string remains outside NEWS.
README.md matches README.Rmd. The release PR draft's NEWS block equals
`NEWS.md`.

## 5. Behaviour against 0.2.1, random effects

The phased-estimation article's model: Opakapaka quickstart inputs, fixed
effects started from the quickstart fit (`newton_steps = 5`), `rdev_y`
random from zero, `log_sigma_r` estimated; `check = TRUE` throughout.
`review-1-fit-re.R`, run on each version alone, one after the other
(`OPENBLAS_NUM_THREADS=1`).

| Step | Objective (both) | Max gradient (both) | Check | `status` 0.2.2 | Start checks 0.2.1 -> 0.2.2 | Runtimes built (both) | Cached 0.2.1 / 0.2.2 | Seconds 0.2.1 / 0.2.2 | RSS MB 0.2.1 / 0.2.2 |
|---|---|---|---|---|---|---|---|---|---|
| FE fit (quickstart) | 1832.4121283811 | 9.03e-12 | passes | converged | 3 -> 3 | 4 | 3 / 2 | 2.9 / 3.0 | 426 / 424 |
| RE fit, unbuilt object | 1863.9097882695 | 3.54e-3 | fails (gradient) | not converged | 3 -> 1 | 4 | 6 / 4 | 100.2 / 96.2 | 1593 / 1522 |
| RE fit again, same unbuilt object | 1863.9097882695 | 3.54e-3 | fails | not converged | 3 -> 1 | 4 | 7 / 4 | 97.5 / 97.2 | 2183 / 1559 |
| `opal_build()` | | | | | 1 -> 1 | 1 | 7 / 4 | 11.4 / 11.4 | 2199 / 1577 |
| RE fit, built object | 1863.9097882695 | 3.54e-3 | fails | not converged | 2 -> 0 | 3 | 8 / 4 | 87.6 / 86.9 | 2742 / 1553 |
| RE phased fit | 1863.9097882957 | 6.52e-3 | fails | not converged | 2 -> 0 | 3 | 10 / 4 | 88.8 / 86.6 | 3313 / 2036 |
| `opal_check()` of the RE fit | 1863.9097882695 | 3.54e-3 | fails | not converged | 0 -> 0 | 1 | 10 / 4 | 36.7 / 39.3 | 3337 / 2052 |
| `opal_jitter(fit, 2)` | | | | | 1 -> 0 | 1 | 10 / 4 | 11.2 / 11.4 | 3337 / 2052 |
| `opal_profile()`, 2 values of `log_sigma_r` | | | | | 6 -> 2 | 10 | 16 / 4 | 162.1 / 167.3 | 5594 / 2808 |
| Refit from the fit | 1863.9097882644 | 5.85e-4 | passes | converged | 0 -> 0 | 3 | 18 / 4 | 65.3 / 68.8 | 6065 / 2720 |

* Objectives and gradients are identical to all printed digits; the
  parameter vectors (fixed effects, `rdev_y`, phased fit) are `identical()`
  between versions.
* Check results are identical (the RE fit fails its gradient, 3.5e-3 against
  1e-3, on both; the article fits with `check = FALSE`).
* Run times are within noise: #279 removes start evaluations (one Laplace
  evaluation each), not runtime constructions, so the saving per fit is a few
  seconds at most here.
* Memory: the bounded cache keeps RSS at 2.0-2.8 GB where 0.2.1 grows to
  6.1 GB. An earlier run of both versions at once alongside `R CMD check`
  was killed by the container's memory limit (the 0.2.1 process, at 6.9 GB).
* Warnings: identical (`NA/NaN function evaluation` from `nlminb()` in the
  FE fit and the profile; the failed-check warning).

## 6. Suite, check, pkgdown

* `R CMD check --no-manual --ignore-vignettes` on the built 0.2.2 tarball,
  `NOT_CRAN=true`: **Status: 2 NOTEs** (hidden `.renvignore`; `head`/`tail`
  without a visible definition), both already on `main`. Tests inside it:
  **FAIL 0, WARN 32, SKIP 7, PASS 5315**, the worker's numbers.
* `test-blas-check.R` from the source tree: 54 expectations, 0 failures.
* `pkgdown::check_pkgdown()` did not run: pkgdown needs the R `quarto`
  package for the `.qmd` articles, which is not installed here. Instead, a
  script checked that every non-internal Rd topic is in `_pkgdown.yml`'s
  reference and that every listed name exists (both versions: complete).
  `quarto render` of `assessment-tools.qmd` and `phased-estimation.qmd` with
  0.2.2: no errors.

## Design questions (non-blocking)

* **D1. (DESIGN §8, diagnostics; §6) A validation-version policy.** #288
  changed what `passes` and `positive_hessian` mean without a validation
  version bump (S2). For later releases, decide when a change to a check's
  rule bumps `.opal_validation_version` (stored checks read "stale") and
  when NEWS asks for a re-check instead.

## What was not done

* No MCMC run (`opal_mcmc()`'s at-bounds warning was checked by reading and
  by its tests).
* The dry-run merge of the release into `dev` was not repeated.

## Round 1 check (2026-12-16)

Targets: (A) fork `fix-check-status-label` at b520698 (one commit on
`upstream/dev` 249d89c); (B) fork `tmp-release-0.2.2-fixes` at 966edd0 =
b5898ce + dd3016b (cherry-pick of A) + 966edd0 (NEWS). Worker notes and
drafts at 454a0de on `claude/opal-0.2.2-maintenance`.

**Verdict: (B) is ready to become `release-0.2.2`; (A) is ready to open.**
No new findings.

1. **S1, S2, S3 resolved; NEWS accurate (checked claim by claim).**
   * S1: the #288 entry now says that `positive_hessian` is the deciding
     test without the held parameters whose gradient exceeds
     `gradient_tolerance`, that the full result is `positive_hessian_full`,
     and that `opal_compare()`/`opal_multistart()` show the raw
     `max_gradient` next to `check_passed`. This matches
     `R/opal-lifecycle.R` (`active`, `positive`, `positive_full`) and
     `R/opal-compare.R:20-31`.
   * S2: "Fit checks stored by an earlier version keep their result; run
     `opal_check()` again to apply this rule." This matches
     `.opal_validation_version` v3 and the read test in section 2.
   * S3: `status` is `"check failed"` for every failed check
     (`R/opal-lifecycle.R:836`), and NEWS lists the three values.
   * N1: "the gradient criterion uses the other parameters
     (`max_gradient_kkt`), and the positive-definite Hessian test leaves
     out the held parameters whose gradient exceeds `gradient_tolerance`".
     This is exact.
   * N2: "a first fit: 3 before, now 1; `opal_profile()` with two values,
     e.g. 6 before, now 2". This matches section 5's measurements.
   * The rest of the section is unchanged from round 0, and the release PR
     draft's NEWS block is identical to `NEWS.md` at 966edd0.
2. **(A) and dd3016b are the same change.** The added and removed lines of
   `249d89c..b520698` and `b5898ce..dd3016b` are identical, in the same
   three files. `status` has no other reader: `opal-fit.R`'s `x$status` is
   the estimability result's own field, `print()`/`summary()` show
   "passed"/"failed", and `opal_compare()` does not read it. `git grep "not
   converged"` over R, man, tests, vignettes, NEWS and README finds nothing
   on either branch, and the release PR draft no longer uses it.
3. **Skipped nits: agreed.** N3 is optional (the roxygen documents
   `hessian_error`). N4 is message wording that would need a code change in
   a release-only commit; it fits `dev` better. N5 and N6 needed no action.
   P1 and D1 are follow-ups for `dev`.
4. **Touched tests on (B), `NOT_CRAN=true`, installed 966edd0.**
   `test-converged-at-bounds.R`: 72 expectations, 0 failures, 0 skips.
   `test-gradient-kkt.R`: 32 expectations, 0 failures. The worker's full
   suite and R CMD check at 966edd0 (FAIL 0, PASS 5315, 2 NOTEs) are
   consistent with this: only the label and NEWS changed.

Minor, for the user's attention, not blocking: (A)'s PR draft gives its NEWS
line with a `*` bullet, while `NEWS.md` uses `-`. That matters only if the
line is copied as it is.
