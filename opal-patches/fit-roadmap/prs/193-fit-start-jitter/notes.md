# #193 `opal_fit(start = )`, `opal_jitter()`: notes

* Fork branch: `N-DucharmeBarth/opal@193-fit-start-jitter`
* Upstream PR: N-DucharmeBarth-NOAA/opal#202
* Base: `ef54f72` (upstream `dev`, merge of #198 = #185; also contains #201
  = #200 and #196 = #195).
* Head: `2c4147f7d3c50f09630fd02fafd26a680047101a` (one commit). Earlier heads:
  `fd60cdd` (on `f5698b4`), `1351b12` (on `b0941d5`).
* Issue text from `opal-patches/multistart-jitter/issue-draft-J1-start-jitter.md`
  and `issue-draft-multistart-jitter.md` (upstream issue API refused here).

## Design notes

* `start` may be a list of one named vector, so `starts["jitter_1"]` keeps
  its label in the record (the issue's "label, if given").
* `opal_jitter()` draws the whole vector per start with
  `runif(n, -scale, scale)` (`rnorm(n, 0, scale)`), the same arithmetic as
  the harness. Zero-scale elements (not named in `parameters`/`scale`) take
  no draw: R's `runif()`/`rnorm()` return the bound without drawing, so the
  stream depends on the subset (still reproducible).
* The caller's RNG state is captured at the top of the function, because
  building an unbuilt object consumes random numbers. Seen in testing: with
  no `.Random.seed`, one was left behind before the fix.
* `around = "start"` on a fitted object rebuilds the runtime on an unfitted
  copy, because opal tapes a fitted object at its optimum.

## Rebase onto `ef54f72` (after #200 and #185 merged)

* Conflict in `NEWS.md` only; kept both entries, #193 above #185. The R code
  merged cleanly and `document()` was a no-op.
* Default path: the Opakapaka quickstart (`opal_fit(x)`, and with
  `newton_steps = 5L`) at `verbose` 0, 1 and 2 is `identical()` to `ef54f72`
  (each installed in its own library; objective 1832.41212839071,
  evaluations 32/23; with Newton 1832.41212838113).
* Full `devtools::test()`: 0 failed, 0 errors, 4 skipped, 4274 passed,
  including "opal_jitter() reproduces the benchmark harness's Opakapaka
  starts".
* `R CMD check --no-manual --ignore-vignettes`: 2 NOTEs, both already on
  `dev`.

## Rebase onto `b0941d5` (after #195 merged)

* Conflicts in `R/opal-lifecycle.R`, `R/opal-fit.R`, `NEWS.md` and
  `man/opal_fit.Rd`. `start` now goes through #195's
  `.opal_optimise_start(x, object, start)`, which returns
  `list(label, par, supplied)`. The record is written in
  `.opal_optimise_attach()` only for a supplied start. `opal_fit()`'s
  signature ends `newton_steps, verbose, start`. `man/` was regenerated, not
  merged; NEWS has #193 above #195.
* Added: with `verbose >= 1`, a supplied start prints `opal_fit: start <label>`
  (`start supplied` without a label), with a test.

### Verification after the rebase

* `devtools::document()`: idempotent; working tree clean.
* Default path: the Opakapaka quickstart (`opal_fit(x)`, and with
  `newton_steps = 5L`) at `verbose` 0, 1 and 2 is `identical()` to `dev`.
  The comparison used a library of `a4c4ebf`, whose tree is identical to
  `b0941d5`.
* `devtools::test(filter = "fit-start-jitter|fit-verbose|newton-polish")`:
  all pass, including the harness-start equivalence.
* Full `devtools::test()`: 0 failed, 0 errors, 4 skipped, 4161 passed.
* `R CMD check --no-manual --ignore-vignettes`: 2 NOTEs, both already on
  `dev`.

## Local verification before the rebase (base `f5698b4`; R 4.6.2, roxygen2 8.1.1)

* `devtools::document()`: NAMESPACE export, `man/opal_jitter.Rd`,
  `man/opal_fit.Rd` and a family link on 15 other pages; committed;
  working tree clean.
* Default path unchanged: Opakapaka quickstart, `opal_fit(x)` and
  `opal_fit(x, newton_steps = 5L)`: results `identical()` to base `f5698b4`.
* Harness equivalence: `opal_jitter(x, n = 7L, scale = 0.1, method =
  "uniform", seed = 174L)` is `identical()` (unnamed) to
  `attr(benchmark_fit_starts(obj, parameters), "parameters")` with its fits
  stubbed.
* `devtools::test(filter = "fit-start-jitter")`: all passed, no failures.
* Full `devtools::test()`: 0 failed, 0 errors, 4 skipped, 4114 passed.
* `R CMD check --no-manual --ignore-vignettes`: 2 NOTEs, both already on
  `dev`.

## Hosted results

(to fill once the PR is open)
