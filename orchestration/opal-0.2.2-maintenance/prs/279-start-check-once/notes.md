# #279 start check once per fit; jitter and read-time recovery: worker notes

Fork branch `279-start-check-once`, now 405e698 + 574dcf8 on `upstream/dev` 6e7878b (#274 merged as PR 283; earlier f7ad258 + c8901b7, e57a1d3 + ddd7bff, dae48ae + 119e33d), stacked on
`274-start-check-newton` 6bef8fc (both edit the start check's file); to be
rebased onto `upstream/dev` once #274 merges. Files: `R/opal-lifecycle.R`,
`R/opal-multistart.R`, `R/opal-object.R` (comment only), `R/opal-fit.R`,
`R/opal-io.R`, `tests/testthat/test-random-effect-validation.R`,
`tests/testthat/test-makeadfun-args-reserved.R`. Not touched:
`R/opal-config*.R`, CONFIG-SPEC, `NEWS.md` (entry in `pr-draft.md`), Rd
files (no roxygen change).

## Changes

1. **Start check once per fit.** `.opal_refit_runtime()` (the runtime
   `opal_fit()`'s object path optimises on and `opal_attach_fit()` attaches
   on) now builds a random-effect object's runtime with `check = FALSE` (tape
   the Hessian, evaluate nothing) whether or not the object is fitted. Both
   callers run `opal_build(x)` first, which checked the start (or found the
   checked runtime in the cache). Fixed-effect objects keep
   `opal_rtmb(x, fresh = TRUE)`: their check is one evaluation, and their
   runtime's `value.best`/`last.par.best` after the check are part of the
   #232 tests (kept as they were).
2. **Jitter centre.** `.opal_jitter_centre()` on a fitted object builds the
   unfitted copy's runtime with `check = FALSE`; only `$par` is read.
3. **Read-time recovery.** `.opal_check_makeadfun_args()` takes an optional
   `remedy` (a function of the offending names). `opal_read()` checks the
   saved object's `makeadfun_args` before `validate_opal_obj()`, with a remedy
   that names the route and an example with the actual entries:
   `y <- readRDS(file)$object; args <- y$makeadfun_args; args[["intern"]] <- NULL; x <- opal_obj(y$data, y$parameters, y$map, random = y$random, bounds = y$bounds, control = y$control, phases = y$phases, makeadfun_args = args)`.
   Elsewhere the message is unchanged.

## Start checks per call (`counts.R`, small random-effect fixture)

| Call | 6bef8fc (base) | f7ad258 |
| --- | --- | --- |
| `opal_fit()` of an unbuilt object | 3 | 1 |
| `opal_build()` then `opal_fit()` | 3 | 1 |
| `opal_build()`, `opal_update(phases)`, `opal_fit()` | 3 | 1 |
| `opal_profile()`, 2 values | 4 | 2 |
| `opal_jitter(fit, 2)` | 1 | 0 |

Fit objective identical (-1.1577418595864 on both).

Why the fits are identical: the check's evaluation left the runtime reset
to its construction state (#232), apart from TMB's Cholesky factor of the
Hessian pattern (`L.created.by.newton`), which is now made at the first
optimiser evaluation instead. Its symbolic analysis depends only on the
sparsity pattern, and each use updates its values. The tests compare the
fit objective and `last_par_best` with `identical()` against a fit whose
runtimes each ran the check.

## Tests

* `test-random-effect-validation.R`: a first fit runs the check once, a fit
  of a built object none (and equals one on checked runtimes, identical
  objective and `last_par_best`); a two-phase fit from an unbuilt object
  once; `opal_jitter()` around a fitted object with a start check that would
  fail (mocked) works and its centre equals the unfitted start.
* `test-makeadfun-args-reserved.R`: a file with `intern = TRUE` (written as
  a pre-#265 file would be) gives the recovery message; the route in the
  message rebuilds the object; elsewhere the message ends as before.
* All four new tests fail on 6bef8fc (installed in a separate library).

## Verification

On f7ad258 (R 4.6.2, installed package):

* Changed test files: `test-random-effect-validation.R` and
  `test-makeadfun-args-reserved.R`, 0 failures.
* Full suite (`test_dir`, `NOT_CRAN=true`): 0 failures, 0 errors, 3 skips,
  9187 passes.
* `R CMD build --no-build-vignettes --no-manual`, `R CMD check --no-manual
  --ignore-vignettes` (`_R_CHECK_FORCE_SUGGESTS_=false`): tests OK, 2 NOTEs,
  both already on `dev` (hidden `.renvignore`; `head`/`tail` without
  `utils::`).
* `phased-estimation.qmd` rendered with Quarto: `random` chunk 2168.93 /
  1863.91, sigma_R 0.3037869, identical to 6bef8fc.

## Open questions

* `opal_build()` on an already built object (`x$build` set) whose runtime is
  not cached (e.g. read in a new session) still runs the check once, through
  `opal_rtmb(x)`. That is the one check per fit.
* The read-time check runs before `validate_opal_obj()` on a list that
  passed the checksum; a non-list `makeadfun_args` falls through to
  `validate_opal_obj()`'s own error.

## Review round (review.md on claude/opal-0.2.2-maintenance-279-review, 815eda3)

Commit c8901b7 on f7ad258:

* S1: the `opal_read()` example also passes `model = y$configuration$model`
  and `metadata = y$provenance$metadata`. New test case: an unbuilt object
  configured by the bundled "baseline" model, with metadata, saved with
  `intern = TRUE`; the message's example code is extracted and evaluated
  verbatim; the result keeps model and metadata and builds.
* N1: the read test's file is resealed (`.opal_obj_identity()`), as
  `opal_save()` would have written it.
* N2: comment only (the jitter centre still tapes the random-effect Hessian;
  avoiding it would need another runtime mode). No follow-up proposed: the
  taping is the same one the fit itself needs next.
* N3: `.opal_refit_runtime()`'s comment states the precondition (called
  after `opal_build(x)`).

Verification on c8901b7: `test-makeadfun-args-reserved.R` and
`test-random-effect-validation.R` pass. The #270 branch is restacked on
c8901b7.

## Rebase onto dev 6e7878b (#274 merged)

`git rebase --onto upstream/dev e7749a2`, no conflicts: 405e698 + 574dcf8.
Full suite 0 failures, 0 errors, 3 skips, 9412 passes (dev now has PR 282's
verbs); R CMD check tests OK, the 2 NOTEs already on `dev`. Pushed with
lease (was 119e33d).

## Copilot comment 4921638896 on PR 286 (abbreviated names in the recovery)

Reproduced on 574dcf8 (`repro-copilot-4921638896.R`). A file whose
`makeadfun_args` is `list(intern = TRUE, int = NULL)` is rejected for `intern`.
Here `int` resolves to `integrate` only while `intern` is present. The
message's example drops `args[["intern"]]`, and `opal_obj()` then fails with
"`makeadfun_args` has an ambiguous name `int` (it matches integrate,
intern)". So the comment is valid.

Commit 3f1fc4a on 574dcf8, on fork branch `tmp-279-copilot-fixes` only
(`279-start-check-once` stays at 574dcf8):

* `.opal_check_makeadfun_args()` passes the remedy the supplied names, the
  resolved (full) names and the positions of the unsupported entries.
* When any name was abbreviated, `opal_read()`'s example first renames the
  entries to their full names (`names(args) <- c("intern", "integrate");`)
  and then drops the unsupported ones by full name.
* Test: the combination above; the message contains the rename, and its
  example, run verbatim, gives `makeadfun_args = list(integrate = NULL)` and
  builds. This test fails on 574dcf8.

Verification on 3f1fc4a: `test-makeadfun-args-reserved.R` passes, and the
reproduction recovers.

Review of 3f1fc4a (review-copilot-fix.md on claude/opal-0.2.2-maintenance-279-review3, 90a3e1c): commit 86fafbb, on `tmp-279-copilot-fixes` only (two commits on 574dcf8).

* S1: an entry that matched no `MakeADFun()` formal (it went to `...` and was
  inert) but is a prefix of a dropped formal is dropped too: `inter` beside
  `intern = TRUE`, `integ` beside `integrate`, `AD` beside `ADreport`.
* N1: names are quoted with `encodeString()`.
* N2: the rename line appears only when entries remain after the drops.
* Test: the example runs verbatim for `intern`/`inter` (TRUE and FALSE),
  `integrate`/`integ`, `ADreport`/`AD`, a name containing a double quote,
  and `ADr` alone (no rename line). It fails on 3f1fc4a; on 86fafbb
  `test-makeadfun-args-reserved.R` passes.

`279-start-check-once` was fast-forwarded to 86fafbb after the clean
re-review (review-copilot-fix-2.md on claude/opal-0.2.2-maintenance-279-review4).

### Reply text for Copilot comment 4921638896

```
Thanks, confirmed and fixed. With `intern = TRUE` and `int = NULL` saved together, the recovery example dropped `intern`, and `int` became ambiguous in `opal_obj()`.

* 3f1fc4a: `.opal_check_makeadfun_args()` passes the resolved (full) names to the remedy, and the example renames the entries to their full names before dropping the unsupported ones (`names(args) <- c("intern", "integrate"); args[["intern"]] <- NULL`).
* 86fafbb: the mirror case. An entry that matched no argument but is a prefix of a dropped one (`inter` beside `intern`, `integ` beside `integrate`, `AD` beside `ADreport`) would match it once it is dropped, so it is dropped too. Names are quoted with `encodeString()`, and the rename line appears only when entries remain.

The test runs the example from the message verbatim for each of these combinations.

---
_Generated by [Claude Code](https://claude.ai/code)_
```
