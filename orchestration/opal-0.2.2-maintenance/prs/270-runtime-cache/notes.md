# #270 runtime cache eviction: worker notes

Fork branch `270-runtime-cache`, one commit (8d33945, first 4d94533) stacked on
`279-start-check-once` c8901b7 (itself on `274-start-check-newton`); to be
rebased onto `upstream/dev` after #274 and #279 merge. Files: `R/opal-cache.R`
(new), `R/opal-fit.R`, `R/opal-io.R`, `R/opal-lifecycle.R`,
`R/opal-object.R` (cache call sites), `NAMESPACE`, `man/opal_clear_cache.Rd`
(new), `_pkgdown.yml` (reference entry), `tests/testthat/test-runtime-cache.R`
(new). Not touched: `R/opal-config*.R`, CONFIG-SPEC, `NEWS.md`.

Outcome: **growth is material, so eviction and `opal_clear_cache()` were
added** (not a close proposal).

## Measurement (`memory.R`, this container, R 4.6.2, OpenBLAS 0.3.34)

One R process: the quickstart fixed-effect fit, then the phased-estimation
article's random-effect model (`rdev_y` random, start at the fixed-effect
estimates): build, fit, two-phase fit, `opal_profile()` on `log_B0` (3
values), `opal_multistart()` (start plus 2 jitters), 3 refits; then the
results are dropped and the caches cleared. Resident memory (VmRSS, after
`gc()`), cached runtimes in both caches, and the step's seconds:

| Step | before: RSS MB / runtimes / s | limit 4 (default) | limit 8 |
| --- | --- | --- | --- |
| start | 370 / 0 / 0 | 370 / 0 / 0 | 370 / 0 / 0 |
| fixed fit | 424 / 3 / 2 | 429 / 3 / 1 | 430 / 3 / 2 |
| RE build | 1020 / 4 / 9 | 1019 / 4 / 9 | 1020 / 4 / 10 |
| RE fit | 1532 / 6 / 46 | 1541 / 4 / 40 | 1534 / 6 / 42 |
| RE phased fit | 2042 / 8 / 40 | 2036 / 4 / 36 | 2048 / 8 / 36 |
| RE profile x3 | 5479 / 17 / 163 | 2306 / 4 / 162 | 3388 / 8 / 168 |
| RE multistart x3 | 6985 / 22 / 208 | 2038 / 4 / 236 | 2666 / 8 / 221 |
| RE refits x3 | 8444 / 25 / 122 | 2097 / 4 / 138 | 3609 / 8 / 136 |
| drop results | 8444 / 25 / 0 | 2097 / 4 / 0 | 3609 / 8 / 0 |
| clear caches | 660 / 0 / 1 | 590 / 0 / 0 | 586 / 0 / 1 |

"before" is f7ad258 (no limit; its caches were cleared by hand at the end).
Each random-effect runtime is about 0.5 GB. Dropping the results frees
nothing: the cache holds the runtimes. The step times vary by about 10%
between runs. Limits 4 and 8 give the same times, so the differences from
"before" are noise rather than rebuilds (a rebuild costs about 10 s, like the
RE build).

Refits of the same object add a cache entry each, because the identity
includes the fit's diagnostics (timings); with the limit this no longer
matters.

## Change

* `R/opal-cache.R`: `.opal_cache_put()` / `.opal_cache_get()` for both
  caches, with one least-recently-used order across them;
  `getOption("opal.runtime_cache_size", 4L)` runtimes are kept (0 keeps
  none, `Inf` keeps all; anything else errors). A dropped runtime is rebuilt
  when needed: `opal_rtmb()` of a fitted object rebuilds and checks the
  stored fit (as for a read object), and an unfitted one is built and its
  start checked again (#267).
* `opal_clear_cache()` (exported): drops every cached runtime, runs `gc()`,
  returns the number dropped invisibly. Documented with `@seealso`
  (`opal_build()`, `opal_rtmb()`), not `@family`, to avoid touching 21 Rd
  files that milestone 1 workers may edit; added to `_pkgdown.yml` next to
  `opal_io`.
* The six call sites that assigned to or read the caches now use the helpers.

## Tests (`test-runtime-cache.R`, new, 15 expectations)

* With a limit of 2: the two most recent runtimes are kept, use makes a
  runtime recent, and a dropped runtime is rebuilt with the build's
  objective.
* A random-effect fit after `opal_clear_cache()`: `opal_rtmb()` and
  `opal_report()` give the same `last.par.best` and spawning biomass.
* A limit of 0 keeps nothing and still fits; a negative limit errors; `Inf`
  is accepted.

## Verification

On 4d94533 (stacked on f7ad258; R 4.6.2, installed package):

* Full suite (`test_dir`, `NOT_CRAN=true`): 0 failures, 0 errors, 3 skips,
  9202 passes.
* `R CMD build --no-build-vignettes --no-manual`, `R CMD check --no-manual
  --ignore-vignettes` (`_R_CHECK_FORCE_SUGGESTS_=false`): tests OK, 2 NOTEs,
  both already on `dev`. The new Rd and example check cleanly.
* `phased-estimation.qmd` rendered with Quarto: `random` chunk 2168.93 /
  1863.91, sigma_R 0.3037869 (unchanged).
* Roxygen 8.1.1 (as `Config/roxygen2/version`): only `NAMESPACE` and
  `man/opal_clear_cache.Rd` change.

Restacked onto #279's review fixes (c8901b7) as 8d33945: no conflicts;
`test-runtime-cache.R`, `test-makeadfun-args-reserved.R`,
`test-random-effect-validation.R` and `test-opal-object.R` pass there.

## Open questions

* Default 4: about 2 GB peak for this random-effect session, with no
  measurable time cost here. A user who calls `opal_rtmb()` on many objects
  in turn rebuilds more often; the option raises the limit.
* `check_pkgdown()` could not run here (the quarto R package is not
  installed; same on the base); CI's pkgdown job checks the reference index.
