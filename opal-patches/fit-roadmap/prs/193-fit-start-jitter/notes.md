# #193 `opal_fit(start = )`, `opal_jitter()`: notes

* Fork branch: `N-DucharmeBarth/opal@193-fit-start-jitter`
* Base: `f5698b413fea89d707e50ae6f835e32b8df03984` (upstream `dev`); not yet
  rebased onto #195 (merges after it).
* Head: `fd60cdda84b510d62d35a068f359ea3166683cd0` (one commit)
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

## Local verification (R 4.6.2, roxygen2 8.1.1)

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
