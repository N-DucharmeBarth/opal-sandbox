# #222 + #224 cessation growth defaults: worker notes

Branch `222-224-cessation-growth` on the fork, from `upstream/dev` 64f8e09.
Three commits: f3a3ff8 (fix), cefc118 (review round 1), a3256d7 (docs note, review D2). It cherry-picks cleanly onto `upstream/main` 34e7515
(throwaway worktree; `test-growth.R` passes there, 208/208) and uses nothing
from milestone 1. Files: `R/parameters.R`, `man/get_parameters.Rd`,
`tests/testthat/test-growth.R`.

Issue texts: `opal-patches/release-0.2.0/issue-draft-cessation-sd-defaults.md`
(#222) and `issue-draft-cessation-rmax-start.md` (#224).

## #222: a bug, not a documentation mismatch

`opal_model()` under `growth_model = "cessation"` has no L1/L2 parameters and
uses the predicted lengths `mu_a[A1]`, `mu_a[A2]` as the reference lengths of
the CVs and SDs (`R/model.R`, growth module). `get_parameters()` set
`log_SD1 = log_CV1 + log_L1` and `log_SD2 = log_CV2 + log_L2`, from the
bundled VB lengths, which cessation does not use. `get_map()` fixes the SDs,
so the mismatch stayed in a fit. The roxygen ("the SDs implied by the CVs")
describes the intended behaviour, so the code is fixed.

Fix: under cessation + `"sd"`, `get_parameters()` evaluates the starting
cessation curve with `get_growth()` (the same call as `opal_model()`) and
sets `log_SD1/2 = log_CV1/2 + log(mu_a[A1]/mu_a[A2])`. VB and Richards are
unchanged (reference lengths L1/L2). The curve is only evaluated for
`"sd"`, so cessation + `"cv"` with an `A1` that is not a modeled age
(e.g. the Opakapaka quickstart's `A1 = 0`) still returns parameters as
before; under `"sd"` such an `A1` now stops in `get_parameters()` with
`get_growth()`'s "`A1` must be a modeled age" (`opal_obj()` stopped with the
same message before). `get_priors()` takes the `log_SD` prior means from the
parameter values, so they follow the new defaults.

## #224

`(L2 - L1) / (A2 - A1)` must be length 1, finite and positive, or
`get_parameters()` stops naming A1, A2, L1, L2, the failing condition and
its fix (correct A1/A2, or log_L1/log_L2 when the ages are fine; or supply the parameter list with `log_rmax`, e.g. `opal_obj(data,
parameters)`). L1/L2 come from the bundled parameter set, so the L2 <= L1
test mocks `.load_bundled_parameters()` (`local_mocked_bindings`).

## Tests (test-growth.R)

* cessation + "sd" defaults: at A1 and A2 the SD from `get_sd_at_age()`
  (as in `opal_model()`) equals `CV * mu_a[A]`, equals the `"cv"` SD there,
  for offsets 0 (both reference lengths differ from L1/L2) and -1 (only
  A2's differs; guards check which).
* #224: A2 == A1; A2 < A1; L2 == L1 and L2 < L1.
* With `R/parameters.R` reverted, 9 of 12 new expectations fail; the 3
  that pass are the two guards and SD1 at offset -1 (unchanged there).
  (f3a3ff8 tested only offset -1, so SD1 was untested; review S1.)

## Numerical impact

The objective at any given parameter vector is unchanged; only
`get_parameters()`'s starting values for cessation + "sd" change, and so the
fixed SDs of fits that rely on them. Default SDs, old -> new
(`impact.R` here; Opakapaka with A1 = 1; fits in `fit2.R`):

| Model | offset | L1, L2 | curve at A1, A2 | SD1 | SD2 |
|---|---|---|---|---|---|
| opakapaka | 0 | 6.00, 67.50 | 7.46, 38.95 | 0.510 -> 0.634 (+24%) | 5.74 -> 3.31 (-42%) |
| opakapaka | -1 | 6.00, 67.50 | 6.00, 37.48 | unchanged | 5.74 -> 3.19 (-45%) |
| opal_baseline, wcpo_bet | 0 | 30.9, 153.4 | 34.1, 95.3 | 4.98 -> 5.48 (+10%) | 16.5 -> 10.2 (-38%) |
| opal_baseline, wcpo_bet | -1 | 30.9, 153.4 | 30.9, 92.2 | unchanged | 16.5 -> 9.9 (-40%) |

SD1 is unchanged when the curve's first age is absolute age 0 (then
`mu_a[1] = L0 = L1`). The default cessation start (t50 at mid-age, k = 1)
bends well below L2 at A2, so the old default SD2 was CV2 x L2 at a much
shorter mean length (implied CV at A2 1.7x CV2).

Which fits change: none that is bundled or stored. No bundled data set uses
cessation; no stored fit (`inst/extdata/*.rds`), golden reference or
`data/` object is built with it. The EPO bigeye case study does not call
`get_parameters()`: the sandbox converter (`shared/ss3-to-opal/ss3-convert.R`)
sets `log_SD1/2` from SS3's SD1/SD2 (grep: no `get_parameters` in
`case-studies/epo-bet` or `shared/`), so it is unaffected.

Fits from the defaults themselves are not usable on bundled data either way:
Opakapaka (A1 = 1, both offsets) has a non-finite start under cessation for
"cv", old "sd" and new "sd" alike; `opal_baseline` (offset 0) fits to
degenerate optima in all three (objective ~1.3e6, t50 at its bound 0, fit
check failed; "cv" 1300352, old "sd" 1287350, new "sd" 1356999, new
convergence 1). So the change affects users who rely on default SDs for
their own cessation data; it does not change any reproducible example.

Contract/checksum: none proposed. The contract identifies saved fits whose
objective would be reinterpreted; stored fits carry their parameter values,
so none is. The golden Opakapaka test (VB, "cv") is unaffected. CONTRIBUTING
lists "default values" among numerical changes, so the PR text says so
explicitly and why no bump; the orchestrator was told in the early message.

## Verification

* `test-growth.R`: 208 passes (dev and cherry-picked onto main).
* Full suite (f3a3ff8, R 4.6.2): 0 failures, 0 errors, 8073 passes, 4 skips.
* `R CMD check --no-manual --ignore-vignettes` (quarto R package not
  installed here): 0 errors, 1 WARNING (unstated test deps data.table,
  pkgload, tibble; CRAN/Bioconductor indexes unreachable offline), 4 NOTEs
  (.renvignore; clock check offline; top-level dev/, codecov.yml;
  head/tail undefined in .opal_composition_* and plot_composition, dev's
  milestone 1 code). None from this change.
* Timing: no tape change (get_parameters() is outside the objective); the
  benchmark smoke models (Opakapaka, IO YFT) do not use cessation. The PR's
  timing-ab will confirm.

## Review round 1 (cefc118)

Review: `review.md` on sandbox branch
`claude/opal-0.2.1-maintenance-222-224-review` (0 blocking; reviewer agrees:
no contract bump, no regeneration). Applied:

* S1: the #222 test loops over `growth_age_offset` 0 and -1; per-length
  guards (`expect_identical(differs, c(offset == 0, TRUE))`); dropped the
  tautological prior-mean line. Revert count: 9 of 12 fail (above).
* N1: "initialise" -> "initialize".
* N3: the error names the failing condition: `A2 > A1` (fix A1/A2) or,
  when the ages are fine, `L2 > L1` (fix log_L1/log_L2); both offer
  supplying `log_rmax`. Tests match the fix wording.
* N2: NEWS says an unbuilt object saved without parameters takes the new
  defaults when built.

Verification (cefc118): `test-growth.R` 211/211; full suite 0 failures,
0 errors, 8076 passes, 4 skips; f3a3ff8 + cefc118 cherry-pick cleanly onto
main 34e7515, `test-growth.R` 211/211 there. `R CMD check` not rerun (test
and message wording only).

Design questions D1-D3 (review.md) left for the orchestrator; D3 (a better
default cessation start) belongs with #246, not here.

## Docs note (a3256d7, review D2; the user's decision, PR #266 open)

Roxygen paragraph in `get_parameters()` and `get_sd_at_age()`: under
cessation + "sd", `log_SD1/2` are absolute SDs at the curve's lengths at
A1/A2, fixed by `get_map()` while the curve is estimated, so the defaults
are CV-implied at the starting curve and the implied CV drifts as the
fitted curve moves (as SS3's CV_Growth_Pattern 2); use "cv" or estimate
the SDs to keep the CV relative to the fitted curve. No code change.
Verified: `devtools::document()` (get_parameters.Rd, get_sd_at_age.Rd),
`devtools::check_man()` no issues, `test-growth.R` 211/211; the three
commits cherry-pick cleanly onto main 34e7515.
