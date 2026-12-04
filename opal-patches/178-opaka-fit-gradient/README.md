# opal #178: stored Opakapaka fit misses the gradient check (plan)

Status: **plan only, no patches yet.**
Issue: https://github.com/N-DucharmeBarth-NOAA/opal/issues/178
Base: opal `dev` at `c01a578` (merge of #179). Local branch in the opal
clone: `claude/178-opaka-fit-gradient`.

## Problem in one paragraph

`inst/extdata/opaka_quickstart_fit.rds` stores whatever two default `nlminb`
passes return (max |gradient| 0.00229 > 0.001). `vignettes/projections.qmd`
then refits up to three times and `stopifnot()`s the check; the refits land
just under 0.001 (0.00059, 0.00033 locally), and on some hosted CPU models not
at all, so pkgdown fails at random. `vignettes/quickstart.qmd` fits from
scratch with the same loop and has the same exposure.

## Design

The fix goes in the fit, not in the vignettes' assertions (issue point 3).
The tool is a bounded, objective-monotone Newton polish that runs after the
`nlminb` passes. One internal function serves both the generator script and
`opal_fit()`, so both vignettes use the same code.

### 1. Internal helper `.opal_newton_polish()` (new, `R/opal-lifecycle.R` or `R/opal-fit.R`)

```r
.opal_newton_polish(obj, par, lower, upper,
                    max_steps = 5L, target = 1e-8, max_halvings = 30L)
```

* Fixed-effect objectives only. It uses `obj$he()`, which is exact for RTMB
  fixed-effect fits. If `obj$env$random` is non-empty it returns `par`
  unchanged with a reason. A numerical Hessian is not worth it here.
* Each step: `g <- obj$gr(par)`, `H <- obj$he(par)`. Parameters within
  1e-8 of an active bound (gradient pushing outward) are held fixed. On the
  free set, `chol(H)` must succeed: if `H` is not positive definite, stop and
  keep the current point. The step is `d = -solve(H, g)`, scaled back to stay
  inside the bounds, with step halving until `fn` does not rise (accept only
  `fn(new) <= fn(old) + 1e-12`, never worse).
* Stop when max |g| < `target`, after `max_steps` steps, or when no halving
  reduces the objective.
* Return a list shaped like `nlminb` output (`par`, `objective`,
  `convergence` carried from the last `nlminb` pass, `iterations`,
  `evaluations`, `message` with " + Newton polish (k steps)"), plus a record
  `list(steps, max_gradient_before, max_gradient_after, objective_change,
  stopped = "target"|"max_steps"|"no_decrease"|"not_pd"|"random_effects")`.

### 2. `opal_fit()` option (`R/opal-fit.R`, `.opal_optimise()` in `R/opal-lifecycle.R`)

* New argument `newton_steps = 0L` (validated like `n_passes`). The default 0
  keeps current behaviour exactly, so the benchmark harness (`opaka_fit`
  counts, fit-count gate from #174) and all existing fits are unchanged.
* When `> 0`, `.opal_optimise()` calls the helper after the last pass and
  passes its `opt` to `opal_attach_fit()`. The polish record goes into
  `x$fit$diagnostics$optimisation$newton`.
* Also accept it on the legacy `opal_fit(data =, obj =, opt =)` path? No:
  keep the change to the `opal_obj` workflow. The generator calls the
  internal helper directly.
* roxygen: document it, note that it needs a fixed-effect model and that it
  never increases the objective. Regenerate `man/` (document.yaml checks it).

### 3. Generator `data-raw/generate-opaka-quickstart-fit.R`

* After the two passes: one further `nlminb` pass with `rel.tol = 1e-10`,
  then `.opal_newton_polish()` (target 1e-8). Then assert:
  `max(abs(obj$gr(opt$par))) < 1e-5`, the objective not above the
  two-pass objective, and, after `save_opal_fit()`, that
  `opal_check(opal_read(output), scope = "fit")$validation$fit$passes` is
  `TRUE` with the metric below 1e-5.
* The `OPAL_REBUILD_FROM` branch is unchanged (it reattaches an old optimum).
  Add the same post-hoc gradient assertion there so a rebuild cannot
  reintroduce a failing fit.

### 4. Vignettes

* `quickstart.qmd` `fit` chunk: `fit <- opal_fit(fit, newton_steps = 5L)`.
  Keep the `refine-fit` loop and its `stopifnot()` (it stays a safety net and
  shows the pattern). Rewrite the paragraph above it: the Newton polish takes
  the fit from the optimiser's stopping point to a gradient far below the
  tolerance, and the loop is a fallback that should not run. Print
  `fit$validation$fit$metrics$max_gradient` so a reader sees the margin.
* `projections.qmd`: code unchanged. Text: "The saved fit is stored at a
  polished optimum; the loop below continues optimisation only if the check
  fails (for example after a model change)".
* `opakapaka-fit-review.qmd` (lines ~76-81) and `assessment-tools.qmd`
  (line ~28) say the bundled fit's gradient can exceed 0.001 / "explains its
  remaining gradient". Rewrite both to describe a passing fit.

### 5. Knock-on checks (no regeneration expected)

* `tests/testthat/_reference/opaka-quickstart.rds`: its `mle` comes from
  `make-test-references.R`'s own two passes, independent of the stored fit,
  and this is not a numerical change (no `.opal_model_scientific_version`
  bump). Leave it as is. `test-lambdas.R` and `test-golden-opaka.R` read the
  reference, not the bundled fit.
* `test-golden-opaka.R` (bundled fit compatible, names match) and
  `test-atomic-matmul.R` (scalar vs atomic Hessian at the bundled `par`,
  tolerance 1e-8) must still pass at the new point. Run them.
* `assessment_example.rds` is a separate simulated model: unaffected.
* Run `Rscript dev/compare-stored-fits.R <old> <new>`: the opaka row should
  read `better` (or `same`) with max gradient < 1e-5; every other row `same`.
* `.github/CONTRIBUTING.md` step 5 and `.github/copilot-instructions.md`:
  add a sentence that the generator polishes and asserts the gradient check.
* NEWS.md: entry under the dev heading (new `newton_steps` argument; bundled
  Opakapaka fit regenerated at a polished optimum, same model contract;
  fixes #178).

### 6. New tests (`tests/testthat/test-newton-polish.R`)

* Bundled fit: `opal_check(scope = "fit")` passes and max gradient < 1e-5.
  This guards the acceptance criterion against a future regeneration.
* Helper from the two-pass quickstart optimum: objective does not rise,
  max gradient falls below 1e-6, all parameters stay within bounds.
* A parameter pinned at a bound stays there, and the free parameters still
  converge (synthetic fit with a tight bound).
* Non-positive-definite Hessian → returns the input point with
  `stopped = "not_pd"` (a simple quadratic `obj`-like list with an
  indefinite `he`).
* Random-effects objective → unchanged, `stopped = "random_effects"`.
* `opal_fit(newton_steps = 0L)` gives the same `opt` as before (default path
  unchanged); argument validation errors.

## Patch series (planned)

1. `opal_fit()`: optional bounded Newton polish after nlminb (#178): helper,
   argument, docs, tests 2-6 above.
2. Regenerate the bundled Opakapaka fit at a polished optimum (#178):
   generator, `inst/extdata/opaka_quickstart_fit.rds` (`--binary`), test 1,
   CONTRIBUTING/copilot notes, NEWS.
3. Vignettes: polish the quickstart fit; describe the passing stored fit
   (#178).

## Verification

Local (R 4.6.2 from `shared/setup/install-r-opal.sh`, locked packages):

* Max gradient of the regenerated fit and of the quickstart fit after
  `newton_steps = 5L`. Record both, and confirm `projections.qmd`'s loop does
  not run (count `opal_fit` calls).
* `devtools::test()` (full), `R CMD check` without vignettes, then render
  `quickstart.qmd`, `projections.qmd`, `opakapaka-fit-review.qmd`,
  `assessment-tools.qmd`.
* Robustness: re-run the quickstart fit from the starting values perturbed at
  rounding level (e.g. `par * (1 + 1e-12 * rnorm)`, 20 seeds) to emulate
  runner differences. The polished max gradient should be < 1e-6 every time,
  while the two-pass gradient varies.
* `git worktree add --detach <tmp> c01a578 && git am` the series, then
  `git diff --quiet` against the local branch.

Hosted (user, in an opal Codespace): push the branch, open a PR to `dev`
(pkgdown and R-CMD-check run on it), and dispatch pkgdown twice more on the
branch (`gh workflow run pkgdown.yaml --ref <branch>`) so there are at least
three runs. Record the CPU model of each (`lscpu` is not in the log; the
rendered quickstart prints the max gradient, which is enough). A benchmark
smoke dispatch should show `opaka_fit` counts unchanged, since the default is
`newton_steps = 0`.

## Open questions for the user

* An API argument (`newton_steps`) versus generator-only plus an inline
  Newton step in `quickstart.qmd`. The plan proposes the argument: the issue
  allows both, and an argument keeps the quickstart short.
* Default `0L` (no behaviour change, no benchmark baseline refresh) versus
  turning the polish on by default (better fits everywhere, but it changes
  `opaka_fit` counts and needs a baseline refresh). The plan proposes `0L`
  now and a possible follow-up issue.
