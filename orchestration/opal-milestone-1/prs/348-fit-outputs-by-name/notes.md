# Notes: 348-fit-outputs-by-name

Base: `upstream/dev` b2fa93c0. Head: fork `tmp-348-review-fixes`, 984a250c.
The PR branch `348-fit-outputs-by-name` stays at a0eefdbb until the reviewer's
fix check. #297 is not merged, so not rebased on; it also edits
`R/opal-forms.R` (one line here).

## What was built
* `R/opal-names.R` (new): keys and labels of every engine element, from the
  fit's record (or `cfg`). Nothing named is stored.
* `opal_estimates()`: the 20 columns of the accepted design and rulings 11-31.
* Bounds, `summary()`, `opal_compare()`, OSA, `plot_composition()`,
  `opal_catchability()` use the names; `a50`, `a95_minus_a50` everywhere.
* The record gains `b0_unit`, catchability versions, non-default version names,
  the growth multiplier's ages and each block's origin (the reviewer measured
  2510 bytes serialised for the io_yft record).

## Review (review.md) and rulings 25-31, 984a250c
* B1, ruling 27: a `cfg` with other numbers of model steps, indices or age
  classes is `estimates_config`; the help says equal periods cannot be told apart.
* S1, ruling 28: one value for several indices is one row, `shared` the others.
* S2, ruling 25: `growth_rmax` is `<length>/yr` (spec test corrected).
* S3, ruling 26: a diagnostic year is that of the step's last month (my own
  year-of-a-step test corrected).
* S4, ruling 29: `version` is `NA` without recorded catchability versions.
* S5, ruling 30: `B0`'s unit needs default fecundity whose values are still the
  weight vector or the weight at length (at age: averaged over the length
  distribution at age), and no spawning potential.
* Nits 1, 2, 3, 4, 6, 8 taken; 7 done for the OSA residual panels (the SDNR
  plot's axis is unchanged). The three design questions are left open.
* Nit 5: `.opal_estimates_width_guard()` and `.opal_estimates_engine_table()`
  removed. **Tests removed with them** (`test-selectivity-units.R`): "a fixed
  l50 with an estimated width past the grid gets the width message (N6)", "the
  width guard looks at every version, shared elements included (B2)", and the
  width-guard half of the N3 test (now "gives the standard errors from the
  record (N3)"). `opal_setup()`'s width message keeps its own tests.
* Of the 11 new tests, 10 fail on the 64ce3276 code. The eleventh (each element
  keeps its own origin, nit 8) is a test gap, not a bug, and passes there.

## Earlier decisions that stand
* `at_bounds_labelled` keeps `"<label> <value> <unit> (<engine name>)"`
  (ruling 21); `engine_name` of a fixed effect is its `opt$par` name, of a
  random effect `name[k]` (ruling 22); `opal_estimates()$year` is the model year.
* Noted, not changed: `plot_biomass_spawning()` labels "Spawning output
  (<mass x count>)" whatever the fecundity.

## Changed existing assertions (`test-selectivity-units.R`)
`largest_diff_label` `c(NA, NA)` to `c(NA, "B0")`; `named[2]` and
`at_bounds_labelled[2]` from `"log_B0"` to `B0 <value> (log_B0)`; filters on
selectivity rows (ruling 9); `"A95 of 12 yr"` to `"a95 of 12 yr"` and the 20
columns of `opal_estimates()` (ruling 24); two tests set `fit$map$par_sel`
instead of mocking `opal_par_index()` (ruling 24). Removed tests: above.

Spec tests: `helper-spec-348.R` and `test-spec-348-*.R` from
`tmp-348-spec-tests` (26384c21), own commit (64ce3276), then the one
`growth_rmax` unit corrected (ruling 25).

## Verification on 984a250c
* Full suite (`NOT_CRAN=true`): 122 files, 15503 expectations, 0 failed, 0
  errors, 28 skipped.
* Extended (`reference`, `io-yft`): 2755 expectations, 0 failed, 9 skipped.
* `R CMD check --no-manual`: 2 NOTEs (`.renvignore`; `head`/`tail` not
  imported, both also on `dev`), tests 14358 pass, 0 fail, vignettes rebuild.
  The `quarto` R package came from a scratch library.
* Memory cases, head against b2fa93c0: all within the baseline limits;
  allocation up to +1.3%, structural size up to +3.3%, peak RSS -9% to +0.5%.
* `assessment-tools` and `io-yft-new-interface` re-render, no `A50`/`A95`.

## Tests against `dev` (before the review)
`test-outputs-by-name.R` at 8b4e0ba8: 18 of 21 fail or error on b2fa93c0; the
three that pass are compatibility guards. Most fail because `dev` lacks the
columns or functions, so this does not isolate each ruling.

## Fix check (F1-F3)
`tmp-348-review-fixes`, a2352e67, on 984a250c: the computed `sdreport` is at
the fit's estimates (the runtime's best point is restored), the plateau message
has its assertion again, and the two comments and help sentence. The new F1
test fails on 984a250c. Setup, `outputs-by-name`, `selectivity-units` and
`spec-348` files: 13 files, 1565 expectations, 0 failed, 0 errors, 1 skipped.
The full suite, `R CMD check` and benchmarks were not rerun.
