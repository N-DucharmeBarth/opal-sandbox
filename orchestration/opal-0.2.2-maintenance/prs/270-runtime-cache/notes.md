# #270 runtime cache eviction: worker notes

Fork branch `270-runtime-cache`, two commits, now a3ce5a7 + 4a57132 on 279 574dcf8 (earlier 8d33945 + f3d8eb5, d550f7f + e299be0, e2cec9e + 98d1fe3) stacked on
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

| Step | before: RSS MB / runtimes / s | limit 4, 8d33945 | limit 8, 8d33945 | limit 4, review fixes |
| --- | --- | --- | --- | --- |
| start | 370 / 0 / 0 | 370 / 0 / 0 | 370 / 0 / 0 | 370 / 0 / 0 |
| fixed fit | 424 / 3 / 2 | 429 / 3 / 1 | 430 / 3 / 2 | 426 / 3 / 1 |
| RE build | 1020 / 4 / 9 | 1019 / 4 / 9 | 1020 / 4 / 10 | 1016 / 4 / 9 |
| RE fit | 1532 / 6 / 46 | 1541 / 4 / 40 | 1534 / 6 / 42 | 1539 / 4 / 43 |
| RE phased fit | 2042 / 8 / 40 | 2036 / 4 / 36 | 2048 / 8 / 36 | 1491 / 4 / 37 |
| RE profile x3 | 5479 / 17 / 163 | 2306 / 4 / 162 | 3388 / 8 / 168 | 2283 / 4 / 170 |
| RE multistart x3 | 6985 / 22 / 208 | 2038 / 4 / 236 | 2666 / 8 / 221 | 2074 / 4 / 224 |
| RE refits x3 | 8444 / 25 / 122 | 2097 / 4 / 138 | 3609 / 8 / 136 | 2054 / 4 / 132 |
| drop results | 8444 / 25 / 0 | 2097 / 4 / 0 | 3609 / 8 / 0 | 2054 / 4 / 0 |
| clear caches | 660 / 0 / 1 | 590 / 0 / 0 | 586 / 0 / 1 | 617 / 0 / 0 |

"before" is f7ad258 (no limit; its caches were cleared by hand at the end).
Each random-effect runtime is about 0.5 GB. Dropping the results frees
nothing: the cache holds the runtimes.

Time cost (corrected after review S3; the first version called the
differences noise, which the table does not support). Using an object whose
runtime was evicted costs one rebuild, about the build time (~10 s for this
model). At 8d33945 an unfitted object's rebuild also re-ran the start check;
since the review fixes it does not (the checked-identity record), so the
remaining cost is the rebuild itself: a fitted object's runtime is rebuilt
and checked against the stored fit. In this session that is about +16 s in
the multistart (rebuilding `fit_random`'s runtime, evicted by the profile)
and +7 to +10 s in the profile and the refit loop, about 30 s over ~10
minutes, against 6.4 GB less memory. Step times also vary by a few seconds
between runs.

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

## Review round (review.md on claude/opal-0.2.2-maintenance-270-review, de1647b)

Commit f3d8eb5 on 8d33945:

* S1: `.opal_cache_limit()` is called in `opal_build()` and in both cache
  helpers (before `assign()`), so an invalid option errors before a fit's
  optimisation. Test: a bad option after `opal_build()`; `opal_fit()` errors
  with 0 calls of `.opal_optimise_passes()` (1 on 8d33945).
* S2: `.opal_cache_state$checked`, the identities of unfitted objects whose
  start was checked in this session (hashes only, never evicted, cleared by
  `opal_clear_cache()`). `opal_build()` of a built object with a recorded
  identity skips the warm-up rebuild; `opal_rtmb()` rebuilds an unfitted
  object with estimated random effects and a recorded identity with
  `check = FALSE` (a newly constructed runtime, as after the check's reset).
  `.opal_obj_has_random()` keeps objects whose random blocks are all mapped
  on the fixed-effect check (the full suite caught that case). Test: at
  limits 0, 1 and 4, a first random-effect fit runs 1 check, a refit of the
  built object after two other builds 0, `opal_rtmb()` 0, and after
  `opal_clear_cache()` a build checks again (fails on 8d33945).
* S3: re-measured (table above, last column) and the cost stated in notes
  and PR text.
* N1: `.opal_cache_get()` also evicts, so a lowered limit applies at the next
  access. Test (fails on 8d33945).
* N2: test of the order shared by both caches (pins existing behaviour, so it
  passes on 8d33945 too).
* N3: one runtime can take two slots on the legacy `opal_fit` paths
  (`update_opal_fit()` and `opal_from_fit()` store it under two ids); that
  only lowers the effective limit there. Comment in `R/opal-cache.R`.
* N4: `opal_obj()` ("cached within the current session, a bounded number"),
  `opal_build()`/`opal_rtmb()` (`fresh`, `@seealso`) and `opal_read()`
  (`@seealso`) link `opal_clear_cache()`; Rd regenerated (`opal_obj.Rd`,
  `opal_build.Rd`, `opal_io.Rd`, `opal_clear_cache.Rd`).
* D2: the example sets the option and restores it. D1 is recorded by the
  orchestrator for the end-of-wave DESIGN proposals.

Verification on f3d8eb5: full suite 0 failures, 0 errors, 3 skips, 9230
passes; R CMD check tests OK, the 2 NOTEs already on `dev` (new Rd and
example check cleanly); `phased-estimation.qmd` rendered on the first
version of this commit (before `.opal_obj_has_random()`, which does not
touch that model): 2168.93 / 1863.91, sigma_R 0.3037869, unchanged.

## Restack on 279 574dcf8 (dev 6e7878b)

`git rebase --onto 574dcf8 119e33d`, no conflicts: a3ce5a7 + 4a57132.
Roxygen 8.1.1 writes nothing (docs in sync with the new base). On 4a57132:
`test-random-effect-validation.R` 24, `test-makeadfun-args-reserved.R` 10,
`test-runtime-cache.R` 7, `test-opal-object.R` 21, `test-benchmark-models.R`
16 (1 skip) tests, 0 failures. Pushed with lease (was 98d1fe3).

## Restack on 279 86fafbb (Copilot fix for PR 286)

`git rebase --onto 86fafbb 574dcf8`, no conflicts: f47aaef + 5573dd2. On
5573dd2: `test-random-effect-validation.R` 24, `test-makeadfun-args-reserved.R`
10, `test-runtime-cache.R` 7, `test-opal-object.R` 21 and
`test-benchmark-models.R` 16 (1 skip) tests, 0 failures. Pushed with lease
(was 4a57132).

## Rebase onto dev 11d5520 (#279 merged as PR 286; dev also has #242)

`git rebase --onto upstream/dev 86fafbb`, no conflicts: 5fa9f4b + e65534a.
Roxygen writes nothing. Full suite 0 failures, 0 errors, 3 skips, 10349
passes; R CMD check tests OK, the 2 NOTEs already on `dev`. Pushed with
lease (was 5573dd2). The PR draft now has the base, the verification and the
open question on the default limit.

## Final review (review-final.md on claude/opal-0.2.2-270-review-final, c017b02)

Commit 7ef9b03 on e65534a. It is on fork branch `tmp-270-review-final-fixes`
only; `270-runtime-cache` stays at e65534a until the review.

* SF1: `opal_attach_fit()` drops the `fit:` entry that its legacy constructor
  call cached (`.opal_cache_drop()`, new). The exported constructor is
  unchanged. A fit now takes one slot, and `opal_clear_cache()` counts each
  runtime once. The cache comment and `@return` are corrected. Test: on a
  cleared cache, `opal_fit(opal_build(x))` leaves exactly the built and the
  fitted `obj:` entries, `.opal_fit_runtime_cache` is empty, and
  `opal_clear_cache()` returns 2 (it fails on e65534a).
* N1 (done; small): a fit attached by `opal_attach_fit()`, or a stored fit
  rebuilt and verified by `opal_rtmb()`, is recorded as checked. A later
  `opal_build()` of it skips the warm-up rebuild. `opal_rtmb()` still
  rebuilds it when the runtime is needed, so `opal_read(rebuild = TRUE)` now
  calls `opal_rtmb()` after `opal_build()` to keep "rebuild". Test: with a
  counter on `.opal_obj_make_runtime()`, an evicted fit gives 0 rebuilds in
  `opal_build()`, 1 in `opal_rtmb()` (with the stored `last_par_best`), and
  1 in `opal_read(rebuild = TRUE)` (fails on e65534a).
  Timing (`multistart.R`: a multistart with 2 jitters around the
  random-effect fit, after 4 builds evicted its runtime, default limit). One
  rebuild fewer (11 -> 10 runtimes built); the time difference is within
  noise:

  | Run | e65534a | 7ef9b03 |
  | --- | --- | --- |
  | 1 | 211.1 s | 231.4 s |
  | 2 | 217.3 s | 216.3 s |
  | 3 | 216.9 s | 208.6 s |

  Runs 2 and 3 alternated base and fix; run 1 ran alone.
* N2: `opal_clear_cache()`'s details now say what is not checked again
  (`opal_build()`, and `opal_rtmb()` for random-effect starts) and what is
  (a fixed-effect start in `opal_rtmb()`, one evaluation; a stored fit's
  runtime, rebuilt and checked against the fit).
* Memory re-measured (`memory.R`, limit 4): fixed fit 418 MB / 2 slots, RE
  build 1019 / 3, RE fit 1540 / 4, phased 2051 / 4, profile 2816 / 4,
  multistart 2642 / 4, refits 2087 / 3, clear 582 / 0. The peak rises from
  2.3 to 2.8 GB because the four slots now hold four distinct runtimes (the
  reviewer's variant F gave about 2.9 GB). The default stays at 4, as
  instructed; the PR draft says so.

Verification on 7ef9b03: full suite 0 failures, 0 errors, 3 skips, 10359
passes; R CMD check tests OK, the 2 NOTEs already on `dev`; roxygen writes
only `man/opal_clear_cache.Rd`.

## Copilot review 6346385364 on PR 290 (copilot-290.md on claude/opal-milestone-1-orchestrator)

Commit bf54215 on 7ef9b03, on fork branch `tmp-270-copilot-fixes` only.
All three comments were reproduced on 7ef9b03 (`repro-copilot-290.R`:
runtime builds counted with `trace()`, slots from the cache order) and are
fixed; replies are in `copilot-replies-290.md`.

| id | on 7ef9b03 | on bf54215 |
| --- | --- | --- |
| 4925743886 (C1): `opal_build()` of an evicted converted legacy fit | 1 runtime build | 0 |
| 4925743941 (C2): `opal_read(rebuild = TRUE)` of a built, unchecked object at size 0 | 2 builds | 1 |
| 4925743981 (C3): reattach a cached fit with 4 slots at limit 4 | 3 slots after | 4 (same keys) |

* C1: `opal_from_fit()` records the converted identity as checked.
* C2: `opal_read(rebuild = TRUE)` runs `opal_build()` for an unresolved
  object and `opal_rtmb()` for a built one, not both. This also covers the
  fix check's nit 1.
* C3: `opal_attach_fit()` runs the legacy constructor inside
  `.opal_cache_suspended()`, so `.opal_cache_put()` stores and evicts nothing
  for the temporary result. `.opal_cache_drop()` is removed.
* The fix check's nit 2: the PR draft's limit-8 column is labelled "before
  the one-slot fix".
* Tests: one per comment in `test-runtime-cache.R`; all three fail on
  7ef9b03.

Verification on bf54215: full suite 0 failures, 0 errors, 3 skips, 10367
passes; R CMD check tests OK, the 2 NOTEs already on `dev`.
