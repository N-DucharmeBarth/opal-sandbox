# Notes: 348-fit-outputs-by-name

Base: `upstream/dev` b2fa93c0. Head: fork `348-fit-outputs-by-name`, a0eefdbb.
#297 also edits `R/opal-forms.R` and merges first; the change here is one line.

## What was built
* `R/opal-names.R` (new): keys and labels of every engine element, from the
  fit's record (or `cfg`). Nothing named is stored.
* `opal_estimates()`: the 20 columns of the accepted design and rulings 11-20.
* Bounds, `summary()`, `opal_compare()`, OSA, `plot_composition()`,
  `opal_catchability()` use the names; `a50`, `a95_minus_a50` everywhere.
* The record gains catchability versions, non-default version names, the
  growth multiplier's ages and each block's origin (io_yft record 1677 to
  2565 bytes serialized, measured before the rulings; `b0_unit` has since
  been dropped from it).

## Decisions and departures from the rulings (please check)
* **`at_bounds_labelled`** (ruling 17) keeps #337's form
  `"<label> <value> <unit> (<engine name>)"`. The bare `"label (engine name)"`
  would change an existing assertion (`test-selectivity-units.R`, the
  `fleet_3:peak [0-9.]+ cm` match) and CONFIG-SPEC 5.12a's example.
* **`engine_name`** (ruling 16): a fixed effect keeps its `opt$par` name (what
  `opal_par_index()` and `metrics$at_bounds` use), so a vector with a single
  estimated element has the bare name; random effects are `name[k]`, k the
  element's place in the parameter.
* **`B0` unit** (ruling 13) is mass times count units also when the user gave
  fecundity or spawning potential, whose unit opal does not know.
* **OSA and plot `year`** is the calendar year the step starts in;
  `opal_estimates()$year` is the model year (ruling 14).

## Existing assertions changed (`test-selectivity-units.R`)
Named in the design message: `largest_diff_label` `c(NA, NA)` to `c(NA, "B0")`;
`named[2]` and `at_bounds_labelled[2]` from `"log_B0"` to `B0 <value> t (log_B0)`.

Allowed by ruling 9: filters on selectivity rows (`parameter %in%
"selectivity"` or `^par_sel`), including the two "every unit is yr" checks,
now that `B0` has the unit `t`.

**Not covered by ruling 9, needs the orchestrator's OK:**
* `"A95 of 12 yr"` to `"a95 of 12 yr"` (the user's lowercase age names).
* `names(e)` of `opal_estimates()`: the 7 old columns to the 20 accepted ones.
* Set-up only, same assertions: two tests that mocked `opal_par_index()`
  (shared element; single `par_sel` element) now set `fit$map$par_sel`,
  because the table no longer calls `opal_par_index()`.

## Verification
On a0eefdbb:
* Extended tests (`reference|io-yft`): 2755 expectations, 0 failed, 9 skipped.
* Memory benchmark cases, head against base: structural bytes +0.1 to +3.2%,
  allocation within +1%; all within the baseline limits.
* `assessment-tools` and `io-yft-new-interface` re-render with no `A50`/`A95`.
* Full suite (`NOT_CRAN=true`): 114 files, 15221 expectations, 0 failed, 0
  errors, 28 skipped.
* `R CMD check --no-manual`: 2 NOTEs (`.renvignore`; `head`/`tail` not
  imported from utils, as on `dev`), tests 14097 pass, 0 fail, vignettes
  rebuild. The `quarto` R package is not in the container's library; it was
  installed into a scratch library for this run.
* New tests on `dev` (checked before the rulings): all fail or error except
  three compatibility guards (age names are not slots of length selectivity;
  `sdreport = FALSE` and `summary()` do not evaluate the model; an OSA table
  stored before the calendar columns still plots). The catalogue test fails
  there only on its `composition_argument` expectation.
* The tests added for the rulings were not run against `dev`.

## Rulings 21-24 (after a0eefdbb)
`tmp-348-review-fixes` 8b4e0ba8 (the PR branch stays at a0eefdbb): ruling 23,
`B0` has the unit mass x count only with default fecundity and no user
spawning potential, else `NA`; test added. The two `B0` matches in
`test-selectivity-units.R` are back to no unit (opaka's fecundity is the
user's). Checked: `selectivity-units`, `outputs-by-name` and the catalogue
tests, 248 expectations, 0 failed. Full suite, `R CMD check` and benchmarks
not rerun on this head. This replaces the `B0` unit decision above.

Noted, not changed: `plot_biomass_spawning()` (`R/plots.R`, about line 540)
labels "Spawning output (<mass x count>)" whatever the fecundity.

Tests of rulings 11-20 against `dev` (b2fa93c0): `test-outputs-by-name.R`
with this head's file, 18 of 21 tests fail or error there. The three that pass
are the guards: age names are not slots of length selectivity; `sdreport =
FALSE` and `summary()` do not evaluate the model; an OSA table stored before
the calendar columns still plots. Most fail because `dev` lacks the columns
or functions, so this does not isolate each ruling.

## Spec tests
`tmp-348-review-fixes` 64ce3276 adds `helper-spec-348.R` and
`test-spec-348-*.R` from `tmp-348-spec-tests` (26384c21), unchanged, as their
own commit. With `selectivity-units`, `outputs-by-name` and the catalogue: 11
files, 508 expectations, 0 failed, 0 errors, 0 skipped.
