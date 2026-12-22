# Final pre-PR review: `270-runtime-cache` (#270)

Reviewed: fork branch `270-runtime-cache` at e65534a (5fa9f4b + e65534a),
base upstream `dev` 11d5520 (`upstream/dev...e65534a`, 12 files). Second
review; the first is `review.md` on `claude/opal-milestone-1-orchestrator`
(at 8d33945). Worker notes, `pr-draft.md` and `memory.R` from
`claude/opal-0.2.2-maintenance` 07e7028. R 4.6.2, this container (4 cores,
15 GB). Installed libraries: e65534a, 5fa9f4b, dev 11d5520, and four
variants of e65534a (three with one review fix reverted, one experiment, see
below). Scripts were in the session scratchpad (not kept); commands are
summarised under each item.

**Counts: 0 blocking, 1 should-fix, 2 nits, 2 design questions.**

## First-review findings

| Finding | Status at e65534a |
| --- | --- |
| S1 invalid option errors after the optimisation | Fixed: `.opal_cache_limit()` in `opal_build()` and in both helpers. Test fails with the `opal_build()` call removed (verified). |
| S2 eviction re-runs the start check | Fixed: `.opal_cache_state$checked`. Test fails (5 expectations) with the record disabled (verified). Counts 1 / 0 / 0 at limits 0, 1, 4. |
| S3 "noise" claim | Fixed: notes and PR text now state the rebuild cost (+16 s multistart, +7 to +10 s profile and refits). See N1 for the cause of the +16 s. |
| N1 lowered limit applies only at the next store | Fixed: `.opal_cache_get()` evicts. Test fails with that removed (verified). |
| N2 shared order untested | Fixed: test pins it (passes on 5fa9f4b too, as stated). |
| N3 one runtime in two slots | Commented as "legacy `opal_fit` paths only". **Not only legacy paths: every `opal_fit()` does this. See SF1.** |
| N4 docs describe an unbounded cache | Fixed: `opal_obj()`, `opal_build()`/`opal_rtmb()`, `opal_read()`. |
| D1 count, not size | Deferred by the orchestrator to the end-of-wave DESIGN proposals (notes). Still applies (D1 below). |
| D2 example for the option | Fixed in `opal_clear_cache()`'s example. |
| D3 what the cache is for | Not taken up. Not blocking. N1 below is the part of it that costs time. |

## Blocking

None.

## Should-fix

### SF1. Every fit stores its runtime twice: a limit of 4 keeps 2 or 3 runtimes

`R/opal-lifecycle.R:124-126` (`opal_attach_fit()` calls the legacy
constructor `opal_fit(data =, obj =, opt =)`), `R/opal-fit.R:781`
(`.opal_cache_runtime_object(out, obj)`), `R/opal-lifecycle.R:138`;
comment at `R/opal-cache.R:15-17`. **Verified.**

`opal_attach_fit()`, which every `opal_fit()` on an `opal_obj` reaches
through `.opal_optimise_attach()`, builds `captured` with the legacy
constructor to reuse its checks. That constructor ends with
`.opal_cache_runtime_object()`, which stores the runtime under
`fit:<runtime_id>`. `captured` is then discarded, so nothing reads that
entry. The same runtime is stored again under the fitted object's `obj:` id
two lines later.

Reproduced on the quickstart model (fresh session, default limit):
`opal_build()` gives order `obj:<built>`. One `opal_fit(b, check = FALSE)`
adds `fit:opal-fit-4b6b…` and `obj:2b92…`, and `identical()` on the two
entries is `TRUE`. A second `opal_fit(b)` adds another `fit:` key (the
legacy id includes the provenance timestamp), while the `obj:` key is
unchanged. So refits of the same object pile up dead entries, and those
entries push live ones out.

Consequences:

* Under the default of 4, the main path keeps 2 or 3 distinct runtimes, not
  the 4 the docs and NEWS describe. In the worker's `memory.R` session, 4
  slots sit at about 2.2 GB because they hold about 3 distinct random-effect
  runtimes (table below).
* `opal_clear_cache()` returns the number of slots, and counts each fit
  twice.
* The new comment in `R/opal-cache.R` ("only … on the legacy opal_fit
  paths") is wrong, so the documentation is not factual (DESIGN §6.12).

Experiment (variant F: e65534a plus four lines in `opal_attach_fit()` that
remove `captured`'s entry and its order key) with the worker's `memory.R`,
default limit 4:

| Step | e65534a: RSS MB / slots | F (no dead entry): RSS MB / slots |
| --- | --- | --- |
| fixed fit | 426 / 3 | 426 / 2 |
| RE build | 1022 / 4 | 1022 / 3 |
| RE fit | 1534 / 4 | 1545 / 4 |
| RE phased fit | 1495 / 4 | 2042 / 4 |
| RE profile x3 | 2218 / 4 | 2862 / 4 |
| RE multistart x3 | 2036 / 4 | 2651 / 4 |
| RE refits x3 | 2024 / 4 | 2101 / 3 |
| clear caches | 587 / 0 | 664 / 0 |

(Step times are not comparable: the e65534a run overlapped the full test
suite and the F run overlapped R CMD check.)

Fix: do not cache in the legacy constructor when `opal_attach_fit()` calls
it. Options: an internal argument, a non-exported constructor core that both
use, or removing the key right after, as in F. Correct the comment and the
`@return` of `opal_clear_cache()`. Test: on a cleared cache,
`opal_fit(opal_build(x))` leaves exactly two keys, the built one and the
fitted one, and `.opal_fit_runtime_cache` stays empty. The fix raises the
footprint at "4" from about 2.2 GB to about 2.9 GB in this session, so it
bears on the default. See "Default limit" below.

## Nits

* **N1. An evicted fit is rebuilt only to warm the cache, and the
  optimisation does not use that runtime.** `R/opal-object.R:733`:
  `opal_build()` of a built object calls `opal_rtmb(x)` unless the identity
  is in `checked`. Fitted identities are never recorded there. So
  `opal_fit(fit, start = …)`, `opal_multistart()`, `opal_mcmc()` and
  `opal_attach_mcmc()` on a fit whose runtime was evicted rebuild it,
  including the stored-fit Laplace evaluation and comparison, and then
  optimise on `.opal_refit_runtime()`'s own runtime. Verified with
  `trace(.opal_obj_make_runtime)` on the test helper's random-effect object.
  A refit with the fit's runtime cached makes 2 runtimes. After
  `opal_clear_cache()` it makes 3, and the third is a fitted rebuild that is
  never used for the optimisation. This is the PR's "+16 s in the
  multistart". Suggestion (now or as a follow-up): record a fitted identity
  as checked once it has been attached or rebuilt and verified in this
  session, and let `opal_build()` skip the warm-up for it, as it already
  does for unfitted objects. The cost then remains only for explicit
  `opal_rtmb(fit)` calls.
* **N2. "A start checked by opal_build() is not checked again in the same
  session, even after its runtime was dropped"** (`opal_clear_cache()`
  details; similar in the PR text). That holds for `opal_build()`, and for
  `opal_rtmb()` on random-effect objects. For fixed-effect objects,
  `opal_rtmb()` after eviction runs the fixed-effect start check again
  (`recheck` is `TRUE` when `.opal_obj_has_random()` is `FALSE`,
  `R/opal-object.R:787`). That check is one evaluation and is harmless, but
  the sentence overstates it. Found by reading the code; nothing to
  reproduce. Suggested wording: "opal_build() does not check a start again
  …".

## Design questions (not blocking)

* **D1 (from the first review, still open). A count, not a size.** Measured
  per runtime (RSS after `gc()`, e65534a): Opakapaka fixed effects about
  30 MB, `io_yft_age_sf_fit.rds` rebuilt about 105 MB (fixed effects,
  19.6 s), Opakapaka with `rdev_y` random about 530-580 MB. The spread is
  20-fold already. Multi-region or two-sex random-effect models (albacore,
  swordfish, DESIGN §3) will be larger. A byte budget, or a count that
  counts random-effect runtimes only, would track memory better. This
  belongs with the DESIGN proposals.
* **D2. "Once per object per session" is now a behaviour.** The start check
  is now tied to a session-global record that `opal_clear_cache()` resets
  and that forked workers do not report back to the parent. That is
  reasonable, but it is now a guarantee of #279 + #270 that other code
  (milestone 1's #243 touches `R/opal-object.R`) has to keep. Consider a
  line in DESIGN §6 or in the `opal_build()` comment block saying who may
  rely on it.

## Default limit of 4 (evidence; the project lead decides)

* **Memory per runtime**: see D1. With fixed-effect models even `Inf` is
  small (tens to about 100 MB each). The limit matters only for
  random-effect models: about 0.55 GB each for Opakapaka.
* **What workflows need** (the number of distinct runtimes that avoids
  rebuilds):
  * a fit adds 1 runtime (plus SF1's dead slot);
  * `opal_build()` adds 1;
  * `opal_multistart()` touches the base fit at each start (its
    `opal_build()` in `.opal_optimise()`) and adds 1 per start, so it needs
    2;
  * `opal_profile()` adds 2 per value (built and fitted candidate) and does
    not reuse the base inside the loop, so it needs 2;
  * the phased fit adds 1;
  * the refit loop of one built object needs 1 for the built object.
  * Four distinct runtimes therefore cover each of these loops, plus one
    object the user returns to. Three is the minimum before multistart and
    profile start rebuilding inside the loop.
* **Measured** (`memory.R`, random-effect session): at e65534a the peak is
  2.22 GB (the worker reported 2.28 GB; reproduced). Drop results and clear
  caches brings it back to 0.59 GB, so memory is released. With SF1 fixed, 4
  distinct runtimes peak at 2.86 GB. Before #270 the peak was 8.4 GB. CI
  runners have 16 GB.
* **View**: keep 4, counted as distinct runtimes once SF1 is fixed. It
  covers multistart and profile without in-loop rebuilds and stays below
  3 GB for an Opakapaka-sized random-effect model. If the project lead
  prefers today's ~2.2 GB footprint, 3 after SF1 is the equivalent, at the
  cost of a rebuild whenever a user returns to an older object during a
  profile. A larger default buys little: the remaining time cost is N1's
  warm-up, which a larger limit only postpones.

## Checked and clean

* **#279 interaction.** `.opal_refit_runtime()`'s precondition ("called
  after `opal_build(x)`, which checked the start") still holds after
  eviction. The `checked` record means `opal_build()` has checked this
  identity in this session. The fixed-effect path still checks on each
  fresh runtime (one evaluation). The test counts (1 / 0 / 0 at limits 0, 1,
  4, and 1 after `opal_clear_cache()`) pass at e65534a. With the record
  disabled, 5 expectations fail.
* **#274 interaction.** `.opal_blas_faulty()` and the advice are only on the
  start-check error path, which the cache does not change. The retry's
  `gc()` now also frees evicted runtimes, which helps. No cache state is
  read there.
* **`opal_rtmb()` with `check = FALSE` for a checked random-effect
  identity.** The layout check still runs before the `check` branch. The
  runtime is newly constructed, so the #232 state matches a reset one.
  `.opal_obj_has_random()` handles fully mapped random blocks (fixed-effect
  runtime, normal check). Zero-length blocks fall to `check = FALSE`, and
  `.opal_runtime_tape_hessian_checked()` returns early: the only effect is
  skipping a check that already passed.
* **MCMC.** `opal_globals()` (`R/model.R:36`) is a list of model functions
  and touches no cache. `opal_mcmc()` and `opal_attach_mcmc()` use
  `opal_build()` (validates the option, warms the cache) and then
  `opal_rtmb(x, fresh = TRUE)`. Sampler workers receive `obj` and the
  globals, not cache entries.
* **Saved fits / `opal_read()`.** Nothing from the cache is serialised.
  `opal_read(rebuild = TRUE)` calls `opal_build()`, which verifies a fitted
  object against the stored fit on a miss. `opal_from_fit()` stores through
  `.opal_cache_put()`. Stored-fit verification on a rebuilt runtime is the
  same code every `opal_rtmb(x, fresh = TRUE)` on a fit already runs
  (report, check, residuals), so eviction adds no new failure mode. The
  contract and checksums are untouched.
* **Multistart, profile, parallel.** Traced `opal_multistart()` (base touched
  at each start), `opal_profile()` (`opal_rtmb(candidate)` straight after
  its build or fit, so a hit at limit ≥ 1 and a verified rebuild at 0), and
  `.opal_jitter_centre()`. There is no parallel back end in `R/`. A
  user-forked worker gets copies of the cache and the `checked` record, and
  the parent then re-checks at most once.
* **A runtime in use is never invalidated.** Eviction only removes the
  binding. A runtime still referenced stays alive, and its tapes are
  finalised once it is unreferenced. Two calls of `opal_rtmb(x)` can now
  return different objects if eviction happens in between. The docs already
  call the runtime transient.
* **Tests.**
  * All 7 tests error on dev 11d5520 (`opal_clear_cache()` missing).
  * On 5fa9f4b, the three tests for the review fixes fail (1, 5 and 1
    expectations).
  * With single fixes reverted on e65534a, the S1 test fails without
    `opal_build()`'s limit call, the S2 test without the record (5), and
    the N1 test without eviction in `get` (1).
  * No leaks: `withr::local_options()`, `local_mocked_bindings()` scoped to
    the helper, the cache and `checked` cleared on exit, no files or
    environment variables. No weakened assertions; no snapshots touched.
* **Full suite** (e65534a, `NOT_CRAN=true`, `test_dir`): 0 failures,
  0 errors, 3 skips, 10384 passing expectations, 569 s (alongside the memory
  run). The worker reported 10349; I counted `nb - failed`, so the counting
  method may differ, and there are no failures either way.
* **R CMD check** (`--no-manual --ignore-vignettes`,
  `_R_CHECK_FORCE_SUGGESTS_=false`): examples OK, tests OK, 2 NOTEs. One is
  the hidden `.git` file of my worktree build. The other is `head`/`tail`
  without visible bindings in `.opal_composition_*`, which is already on
  `dev`. Neither comes from the diff.
* **Docs.** roxygen2 8.1.1 regenerates nothing (Rd and NAMESPACE in sync).
  `_pkgdown.yml` lists `opal_clear_cache` in the workflow section. The
  example runs.
* **Downstream callers.** Vignettes: only `phased-estimation.qmd:41` and
  `io-yft-ss3-comparison.qmd:447` call `opal_rtmb(x)` without `fresh`, at
  worst one rebuild each. Sandbox case studies: none (all `fresh = TRUE`).
  The `timing-ab` harness builds with `RTMB::MakeADFun()` and does not touch
  the cache (first review; unchanged).
* **NEWS and PR claims.**
  * Limit, LRU, `0`/`Inf`, and validation before any optimisation: match the
    code. The legacy `opal_fit(data =, obj =, opt =)` path stores after no
    optimisation.
  * "A first fit checks the start once and a refit none, at any limit":
    matches (test).
  * "Peaks at 2.3 GB": reproduced (2.22 GB).
  * "keeps at most 4 RTMB runtimes": true of slots, not of distinct
    runtimes (SF1).
  * "+16 s in the multistart": consistent with N1.
  * "a stored fit's runtime is rebuilt and checked against the fit":
    matches.
