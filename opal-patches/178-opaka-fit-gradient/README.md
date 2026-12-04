# opal #178: the stored Opakapaka fit misses the gradient check

Issue: https://github.com/N-DucharmeBarth-NOAA/opal/issues/178
Base: opal `dev` at `c01a578` (merge of #179).
Apply with `git am --keep-cr`: `data-raw/generate-opaka-quickstart-fit.R` has
CRLF line endings, and plain `git am` strips them and rejects patch 2.

## The problem

`inst/extdata/opaka_quickstart_fit.rds` stored whatever two default `nlminb`
passes returned, with a maximum gradient of 0.00229 against `opal_check()`'s
0.001. `projections.qmd` refits it up to three times and `stopifnot()`s the
check. The refits end just under 0.001 on some CPUs and above it on others,
so pkgdown failed at random. `quickstart.qmd` fits from scratch with the same
loop.

How large the spread is: fitting the quickstart from its starting values
nudged at rounding level (`par * (1 + 1e-12 * rnorm)`, 20 seeds plus the
unperturbed start), the two-pass maximum gradient ranges from 0.00064 to
0.0069, and is above 0.001 in 14 of 21 fits. An extra pass with
`rel.tol = 1e-10` does not fix this: on the stored fit it left 0.00524.

## The fix

`nlminb()` stops on a small relative change in the objective. Newton steps
with RTMB's exact Hessian take its stopping point to a gradient near machine
precision, here in two steps from all 21 starts.

| patch | what it does |
|---|---|
| `0001` | `opal_fit(x, newton_steps = 0L)`: after the `nlminb` passes, at most `newton_steps` Newton steps (internal `.opal_newton_polish()`). Parameters at a bound with the gradient pointing outward are held. Steps are cut to stay inside the bounds and halved until the objective does not rise beyond rounding (64 eps relative). They stop at a maximum gradient of 1e-8, on a Hessian that is not positive definite, or when no halving helps, keeping the last accepted point. Random-effect models are left unchanged (RTMB's `he()` is unsupported for Laplace models). The record goes in `fit$diagnostics$optimisation$newton`, and `opt$message` gets " + Newton polish (k steps)". The default 0 takes no steps, so existing results are unchanged. Docs (`man/opal_fit.Rd`) and `tests/testthat/test-newton-polish.R`: quadratic cases (one step, active and reached bounds, indefinite Hessian, random effects, no descent), the quickstart fit, `opal_fit()` with and without steps, argument errors. |
| `0002` | `data-raw/generate-opaka-quickstart-fit.R`: after the two passes, one pass with `rel.tol = 1e-10`, then up to 10 Newton steps, recorded in the fit. The script stops unless the steps reach their target, the objective is not above the two-pass objective, the maximum gradient is below 1e-5 (also on the `OPAL_REBUILD_FROM` path), and `opal_check()` passes on the saved file. Regenerated `opaka_quickstart_fit.rds` (binary). A test that the bundled fit passes `opal_check()` with a maximum gradient below 1e-5. The stored-fit step in `CONTRIBUTING.md` and `copilot-instructions.md`. |
| `0003` | `quickstart.qmd` fits with `opal_fit(fit, newton_steps = 5L)` and prints the Newton record. `projections.qmd`, `opakapaka-fit-review.qmd` and `assessment-tools.qmd` describe a stored fit that passes. Both refine loops and their `stopifnot()` stay as a fallback (issue point 3). NEWS entry. |
| `0004` | Added after review on PR #189: a test that `opal_fit(newton_steps = 3L)` on a random-effect model (`small_opal_object(random = TRUE)`) records `stopped = "random_effects"` with no steps and returns the same optimum, objective and message as without it. Apply on top of the PR branch. |
| `0005` | Added after review on PR #189: `opal_fit()` warns before fitting when `newton_steps > 0` and the model has random effects (the steps are skipped and the last `nlminb()` pass is kept); docs, NEWS and the 0004 test updated to expect the warning. Apply on top of 0004. |

Not changed: the golden reference `tests/testthat/_reference/opaka-quickstart.rds`.
Its MLE comes from `make-test-references.R`'s own two passes, and the model is
unchanged, so `.opal_model_scientific_version` stays as is. Nothing else
changes either: the benchmark harness calls `nlminb()` directly, so the fit
counts are unaffected, and `assessment_example.rds` is a separate model.

## Verified locally

R 4.6.2 with opal's locked packages (`shared/setup/install-r-opal.sh`).

* Regenerated fit: two Newton steps, maximum gradient 0.00524 -> 1.2e-11,
  objective 5.8e-9 lower (1832.41212838). `dev/compare-stored-fits.R`
  (base `c01a578` vs branch): every stored file `same`, the opaka fit with
  difference -5.8e-9 and maximum gradient 1.2e-11.
* `opal_check(scope = "fit")` on the installed stored fit passes with a
  maximum gradient of 1.2e-11, so the `projections.qmd` loop breaks before
  refitting.
* Robustness (the 21 perturbed starts above): every fit stops at its target
  after two steps, with a maximum gradient of at most 1.3e-11 and an
  identical objective to 15 significant digits.
* `devtools::test()`: 4009 passed, 0 failed, 4 skipped (benchmark,
  self-tests, fresh-process loading, all opt-in).
* `quarto render` of `quickstart.qmd` (Newton steps: 2, maximum gradient
  0.0058 -> 9.0e-12), `projections.qmd`, `opakapaka-fit-review.qmd` and
  `assessment-tools.qmd`: all render. The OSA SDNRs in assessment-tools are
  identical to four digits for the old and new fits, so its text holds.
* `R CMD check --no-manual --ignore-vignettes`: 0 errors, 0 warnings, 2
  NOTEs, both already on `dev` (`.renvignore` in the build; `tail()` without
  an import in the `.opal_composition_*` functions).
* `git worktree add --detach <tmp> c01a578 && git am --keep-cr *.patch`
  gives a tree identical to the local branch.

## Apply in an opal Codespace

Clone this branch of the sandbox (once):

```bash
[ -d /tmp/opal-sandbox ] || git clone --branch claude/laughing-pascal-b22iby https://github.com/N-DucharmeBarth/opal-sandbox /tmp/opal-sandbox
```

```bash
git -C /tmp/opal-sandbox pull --ff-only
```

Apply the series on a new branch from the base and push it:

```bash
git fetch origin && git switch -c 178-opaka-fit-gradient c01a578 && git am --keep-cr /tmp/opal-sandbox/opal-patches/178-opaka-fit-gradient/*.patch && git push -u origin 178-opaka-fit-gradient
```

Open a PR to `dev` (R-CMD-check and pkgdown run on it), then dispatch pkgdown
twice more on the branch, so there are at least three hosted runs:

```bash
gh workflow run pkgdown.yaml --repo N-DucharmeBarth-NOAA/opal --ref 178-opaka-fit-gradient
```

If a push or `gh workflow run` is refused, `unset GITHUB_TOKEN` and
`gh auth login` in that terminal first.

## Hosted results

Applied as opal PR #189 (https://github.com/N-DucharmeBarth-NOAA/opal/pull/189),
head `babf3a6`, whose tree is identical to the local branch
(`9a2d2b7`). All on 2026-12-04:

| workflow | run | result |
|---|---|---|
| pkgdown (pull_request) | 47316638979 | success |
| pkgdown (dispatch) | 47316901323 | success |
| pkgdown (dispatch) | 47316919267 | success |
| R-CMD-check | 47316639007 | success |
| test-coverage | 47316638957 | success |
| selftest | 47316638967 | success |
| document | 47316393653 | success |
| render-documents | 47316393689 | success |
| benchmarks | 47316638933 | success (memory, timing-ab; instructions skipped on PRs) |

The pkgdown logs do not name the runner's CPU model.
