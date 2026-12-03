<!-- Draft opal issue (to be posted by hand). Title: -->
# Vignettes: the Opakapaka refine loop fails pkgdown at random (stored fit misses the gradient check)

## Problem

pkgdown failed on the push of #176 to `dev` (run 47085946561, workflow run
319) in `vignettes/projections.qmd`, chunk `refine-assessment`:

```
Error:
! isTRUE(assessment$validation$fit$passes) is not TRUE
Quitting from projections.qmd:39-50 [refine-assessment]
```

#176 changed only the benchmark harness and documentation, and the merge
commit `69c7a09` has exactly the tree of `410dc75`, on which pkgdown passed
(run 47083185187). pkgdown also passed on the earlier `dev` pushes
(`f9a7edd`, `b89f1ea`, `0f66098`). The same code passes on one runner and
fails on another.

## Cause

`projections.qmd` reads the stored fit `inst/extdata/opaka_quickstart_fit.rds`,
checks it, refits up to three times from the stored optimum with
`rel.tol = 1e-10`, and then requires `opal_check()` to pass:

```r
for (attempt in seq_len(3L)) {
  if (isTRUE(assessment$validation$fit$passes)) break
  assessment <- opal_fit(assessment, n_passes = 1L,
    control = list(eval.max = 10000L, iter.max = 10000L, rel.tol = 1e-10))
}
stopifnot(isTRUE(assessment$validation$fit$passes))
```

* **The stored fit fails the check.** Its maximum gradient is 0.00229
  against the default `gradient_tolerance` of 0.001, with or without #172's
  atomic products (checked with `f9a7edd` and `410dc75`, R 4.6.2).
  `data-raw/generate-opaka-quickstart-fit.R` runs two default `nlminb`
  passes and stores whatever they return, so nothing guarantees the
  gradient check.
* **The refits pass with little margin.** Locally (R 4.6.2, locked
  packages, Intel Xeon) the first refit reaches a maximum gradient of
  0.00059 and the second 0.00033: below 0.001 by a factor of 2-3.
* **Where `nlminb` stops depends on the runner.** As found for the fit-count
  gate (#174), rounding-level differences between hosted CPU models change
  the optimizer's path, and these fits stop on a fairly flat surface with
  gradients up to several times 1e-3. On the failing runner, three refits
  did not reach 0.001.

`vignettes/quickstart.qmd` (chunk `refine-fit`) has the same loop after
fitting from `obj$par` (`opal_fit(fit)`, two passes), so it can fail in the
same way; it passed in run 319.

## Proposal

1. **Store a fit that passes the check with margin.** In
   `data-raw/generate-opaka-quickstart-fit.R`, after the two passes, keep
   refining until the maximum gradient is far below the tolerance (e.g.
   below 1e-5): further `nlminb` passes with a small `rel.tol`, then, if
   needed, one or two Newton steps (`par - solve(obj$he(par), obj$gr(par))`,
   kept inside the bounds) with a check that the objective does not rise.
   Store the result and assert in the script that `opal_check()` passes.
   `projections.qmd` then breaks out of its loop before refitting, on every
   runner. Regenerate as in `CONTRIBUTING.md` (step 5 of the stored-fit
   steps) and check `dev/compare-stored-fits.R` and the test references
   (`data-raw/make-test-references.R`) for knock-on changes.
2. **Make the `quickstart.qmd` refine loop robust**, since it fits from
   scratch: either the same final Newton step after the `nlminb` passes, or
   a helper used by both vignettes. If that example code would become too
   involved for a quickstart, an alternative is a documented, larger
   number of refine passes, but that only lowers the failure rate.
3. **Leave the vignettes' `stopifnot()` in place.** It is what caught this;
   the fix belongs in the fit, not in the assertion.

## Alternatives considered

* **Re-run pkgdown on failure.** Unblocks a deploy (the run will probably
  pass) but leaves `dev` builds failing at random.
* **More refine attempts only.** Lowers the failure rate without a
  guarantee; still path-dependent.
* **A looser `gradient_tolerance` in the vignettes.** Hides the problem the
  check is there to show, and contradicts the vignettes' text.

## Acceptance

* The regenerated stored fit passes `opal_check(scope = "fit")` with a
  maximum gradient below 1e-5 on R 4.6.2, and `projections.qmd`'s loop does
  not refit.
* pkgdown passes on several hosted runs (e.g. three dispatches or PR
  pushes, ideally on different CPU models).
* `quickstart.qmd` passes its check from `obj$par` with margin (maximum
  gradient well below 0.001), not just below it.
