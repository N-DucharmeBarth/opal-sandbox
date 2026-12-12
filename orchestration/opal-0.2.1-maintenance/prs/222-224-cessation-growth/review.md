# Pre-PR review: `222-224-cessation-growth` (f3a3ff8)

Reviewer session for job "opal 0.2.1 maintenance", issues #222 and #224.
Base `upstream/dev` 64f8e09; diff `upstream/dev...f3a3ff8` (R/parameters.R,
man/get_parameters.Rd, tests/testthat/test-growth.R). R 4.6.2, opal loaded
with `pkgload::load_all()`. Scripts: `edge.R` and `cap.R` in this session's
scratchpad (summarised below; not committed).

**Verdict:** correct fix. No blocking findings. One should-fix (test
coverage and an inaccurate claim in the PR text), three nits. No contract
bump or regeneration needed.

Counts: blocking 0, should-fix 1, nit 3, design questions 3.

## Blocking

None.

## Should-fix

### S1. The #222 test does not cover SD1, and "all six new expectations fail with the change reverted" is not true

`tests/testthat/test-growth.R:494-517`. The test uses
`growth_age_offset = -1` with `A1 = 1`, so `mu_a[A1] = L0 = L1` and the old
and new `log_SD1` are identical. Reproduced: with `R/parameters.R`
reverted to `upstream/dev`, only 2 of the 5 expectations in this test fail
(lines 512 and 515, both SD2). Line 509 (`expect_false`, a guard) passes, as
it should. Line 511 (SD at A1) and line 516 (prior mean follows) also pass, so
neither tests anything that changed. The SD1 half of the fix (+24% at offset 0
on Opakapaka, +10% on `opal_baseline`/`wcpo_bet`) has no test: a regression
that put `log_L1` back for SD1 only would pass.

The #224 tests are fine: all four fail on revert (2 iterations in the L2
loop). Across the PR, 6 of 9 new expectations fail on revert, not "all six".

Line 516 (`get_priors(p, data)$log_SD1$par1 == p$log_SD1`) is true for any
`p`, so it shows nothing about the new defaults. It is harmless but does not
support the "prior mean follows" claim on its own.

Fix: run the #222 test for `growth_age_offset = 0` too (or only for 0). At 0,
both reference lengths differ from L1/L2 (7.46 vs 6.00 and 38.95 vs 67.50 on
Opakapaka), and both SD expectations fail on revert. Make the `expect_false`
guard check each reference length separately:
`expect_true(all(abs(L_ref - exp(c(p$log_L1, p$log_L2))) > 1e-6))` at offset 0.
In the PR text and notes, replace "All six new expectations fail with the
change reverted" with an accurate count.

Optional, to make the test less tautological: it recomputes the curve with
the same `get_growth()` call as the implementation, so an input mismatch
shared by both would pass. `cap.R` (below) checks against the model itself
by mocking `get_sd_at_age` to `REPORT()` its `L1`/`L2` arguments. That could
become the test if the worker wants it.

## Nits

### N1. Spelling: "initialise"

`R/parameters.R:65`. The error says "to initialise"; the package (roxygen in
the same file, lines 13, 21, 23, 34) uses "initialized". Use "initialize".

### N2. NEWS could mention unbuilt saved objects

Reproduced: `opal_obj(data, model = "opakapaka")` with cessation + `"sd"`,
saved unbuilt with `opal_save()` and read back, still has
`parameters = NULL`. `opal_build()` then resolves the defaults through
`get_parameters()` (`R/opal-object.R:475`), so the same saved object builds
with the new SDs after the upgrade, with no warning. This is how every
changed default (`get_map()`, `get_bounds()`) behaves, and it is not a
contract matter (see below). The NEWS line "saved fits are unchanged" is
correct. Optionally add "unbuilt objects saved without parameters take the
new defaults when built".

### N3. Error for `L2 <= L1` offers a fix the user cannot apply

`R/parameters.R:65-70`. When the bundled `L2 <= L1` (only reachable through
a mocked bundle today), "Correct `A1` and `A2`" does not help. The second
alternative (supply `log_rmax`) covers it, so this is wording only. It can
stay as is.

## Contract question (worker's open question)

**No bump and no regeneration.** The contract
(`.opal_model_scientific_version`, CONTRIBUTING "Numerical changes") marks
saved fits and objects whose objective would be reinterpreted. Here the
objective at a given parameter vector is unchanged: `opal_model()` is not
touched and the tape is identical. Built objects and fits store their
parameters. The golden reference (Opakapaka quickstart, vonB, `"cv"`) and the
stored fit `inst/extdata/opaka_quickstart_fit.rds` do not use cessation, so the
golden test cannot fail. Only one case is affected: unbuilt objects saved
with `parameters = NULL` (N2). These re-resolve every default on build by
design, and a contract bump would not change that: they carry no results to
invalidate. The PR text already states that CONTRIBUTING counts default values
as a numerical change and explains why there is no bump. That is the right
handling.

## Design questions (not blocking)

* D1 (§6 partitions, §7). `get_parameters()` and `opal_model()` assume one
  curve and one pair of reference lengths. With the sex/growth-morph
  partition reserved for v7, a cessation curve per version would need one
  pair of default SDs per version, each evaluated at that version's curve.
  Should #246's data-driven parameter defaults record this rule as
  "the SD default is CV times the version's curve at A1/A2"? CONFIG-SPEC's
  `growth_sd_1/2` rows give a transform only.
* D2 (§2, §7). Under cessation, the SD reference lengths are `mu_a[A1]`,
  `mu_a[A2]` of the *current* curve. When the curve parameters are estimated
  and `log_SD1/2` are fixed (the `get_map()` default), the SD at A1/A2 is
  fixed. The implied CV therefore drifts as the curve moves away from the
  start. Under vonB the SD is fixed at the estimated L1/L2. That matches
  SS3's CV_Growth_Pattern 2. Is it intended that the fixed SDs depend on the
  starting curve, so that refits from other starts give different fixed
  SDs? A note in `?get_sd_at_age` would help.
* D3 (§8). The default cessation start (t50 at mid-age, k = 1) gives a curve
  well below L2 at A2, and the worker found the bundled data do not fit from
  it. A better default start (for example a `t50_gc`/`log_rmax` that puts
  `mu_a[A2]` near L2) belongs with #246's defaults, not in this PR.

## What I checked and found clean

* **Same inputs as `opal_model()`.** Both call `get_growth(n_age, A1, A2,
  growth_model = "cessation", L0, log_rmax, log_k_gc, t50, age_offset)` with
  default `min_age = 1`. Both treat `growth_age_offset` as 0 when absent
  (`R/model.R:118-125`), and both index `mu_a[A1]`/`mu_a[A2]`, where index
  equals model age. The growth arrays have no sex or partition dimension, so
  there is nothing to mismatch there. Verified from inside the
  tape (`cap.R`: `get_sd_at_age` mocked to `REPORT()` its reference lengths
  and the SDs at A1/A2, Opakapaka with A1 = 1). Offset 0: the model uses
  7.46424, 38.94543, and the SDs at A1/A2 are 0.634461, 3.310362 =
  CV x L_ref. Offset -1: 6.0000, 37.4812, SDs 0.5100, 3.1859. These equal
  `get_parameters()`'s defaults, and the objective is finite.
* **Values:** reproduce the worker's table (`edge.R`): Opakapaka offset 0 SD
  0.634/3.310; offset -1 0.510/3.186; `opal_baseline` and `wcpo_bet` offset 0
  5.484/10.248.
* **Edge cases (`edge.R`).**
  * The quickstart `A1 = 0` under `"sd"` and `A2 = n_age + 1` stop with
    `get_growth()`'s "must be a modeled age". Non-integer A1 (1.5) does the
    same.
  * Vector, `NA` and missing (`NULL`) A1, and `A1 == A2`, stop with the #224
    message. `.format_growth_input()` shows `<length 2>`/`<length 0>`/`NA`.
    `||` short-circuits before `!is.finite()` sees a vector.
  * `A2 = n_age` works.
  * Under `"cv"`, a non-modeled A1 still returns parameters, as before.
* **vonB and Richards unchanged.** `log_SD - log_CV - log_L` is 0 for both
  SDs under `"sd"`.
* **User-supplied parameters are never overwritten.** `get_parameters()`
  only builds defaults. Its one package caller, `opal_build()`, calls it only
  when `x$parameters` is NULL. `get_priors()` reads `log_SD1/2` from
  whatever parameters it is given (`R/priors.R:93-101`).
* **Error style.** `stop(..., call. = FALSE)` and backticked names, like the
  sibling errors in `R/growth.R`. `?get_parameters` Rd matches roxygen and
  behaviour.
* **Downstream.**
  * No `get_parameters()` call with cessation in `vignettes/`, `dev/`,
    `data-raw/` or `inst/`, and no stored fit, golden reference or `data/`
    object uses cessation.
  * The sandbox has no `get_parameters()` call outside the worker's scripts.
    The EPO bigeye converter sets `log_SD1/2` from SS3 and is unaffected.
  * `.format_growth_input()` runs outside the tape, so `opal_globals()` needs
    nothing.
  * The tape is unchanged, so timing-ab should show no change.
* **Test isolation.** `local_mocked_bindings()` inside the `for` loop of
  `test_that()` is scoped to the test. Two calls stack and are both undone
  at test exit. The bundled parameters are restored, and later tests in the
  file pass. No assertion was weakened: the diff only adds tests.
* **Runs.** `test-growth.R` at f3a3ff8 passes (208 expectations). The commit
  cherry-picks cleanly onto `upstream/main` 34e7515, and `test-growth.R`
  passes there (52 tests, 208 expectations, 0 failures). I did not re-run
  the full suite or `R CMD check`.

Unrelated, seen in passing: `opal_build(opal_obj(d, p))` on
`opaka_quickstart_inputs()$data` with `p = get_parameters(model =
"opakapaka")` (cessation + `"sd"`) stops with "Prior name and parameter index
disagree in prior 3". The data's precomputed priors index the quickstart's
own parameter list, not the bundled one. This is not caused by the PR, and I
did not investigate it further.
