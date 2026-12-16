# opal 0.2.2 release prep: notes

Fork branch `release-0.2.2` (N-DucharmeBarth/opal), head `b5898ce`, base
`upstream/main` e02006d (v0.2.1, merge of #278). Not pushed to the fork's
`main` or `dev`; no PR opened, nothing tagged.

## Commits

| Commit | What |
|---|---|
| d371896 | cherry-pick `-m 1 -x` of 6e7878b (PR 283, #274) |
| ff21b4a | cherry-pick of 11d5520 (PR 286, #279) |
| 424ff86 | cherry-pick of 5a24c5c (PR 290, #270) |
| 269fde4 | cherry-pick of 7b0d350 (PR 292, #288) |
| 6e97738 | cherry-pick of 249d89c (PR 315, #284) |
| e0cba6f | release: `DESCRIPTION` 0.2.2, `NEWS.md` 0.2.2 section, `README.Rmd`/`README.md` name 0.2.2 |
| b5898ce | release-only adaptation: drop `parameter_values()` (stage 1a) from the #288 at-bounds advice |

## Conflicts and resolutions

**Cherry-picks: no textual conflicts.** All five applied cleanly. Git
auto-merged (no conflict markers) `_pkgdown.yml`, `NAMESPACE` (PR 290),
`man/opal_check.Rd` (PR 292, PR 315) and `R/opal-object.R` (PR 315): the
stage 1a hunks in those files on `dev` are in other places, and `-m 1`
applies only each PR's own diff.

Checks that no stage 1a code came along:

- Every file the release touches was compared with `upstream/dev` (249d89c).
  Identical: the two `.github` files, `R/opal-cache.R`, `R/opal-fit.R`,
  `R/opal-io.R`, `R/opal-lifecycle.R` (before b5898ce), `R/opal-mcmc.R`,
  `R/opal-multistart.R`, `R/opal-sensitivity.R`, `R/projections.R`,
  `R/utils.R`, `man/opal_clear_cache.Rd`, `man/opal_profile.Rd` and all
  seven test files. Different, by stage 1a only: `NAMESPACE` (dev's 1a
  exports and S3 methods), `_pkgdown.yml` (dev's 1a reference entries),
  `R/opal-object.R` (dev's `opal_obj(opal_setup(...))` branch and its
  `@param data` text), `man/opal_obj.Rd` (same) and the "Other assessment
  workflow" links to `opal_catchability()` in `man/opal_build.Rd`,
  `opal_check.Rd`, `opal_io.Rd`, `opal_obj.Rd`.
- The #243 workflow env changes (`R-CMD-check.yaml`, `test-coverage.yaml`),
  `CONTRIBUTING.md`, the PR template and `CONFIG-SPEC` are not on the branch.
  `.github/actions/setup-opal-env/action.yml` gets only #274's "Check BLAS"
  step; `.github/scripts/check-blas.R` is #274's file as extended by #284.
- Every `.opal_*` helper the picked R code calls is defined on the branch.
- Word scan of the release diff for every export `dev` adds over `main`
  (`opal_setup`, `opal_config`, `parameter_values`, `by_*`, ...): one hit,
  below.

**Semantic leak, resolved in b5898ce (release only).** PR 292 (#288) advises,
in the `opal_converged_at_bounds` / `opal_posterior_at_bounds` warning and in
`opal_check()`'s roxygen, to widen bounds with "lower/upper in
`parameter_values()`" or fix a parameter with
"`parameter_values(..., estimate = FALSE)`". `parameter_values()` is stage 1a
and is not in 0.2.2: R CMD check gave a WARNING (missing Rd link in
`opal_check.Rd`), and a 0.2.2 user would be sent to a function that does not
exist. Resolution: those two alternatives are removed; the advice keeps
`opal_update(x, bounds = ...)` and map-to-`NA`. `man/opal_check.Rd`
regenerated with roxygen2 (only that file changed). No test checks this text.
No fix depends on stage 1a code otherwise.

**main back into dev (after release).** Dry-run merge of `release-0.2.2`
into `upstream/dev`: two conflicts, `R/opal-lifecycle.R` and
`man/opal_check.Rd`, both the b5898ce hunk; resolve with dev's side
(`git checkout --ours` on a branch from `dev`). `DESCRIPTION`, `NEWS.md`,
`README.Rmd`, `README.md`, `NAMESPACE`, `_pkgdown.yml`, `R/opal-object.R`
and the other Rd files merge cleanly.

## NEWS

Built from the five PR drafts' NEWS entries, grouped as in 0.2.1 (Bug fixes,
Behaviour changes, Documentation and CI). Checked against the roxygen and
code on the branch; changes to the draft wording:

- #288: "within 1e-6 of its bound range" made exact as in the roxygen and
  `.opal_bound_tolerance()`: `1e-6` of the bound range, or `1e-8` of the
  bound's magnitude when the other bound is infinite.
- #274: "when the start check fails in the inner optimisation" gets "(also
  when retried)": the BLAS check runs only after the retry also failed in
  the inner optimisation (`R/opal-object.R`). The CI sentence moved to
  Documentation and CI.
- #270: "A dropped runtime is rebuilt from the same object when needed" added
  from the draft's numerical-impact note and the `opal_clear_cache()` roxygen.
- #284: "another BLAS" -> "another BLAS library" (the message's wording).
- #279: as drafted (counts match the tests in
  `test-random-effect-validation.R`).

The model contract stays `opal_model_contract_v6`: no change touches the
model, the stored-fit schema or the contract constant.

## Verification

R 4.6.2, opal built from the branch (`R CMD build --no-build-vignettes`).

- Full test suite with `NOT_CRAN=true` (inside `R CMD check`): FAIL 0, WARN 32, SKIP 7, PASS 5315 (skips: development setup not in package builds 3, simulation self-tests 2, benchmarks 1, `check-blas.R` not in the tarball 1; `test-blas-check.R` run from the source tree with `testthat::test_local()`: passes)
- `R CMD check --no-manual --ignore-vignettes`: 0 errors, 0 warnings, 2 NOTEs (hidden file `.renvignore`; `head`/`tail` without a visible global function definition), both already on `main` in 0.2.1.
- The first check (at e0cba6f) gave the WARNING above (missing link
  `parameter_values`), fixed by b5898ce; its suite: FAIL 0, WARN 32, SKIP 7,
  PASS 5315.

### Bundled models, quickstart settings

`opal_obj(data, parameters, map)` then `opal_fit(x, newton_steps = 5L)`
(`opaka_quickstart_inputs()` for opakapaka; `*_data`, `*_parameters`,
`*_map` for opal_baseline and io_yft); both versions installed side by side,
same machine. Script: `fit-bundled.R` in this folder.

| Model | Version | Objective | Max gradient | Max gradient KKT | Check | `status` |
|---|---|---|---|---|---|---|
| opal_baseline | 0.2.1 | 1622411.9663983835 | 1.427 | 4.770e-11 | fails | (no metric) |
| opal_baseline | 0.2.2 | 1622411.9663983835 | 1.427 | 4.770e-11 | fails | "not converged" |
| opakapaka | 0.2.1 | 1832.4121283811 | 9.028e-12 | 9.028e-12 | passes | (no metric) |
| opakapaka | 0.2.2 | 1832.4121283811 | 9.028e-12 | 9.028e-12 | passes | "converged" |
| io_yft | 0.2.1 | 14406.5847982760 | 1.355e-11 | 1.355e-11 | passes | (no metric) |
| io_yft | 0.2.2 | 14406.5847982760 | 1.355e-11 | 1.355e-11 | passes | "converged" |

Objectives, gradients and the check's pass/fail are identical. Differences
are only #288's: the new `status`, `at_bounds` and `positive_hessian_full`
metrics; for opal_baseline, `log_B0` at its upper bound (22, gradient
-1.43) is listed in `at_bounds`, `print()` shows "Fit check: failed (at
bounds: log_B0)", and opal_fit() warns "The fit has parameters at bounds:
log_B0 ...". All three are fixed-effect models, so #279 (start check) and
#270 (cache) do not change these numbers; their tests cover them.

opal_baseline fails on both versions for a reason outside 0.2.2: the
biology check, `max_relative_catch_error = Inf` (gradient and Hessian
criteria pass, `log_B0` is already masked in 0.2.1's `max_gradient_kkt`).
Observation for the review (#288 design): `status` is "not converged" for
it, although the optimiser converged and the failure is the biology
(catch) check; the roxygen defines `status` "from the check's result", so
this is as documented, but the label may mislead.

The `NA/NaN function evaluation` warning from `nlminb()` in opakapaka is on
both versions.

## Environment

R 4.6.2 from `shared/setup/install-r-opal.sh` (installs opal 0.2.0 dev into
the default library; main and release were installed into separate
libraries for the comparison).

## Review round 1 (review-1.md, 886df5b on claude/opal-0.2.2-release-review)

Fork branch `tmp-release-0.2.2-fixes` = `release-0.2.2` (b5898ce) + two
commits; `release-0.2.2` itself is unchanged.

| Commit | What |
|---|---|
| dd3016b | cherry-pick `-x` of b520698 (`fix-check-status-label`, from `upstream/dev` 249d89c): `status` `"not converged"` -> `"check failed"` (S3, the lead's decision) in `R/opal-lifecycle.R`, its roxygen, `man/opal_check.Rd`, the three expectations in `test-converged-at-bounds.R`. Applied cleanly. No print or summary text uses the value. |
| 966edd0 | NEWS 0.2.2: S1 (`positive_hessian` is the deciding test, `positive_hessian_full` the full one; `opal_compare()`/`opal_multistart()` show the raw `max_gradient` next to `check_passed`), S2 (checks stored by an earlier version keep their result until `opal_check()` is re-run), N1 (the Hessian test leaves out only held parameters whose gradient exceeds `gradient_tolerance`), N2 (counts: a first fit 3 -> 1; `opal_profile()` with two values, e.g. 6 -> 2), and the `status` values. |

Not done (my call): N3 (`hessian_error` in NEWS; documented in the roxygen,
optional), N4 (BLAS advice wording; a code change), N5 and N6 (no action
recommended). P1 (opal_baseline's `-1` catch) and D1 (validation-version
policy) are follow-ups for `dev`.

The dev fix has no NEWS line in `NEWS.md`: `dev`'s NEWS has no development
heading (entries go in at release, from the PR drafts), and adding one would
conflict with the 0.2.2 section when `main` is merged back. Its NEWS entry is
in `prs/fix-check-status-label/pr-draft.md`; the 0.2.2 section carries it.

Once the dev PR merges, the release branch has the change from b520698, not
from the merge commit; dry-run merge of `tmp-release-0.2.2-fixes` into
`dev` + `fix-check-status-label`: the same two conflicts as before
(`R/opal-lifecycle.R`, `man/opal_check.Rd`, b5898ce's hunk; keep `dev`'s
side); the status change merges cleanly.

Verification at 966edd0 (R 4.6.2, `NOT_CRAN=true`): full suite inside
`R CMD check`: FAIL 0, WARN 32, SKIP 7, PASS 5315; `R CMD check --no-manual
--ignore-vignettes`: 0 errors, 0 warnings, 2 NOTEs (both on `main`). On
`fix-check-status-label`: touched tests pass; R CMD check: FAIL 0, WARN 32,
SKIP 10, PASS 11693, 2 NOTEs (both on `dev`).

The fit table above was made at b5898ce: opal_baseline's `status` now reads
`"check failed"`; nothing else in it changes (label only).
