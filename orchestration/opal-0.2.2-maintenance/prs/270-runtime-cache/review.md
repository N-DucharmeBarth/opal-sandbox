# Pre-PR review: `270-runtime-cache` (#270)

Reviewed: fork branch `270-runtime-cache` at 8d33945, the #270 commit only
(`c8901b7...8d33945`; stacked on `279-start-check-once` c8901b7, on
`274-start-check-newton` 6bef8fc, on upstream `dev` 3efc6f8). Worker notes,
`pr-draft.md` and `memory.R` from sandbox `claude/opal-0.2.2-maintenance`
c37733e. R 4.6.2, this container (4 cores, 15 GB), installed packages of
8d33945 and c8901b7 in separate libraries. Scripts and output:
`checks.R`, `where2.R`, `shared.R`, `suite.R` (session scratchpad, not kept);
the commands are summarised under each finding.

**Counts: 0 blocking, 3 should-fix, 4 nits, 3 design questions.**

## Blocking

None.

## Should-fix

### S1. An invalid `opal.runtime_cache_size` errors after the optimisation and discards the fit

`R/opal-cache.R:23-31`, `:49-54`; reached from `R/opal-lifecycle.R:138`.
**Verified.**

The option is validated only in `.opal_cache_evict()`, i.e. when a runtime is
stored; `.opal_cache_get()` does not read it. `opal_fit()` on a built object
gets its runtime from the cache (`opal_build()` -> `opal_rtmb()`, a hit), runs
the passes, and the first store is in `opal_attach_fit()`. So with the option
set to a bad value after the object was built, the error comes after the
optimisation, and the fit is lost.

Reproduced: `b <- opal_build(<quickstart>); options(opal.runtime_cache_size =
"8"); opal_fit(b, check = FALSE)` errors with the option message after one
completed `.opal_optimise_passes()` call (counted with `trace()`). For a
random-effect model that is ~45 s of optimisation thrown away; for a
case-study model, minutes. The error is also raised after `assign()`, so the
store has already happened (harmless, but the state is "over the limit").

Fix: validate in `.opal_cache_get()` too (or call `.opal_cache_limit()` at the
top of both helpers, before `assign()`), so the error comes at the first cache
access, before any optimisation. A test: set a bad option after `opal_build()`
and expect `opal_fit()` to error before the passes (e.g. with a
`local_mocked_bindings()` counter, or simply that the error is raised by
`opal_build(b)`).

### S2. Eviction re-runs the start check; with a limit of 0 it runs again after the optimisation (#279 item 1 comes back)

`R/opal-object.R:712-715` (`opal_build()` of a built object calls
`opal_rtmb(x)` only to warm the cache), `R/opal-object.R:762`,
`R/opal-lifecycle.R:120` (`opal_attach_fit()` -> `opal_build(x)`).
**Verified.**

`opal_build()` of an already built object calls `opal_rtmb(x)`; on a miss,
`.opal_obj_make_runtime()` rebuilds the runtime and runs the full #267 start
check (Laplace evaluation, gradient, Hessian tape) and the result is stored,
though `opal_fit()` then optimises on a separate `.opal_refit_runtime()`
runtime. Before #270 a miss happened only for objects not built in this
session (read from disk); now it happens for any object whose runtime was
evicted. Measured with the phased-estimation random-effect model (`rdev_y`
random) and a `trace()` counter on `.opal_runtime_start_check()`:

| Case | start checks | seconds |
| --- | --- | --- |
| first RE fit, limit 4 | 1 | 54.4 |
| first RE fit, limit 0 | 2 | 65.0 |
| refit of built RE object, runtime cached | 0 | 45.3 |
| same, after 4 other builds evicted it | 1 | 55.8 |

With limit 0 the second check's call stack is `opal_rtmb` <- `opal_build`
inside the attach step, i.e. after the passes: exactly what #279 removed ("a
check that fails at the attach step discards a finished optimisation"). On a
CPU with the #274 dropout, or an intermittent failure, the finished fit is
lost, and the "succeeded when retried" message can print twice per fit. With
the default limit the attach step is safe (nothing is stored between
`.opal_optimise()`'s `opal_build()` and the attach, so the attach is a hit),
and an evicted object's re-check happens in `opal_build()` before the passes,
which is not a surprising place; it costs one RE build (~10 s here) each time
an evicted object is fitted again (`opal_multistart()` / `opal_profile()` on an
older fit, a refit loop over more than 4 objects). The optimum was identical
either way (`identical()` on `opt$par` and `last_par_best`).

Fix (either):
* keep a session record of the identities whose start was checked (a
  character vector, never evicted; cleared by `opal_clear_cache()`), and in
  `opal_build()` of a built object skip the warm-up rebuild when the identity
  is in it: the check is then once per object per session, as #279 intended,
  whatever the limit; or
* at least let `opal_attach_fit()` (and `.opal_optimise()`, which has just
  called `opal_build()`) avoid the warm-up, and document that a limit of 0
  re-checks the start at each `opal_build()` / `opal_fit()` of a built
  object.

### S3. The PR's "same step times within run-to-run noise" is not supported by its own table

`pr-draft.md` ("with the same step times within run-to-run noise"),
`notes.md` ("Limits 4 and 8 give the same times, so the differences from
'before' are noise"). **Verified** (mechanism, S2); the attribution in
`memory.R`'s run is **plausible** (memory.R not re-run).

The notes' table has multistart 208 -> 236 / 221 s and refits 122 -> 138 /
136 s. Limits 4 and 8 agreeing does not show noise: at both limits
`fit_random` and `random` are evicted by the time of those steps (the
profile alone stores 6 runtimes), so both pay one rebuild: a stored-fit
rebuild in `opal_multistart()`'s `opal_build(fit_random)` and a start-checked
rebuild in the first `opal_fit(random)` of the refit loop, ~10-15 s each,
which matches the differences. The memory claim itself is supported: 4
runtimes of ~0.5 GB each is the ~2.0-2.3 GB plateau, 8 the ~2.7-3.6 GB one,
and dropping results freeing nothing before the change is the cache.

Fix: say in the PR text that using an evicted object again costs one rebuild
(about the build time; with random effects a start check), with these two
steps as the example; or fix S2's first option, which removes the start-check
part of it.

## Nits

* **N1. Lowering the limit takes effect only at the next store**
  (`R/opal-cache.R:56-61`; verified: limit 3 -> 1, then a `get`, still 3
  entries). A user who lowers the option to free memory keeps the runtimes
  until something is built. One doc sentence ("applies when the next runtime
  is stored; `opal_clear_cache()` frees them now") or evict in `get` too.
* **N2. The shared order across both caches is untested.** `cache_ids()` in
  `test-runtime-cache.R` reads only `.opal_obj_cache`. Verified by hand that it
  is right (limit 3; obj a, fit a, obj b, get obj a, fit c -> fit a dropped,
  order obj:b obj:a fit:c; a legacy `opal_fit(data =, obj =, opt =)` stores
  under `fit:` and `opal_fit_object()` rebuilds after a clear). A three-line
  test with the internal helpers would pin it.
* **N3. One runtime can take two slots.** `update_opal_fit()`
  (`R/opal-fit.R:1170`) stores the same runtime under the new `runtime_id`
  while the old id still holds it, and `opal_from_fit()` with a portable
  identity mismatch stores it in both caches. Memory is not doubled, but the
  effective limit drops and `opal_clear_cache()`'s count counts it twice.
  Plausible, legacy paths only; mention or ignore.
* **N4. Docs elsewhere still describe an unbounded session cache.**
  `opal_obj()` ("RTMB objectives are cached only within the current
  session", `R/opal-object.R:310`), `opal_build()`/`opal_rtmb()` (`fresh`:
  "instead of accessing the cache") and `opal_read(rebuild =)` ("Rebuild and
  cache") do not mention the limit or link `opal_clear_cache()`. A
  `@seealso [opal_clear_cache()]` on `opal_build` would do.

## Design questions (not blocking)

* **D1. A count, not a size.** A fixed-effect Opakapaka runtime (a few MB) and
  a random-effect one (~0.5 GB) count the same, so 4 is generous for one and
  the right order for the other. Fine for 0.2.2; worth a line in DESIGN §6/§8
  if larger random-effect models (albacore, regions) are coming.
* **D2. DESIGN §2.3 (usability):** the new option has a default, a
  descriptive name and a setup message, but no example. Add
  `options(opal.runtime_cache_size = 8)` (wrapped in `old <- options(...);
  options(old)`) to the `opal_clear_cache()` example.
* **D3. What the cache is for now.** Internally almost every consumer uses
  `opal_rtmb(x, fresh = TRUE)` (report, check, MCMC, residuals, validation,
  plots, reference points); the cache is read by `opal_build()`'s warm-up,
  `opal_profile()`'s `opal_rtmb(candidate)` (immediately after its build/fit,
  so always a hit), `.opal_jitter_centre()` and users' `opal_rtmb(x)`. Its
  main remaining job is "this object's start was checked in this session",
  which S2's checked-identity record would do without holding tapes.

## Checked and clean

* **No dangling references or in-flight eviction.** Eviction only removes the
  environment binding; a runtime held by a caller stays alive, and TMB tapes
  are finalised only when unreferenced. Every cache consumer traced
  (`opal_fit`/`.opal_optimise`, `opal_attach_fit`, `opal_profile`,
  `opal_multistart`/`opal_jitter`, phases (own tapes, `R/opal-phases.R`),
  `opal_mcmc` (fresh runtime; workers get `opal_globals()` functions, not
  cache entries), `opal_from_fit`, `opal_read`) either holds the runtime it
  uses or uses a fresh one. No parallel back end in `R/` (no future /
  parallel / mclapply); a forked worker would have its own copy anyway.
  With limit 1, `opal_profile()` (2 values), `opal_multistart()` (start + 2
  jitters), a phased fit with check, and `opal_attach_fit(check = TRUE)` all
  run; profile and multistart tables are `identical()` at limits 1 and `Inf`.
* **Rebuilt runtime is bit-identical for a stored fit.** RE fit, cached
  (optimiser) runtime versus the runtime rebuilt after `opal_clear_cache()`:
  `last.par.best` identical to the stored fit, `fn` and `gr` at the optimum
  identical (difference 0), report's `spawning_biomass_y` identical.
  Unfitted: rebuilt with the start check and compared with `build$objective`
  (tolerance 1e-6), as for a read object; where that can fail is S2.
* **One LRU order across both caches** (`obj:`/`fit:` prefixed keys), touched
  on get and put, evicted oldest first; identity after `opal_update()` is a
  new key (the old runtime ages out). See N2.
* **Option validation:** `-1`, `4.5`, `NA`, `NaN`, `"8"`, `TRUE`, length 2
  error; `0`, whole numbers, `Inf` accepted; `NULL` (unset) gives 4.
  `opal_clear_cache()` works with an invalid option set. Timing: S1.
* **Default 4 and common workflows.** The `benchmark.yaml` timing harness
  (`tests/testthat/helper-benchmark.R`) builds with `RTMB::MakeADFun()`
  directly and never touches the cache: timing-ab unaffected. Full test
  suite: 398 s on 8d33945 versus 415 s on c8901b7's library (same tree, same
  machine), so no repeated rebuilds there. Vignettes: only
  `phased-estimation.qmd:41` and `io-yft-ss3-comparison.qmd:447` call
  `opal_rtmb(x)` without `fresh`; at worst one rebuild each (a stored-fit
  rebuild for the latter, identical by the check above). Sandbox case
  studies call only `opal_rtmb(x, fresh = TRUE)` and build directly before
  fitting (npo-swo, epo-bet, swpo-alb, `ss3-fit-tools.R`); not run.
* **Tests.** `test-runtime-cache.R`: 15 passes on 8d33945; on c8901b7's
  library all three tests error (`opal_clear_cache()` missing). The first test
  distinguishes LRU from FIFO (the touch step) and the third checks limit 0 /
  invalid / `Inf`. No options leak (`options()` identical before and after the
  file, `withr::local_options`), cache left empty, no files or env vars. Full
  suite on 8d33945: 0 failures, 0 errors, 3 skips, 9208 passes (`NOT_CRAN=true`);
  on c8901b7's library the only errors are the 3 new tests.
* **Exports and docs.** `NAMESPACE` export, `man/opal_clear_cache.Rd` matches
  the roxygen block, `_pkgdown.yml` lists it in the assessment-workflow
  reference section next to `opal_io`; the example runs. `@seealso` instead
  of `@family` is reasonable for now (keeps 21 Rd files out of the diff).
* **Memory claim:** supported by the table (see S3); not re-run here.
