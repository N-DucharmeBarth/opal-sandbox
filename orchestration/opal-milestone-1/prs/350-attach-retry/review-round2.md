# #350 attach retry: round-2 review (2026-12-19)

Branch `350-attach-retry` (fork) at 45e327ea, base upstream `dev` b69f483b.
Diff: `R/opal-lifecycle.R` (`.opal_attach_fit(random_start = )`, wiring in
`.opal_optimise_attach()`), `R/opal-fit.R` (docs), two Rd files,
`tests/testthat/test-attach-random-start.R`. Read in full; R 4.6.2 with the
branch installed; reproductions in the session scratchpad (scripts listed at
the end). This review was written before reading `review.md`.

Counts (after comparing with `review.md`, see the last section): 0 blocking,
2 should-fix, 4 nits, 1 new design question (plus 1 repeat, not counted).

## Blocking

None.

## Should-fix

### S1. The retry also covers building the runtime, so a memory failure is retried for no reason and reported as an RE-start failure (plausible)

`R/opal-lifecycle.R:159-188`. The `tryCatch()` wraps all of `attach_runtime()`,
including `.opal_refit_runtime(x)` (line 160). For a random-effect object that
calls `.opal_obj_make_runtime(check = FALSE)`, which tapes the random-effect
Hessian through `.opal_runtime_tape_hessian_checked()` (`R/opal-object.R:749`).
That function already does a gc and one retry, then stops with
`.opal_stop_hessian()` ("... usually a lack of memory ...").

Failing input: a large random-effect fit where taping the final attach's
Hessian runs out of memory (the io-yft scale; the start check's own comments
describe this failure). What happens:
1. The first attempt tapes, gcs, tapes again and fails.
2. `.opal_attach_fit()` prints "The final attach from the configured random
   effects failed: Taping the Hessian ... lack of memory ... Retrying from the
   fitted random effects.", which is wrong: the start of the random effects
   plays no part in taping.
3. The retry builds a whole new runtime (io-yft: about 57 s before it reaches
   the failure, per the PR text) and tapes twice more. No `gc()` runs before
   it, unlike the start check (`R/opal-object.R:567`). The runtime from the
   failed attempt is unreferenced, but its tapes are not freed until a gc.
4. It stops with "The final attach failed from the configured random effects
   (Taping ... lack of memory ...) and again from the fitted random effects:
   Taping ...". The advice is now nested inside a sentence that blames the
   random-effect start.

On dev the same failure gives `.opal_stop_hessian()`'s message unchanged.

Not reproduced: I could not create a memory failure here. Read from the code.

Fix: split `attach_runtime()` into a build step (`.opal_refit_runtime(x)`
and setting the start) and an attach step (the `opal_fit(obj = )` call), and
wrap only the attach step. Construction errors then propagate unchanged, as on
dev. Call `gc()` before the second build, as the start check does. The PR text says "Any error of the
first attempt is retried". That is fine for evaluation errors, but a
construction error is not a failed attach from the configured random effects.

### S2. Nothing reads the new `diagnostics$optimisation$attach` record, and `opal_multistart()` loses it (verified)

The record is written (`R/opal-lifecycle.R:193`) and survives
`opal_save()`/`opal_read()` (verified). Nothing displays it, though:
- `opal_compare(plain = plain, retried = retried, what = "diagnostics")`: on
  `small_opal_object(TRUE)`, with the first attach failed by a mock, the two
  rows are identical in every column. `.opal_diagnostic_columns()`
  (`R/opal-compare.R:64-91`) has no column for it.
- `opal_multistart()`: `.opal_multistart_one()` (`R/opal-multistart.R:337-347`)
  captures warnings into the table's `warnings` column, but the retry is a
  plain `message()`. With the default `keep = "best"` only the best fit is
  returned (`:319`), so for every other start there is no trace that its
  attach needed the retry. The message also prints once per start at
  `verbose = 0`. The PR text says the record "also covers each fit of
  `opal_multistart()`"; that is true only of the fits that are kept.
- `summary()`/`print()` and `opal_check()` do not mention it either.

This matters because a retried fit behaves differently from a plain one: its
`last_par_best` depends on the optimisation path, and it may not re-attach
with `opal_attach_fit()` (as documented). A user comparing fits or reading a
multi-start table cannot see which fits are affected.

Fix:
1. Add an `attach_retried` column (logical; `FALSE` when an optimisation
   record exists without `attach`, `NA` when there is no record) to
   `.opal_diagnostic_columns()`.
2. Raise the message as a classed condition, e.g.
   `.opal_inform("fit_attach_retry", ...)` (`R/conditions.R:20`).
   `.opal_multistart_one()` can then record it next to `warnings`, for
   example as a `notes` entry or an `attach_retried` column, before the fit is
   dropped.
3. Optionally add one line to `print.opal_obj`'s fit section.

## Nits

### N1 (was S3 before reading `review.md`). Every test of the retry uses a mock; the claimed `opal_read()` behaviour has no test (verified)

All three tests replace `opal_fit` with a mock. The PR text claims that a
retried fit "may not re-attach ... with the public `opal_attach_fit()`" and
that "`opal_read()` rebuilds it from the stored modes". No test runs a fit
whose fresh-start attach genuinely fails.

A real trigger: the opakapaka random-effect object of test 1
(`opaka_inputs()`, `rdev_y` random, `log_sigma_r` estimated) with
`makeadfun_args = list(inner.control = list(maxit = 2L))` (also 3 and 5).
`opal_fit()` optimises normally, because each inner solve starts warm from
the previous one. The fresh-start attach then fails with "`obj` does not
reproduce `opt$objective` at `opt$par`.", the retry succeeds, and the record
holds that error. On this object:
- `opal_save()` + `opal_read(rebuild = TRUE)` succeeds.
- A refit of the retried fit retries again and succeeds.
- The objective agrees with the default-`maxit` fit to 2e-9.

All verified (`repro2.R`, `repro5.R`). With `maxit = 1` the start check fails
instead. On `small_opal_object(TRUE)` no `maxit` triggers the retry.

The opakapaka fit takes about 62 s, too slow for the default tier. Either:
- add it under `skip_on_cran()` as the one non-mocked test (the fit, the
  record, `opal_read(rebuild = TRUE)`, and `opal_attach_fit()` erroring on the
  retried fit), or
- put it in the PR text as a measured result next to io-yft.

Either way it also shows the trigger seen in practice besides io-yft's NaN:
the error is "does not reproduce", not a non-finite objective (see N2, D1).

Downgraded: `review.md` S3 found the same trigger (13.R, about 70 s) and
chose the fast mocked test on purpose. What is still uncovered is the
`opal_read(rebuild = TRUE)` and `opal_attach_fit()`-errors behaviour of a
genuinely retried fit; the earlier review verified it by hand (11.R). A
`skip_on_cran()` test, or nothing, is a judgement call.

Other nits:
- N2. Docs (`R/opal-fit.R:493`, the comment at `R/opal-lifecycle.R:144-152`,
  NEWS line) say only that the attach "errors" or that "the inner
  optimisation fails". In the reproduction the first attempt fails with a
  finite objective that differs from the optimised one ("does not
  reproduce"). Say "errors (a non-finite objective, or one that differs from
  the optimised objective)", so a user who sees the "does not reproduce"
  error in the record understands it.
- N3. Warnings raised by the first attempt (the legacy constructor's) are
  raised again by the retry, so a retried fit can show each warning twice.
  Harmless; muffle the first attempt's warnings when the retry succeeds, or
  leave as is.
- N4. On a successful retry the first error is recorded and also printed in
  the message. With the BLAS note appended (`R/opal-fit.R:689`), both are
  several lines long. Consider recording the first line only, or leave as is.

## Design questions (never blocking)

- D1. Accepting a finite, non-reproducing first attempt. Retrying after
  "does not reproduce" means: the Laplace objective at θ* from the configured
  random effects differs from the optimised one, and opal keeps the
  optimised one. In the `maxit` reproduction the fresh start's value was
  wrong (the inner solve was cut short), so keeping the optimised value is
  right. With genuinely multimodal inner problems, though, the fresh start
  could find a lower inner optimum, and the retry would silently keep the
  higher, path-dependent one. Should a finite-but-different first attempt
  stay a retry but be raised as a warning? That would put it in
  `opal_multistart()`'s `warnings` column and `opal_check()`'s view, rather
  than a message, keeping the plain message for the non-finite case. (§2
  invariants: a fit's result should not depend on hidden state.)
- D2 (repeat of `review.md` Q2; not counted). Cost. The retry rebuilds and re-tapes a whole runtime (io-yft: about
  57 s extra). The optimised runtime is still alive in `.opal_optimise()`,
  and the retry needs exactly its state (the modes). Could the attach be
  verified on that runtime with `value.best <- Inf` and the modes as inner
  start, instead of a new build? The answer would be the same, and the
  #261 guarantee is unaffected because the first attempt still uses a fresh
  runtime. Worth considering for stage 1b (#351) when the attach is
  revisited.

## Checked and found clean

- #261 independence. `test-random-effect-validation.R` passes, including "a
  refit optimises and attaches independently of the earlier fit (#261)". A
  successful attach never touches `random_start` (test 2, `expect_identical`
  on `last_par_best`). A refit of a retried fit (mock) gives `last_par_best`
  identical to a refit of the plain fit, and no `attach` record. The
  retried fit's `last_par_best` differs from the plain fit's by 1.76e-9 and
  `fit$opt` is identical, as the PR text says. `random_start` comes from the
  current optimisation's runtime (built unfitted by `.opal_refit_runtime()`),
  so it never depends on an earlier fit.
- Paths that end in an attach:
  - `opal_fit()` object path, including phases: earlier phases run on their
    own fixed-effect tapes, and the last phase runs on `object`, whose
    `last.par.best` supplies the modes.
  - `opal_multistart()` and `opal_profile()`: both go through `opal_fit()`.
    `opal_profile()`'s no-free-parameter branch uses the public
    `opal_attach_fit()`, which has no optimisation and so no modes; correct.
  - `opal_attach_fit()`: public, unchanged, never retries; test 1 checks
    this.
  - `opal_update()`: keeps or clears the fit as on dev; nothing reattaches.
  - `opal_from_fit()` / legacy `opal_read()`: no attach through this code.
  - MCMC set-up (`opal-mcmc.R:27,103`), `opal_osa()`, simulate and report
    (`opal-residuals.R:256,324`), `sdreport` (`opal-estimates.R:57`) and
    reference points: all use `opal_rtmb(x, fresh = TRUE)`, the stored-fit
    branch. It rebuilds from `x$fit$parameters` (`parList` at the retried
    modes), so it starts the inner solve from the stored modes, not the
    configured ones.
  - `opal_read(rebuild = TRUE)` of a retried fit: verified with the mock and
    with the genuine `maxit` trigger.
- Simulation and OSA invariant. Unchanged code paths (above). `opal_osa()`
  on the small random-effect fit after save and read: ok. Random-effect
  simulation on opakapaka is broken on dev (draft 35) and was not counted.
- The record. Portable (logical and character). It is added after
  `.opal_obj_portable(diagnostics)`, but only base types go in. It is sealed
  in the payload checksum and is not part of the fit identity. Public
  callers who pass their own `diagnostics$optimisation$attach` keep it.
  `opal_phase_records()` and `opal_compare(what = "fit")` are unaffected.
- Error classes. No classed (`opal_*`) error is reachable inside the
  wrapped call:
  - `opal_bounds_layout` is raised at build, before the attach.
  - Model-evaluation aborts inside a Laplace solve are turned into NaN by TMB.
  - The double failure is a plain `simpleError`; known and accepted.
  - Interrupts are not caught.
- Tests. The new file has no skips and runs in a plain local run (19
  expectations pass). `small_opal_object()` and `opaka_inputs()` have no skip
  conditions. Test 3 fails without the wiring (per the PR text; consistent
  with the code). Test 2 would fail if the start were always applied.
- Docs. `opal_fit()` and `opal_attach_fit()` Rd match the roxygen. No NEWS
  file change; NEWS is in `pr-draft.md`, per the brief.

Reproduction scripts (session scratchpad, not committed): `repro1.R` (mocked
retry through `opal_fit()`, save and read, `opal_compare()`, refit),
`repro2.R` and `repro5.R` (opakapaka with `inner.control$maxit`), `repro4.R`
(the small model with `maxit`: no retry; OSA after read).

## Relation to the earlier review (`review.md` and its fix check, read after writing the above)

| Round 2 | Earlier | Status |
| --- | --- | --- |
| S1 build errors (Hessian taping, memory) retried and blamed on the RE start; no gc before the retry | N3 "any error is retried" (layout, bounds, BLAS), answered with a comment and PR text | **new**: the taping case is the one realistic deterministic failure on large models, and the gc point is new |
| S2 nothing reads the record; `opal_multistart()` loses it | S1 asked for the record and noted multistart does not record the retry; the fix added the record only, and the fix check confirmed `opal_compare()` *accepts* the fit | **partly new**: `opal_compare()` does not *show* it (verified identical rows); the multistart gap from S1 remains open |
| N1 genuine trigger test | S3 (same `maxit` trigger; mock chosen) | repeat, downgraded to nit |
| N2 docs: "does not reproduce" is a trigger | N3 comment fix ("errors (the inner optimisation fails ..., say)") | new, minor |
| N3 warnings raised twice, N4 long record text | none | new |
| `stopifnot()` length check inside the retry | N4, answered (internal only) | dropped as a repeat |
| D1 finite, non-reproducing first attempt accepted silently | none | new |
| D2 reuse the optimised runtime | Q2 | repeat |

## Fix check (2026-12-19): fork `tmp-350-round2` at `afe74f64` (one commit on `45e327ea`)

**Verdict: ready.** S1, S2, N2 and N4 are fixed. One test tightening is
recommended but not blocking (F1).

| Finding | Fix | Check |
| --- | --- | --- |
| S1 build inside the retry | `build_runtime()` / `attach_runtime()` split. The first build runs outside the `tryCatch()`. In the handler: `first <<- NULL`, `gc()`, then the second build. The double-failure error now says "(the second attach evaluation)" | New test: a `.opal_refit_runtime()` error propagates unchanged and the runtime is built once. Mutation M1 (build retried) caught. A build error in the *second* build propagates raw after the retry message; acceptable. M2 (`gc()` removed) survives; that is not testable and is fine |
| S2 compare | `attach_retried` column: `NA` without a record, else `isTRUE(o$attach$retried)`; documented | New test `c(FALSE, TRUE)`; the existing `expect_named()` test is extended, not weakened. M4 caught |
| S2 multistart | `.opal_inform("fit_attach_retry", ...)`; `.opal_multistart_one()` catches the class, records `retried` (also for starts that error), muffles the message. `attach_retried` column, in `.opal_multistart_core_columns` (reserved for `summarise()`) and in the docs | New test (kept and dropped starts, `expect_silent`). M5 (record FALSE) and M7 (no muffle) caught. Real path (mocked legacy attach, jitter starts, `keep = "best"`): every row `TRUE`, 0 messages printed (`fix1.R`) |
| Reserved names | `attach_retried` added to the list and to the `summarise` docs | The existing clash tests are unchanged and pass. A user `summarise()` column named `attach_retried` now errors; nobody can depend on it yet |
| N2 docs | `opal_fit()` roxygen and the internal comment name both triggers | Read; Rd regenerated |
| N4 record | first line of the first error only | Real path: "first attach fails (mock)\nsecond line" is stored as its first line. M6 (full text) survives: no test has a multi-line error |

### F1 (should-fix, test only; not blocking). The class of the retry message is not asserted on the real path

Mutation M3 replaces `.opal_inform("fit_attach_retry", message_text)` with
`message(message_text)`. All of `attach-random-start`, `multistart` and
`opal-compare` still pass (290 expectations). The multistart test mocks
`opal_fit()` and raises the classed condition itself. The real-path tests
match only the text or suppress the message. Under that mutation, a real
`opal_multistart()` would report `attach_retried = FALSE` for every start
and print the message once per start.

Fix (one line): in "opal_fit() retries a failed final attach ..."
(`test-attach-random-start.R`), add `class = "opal_fit_attach_retry"` to
the `expect_message()`.

Optional, nit: one mocked error with a second line would cover N4 (M6).

Nit: the class `opal_fit_attach_retry` is not named in any Rd. Mention it
in `opal_fit()`'s details so users can muffle the message with
`withCallingHandlers()`.

### Mutations (`attach-random-start|multistart|opal-compare`, 290 expectations; unmutated: 0 failures)

| Mutation | Result |
| --- | --- |
| M1 build retried on error | caught |
| M2 `gc()` removed | survives (accepted) |
| M3 `.opal_inform()` -> `message()` | **survives** (F1) |
| M4 compare column always FALSE | caught |
| M5 multistart records FALSE | caught |
| M6 full error text recorded | survives (nit) |
| M7 multistart does not muffle | caught |

### Suite, size, time and memory

- Full plain `devtools::test()` (no environment variables): 1298 tests,
  13744 expectations, 0 failures, 0 errors, 21 skips (the same opt-in gates
  as before).
- Plain `opal_fit()` on opakapaka, fix (`afe74f64`) against dev
  (`b69f483b`). Separate libraries, one process each, sequential, after the
  suite finished:

| model | `fit` identical (no `elapsed`) | identity identical | `attach` | `object.size` | serialized bytes | time | peak RSS (VmHWM) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| fixed effects | TRUE | TRUE | absent | 172808 = 172808 | 106414 = 106414 | 1.35 s / 1.44 s | 446 / 445 MB |
| `rdev_y` random | TRUE | TRUE | absent | 150576 = 150576 | 94732 = 94732 | 57.4 s / 59.8 s | 3046 / 3045 MB |

The time differences are within run-to-run noise in this container.

Not re-run: R CMD check, and io-yft.

## Fix check (2026-12-22): Gemini fixes, fork `tmp-355-gemini-fixes` at `3068ec8d` (one commit on `3dd4f8a3`)

Scope: the diff (`R/opal-compare.R`, `R/opal-fit.R`, `R/opal-lifecycle.R`,
`R/opal-object.R`, two Rd files, `test-attach-random-start.R`,
`_test-times.csv`) and the callers it touches. Each fix was reverted once;
only the touched test files were run. Scripts are in the session scratchpad
(`g1.R`, `timing.R`, `mut/run-g.sh`).

**Verdict: go.** No objective, gradient or estimate changes:
- On the small random-effect model, the plain and the retried (mocked first
  failure) `fit` are `identical()` between `3dd4f8a3` and `3068ec8d`
  (`opt`, `parameters`, `last_par_best`, the record).
- On opakapaka (fixed effects, and `rdev_y` random), the `fit` and its
  identity are `identical()` to dev `b69f483b`, with the same serialized
  size.

Two test gaps (should-fix, not blocking) and one pre-existing crash follow.

### Question 1: the new class `opal_attach_eval_error`

**Other paths to `opal_fit(data = , obj = )`.** In the package the only
caller is `.opal_attach_fit()` (`R/opal-lifecycle.R:174`). `opal_from_fit()`
goes through `opal_fit_object()`, not the constructor. No `dev/`,
`data-raw/` or vignette script calls it. For an external caller of the
legacy constructor, only the condition's class changes, from
`simpleError` to `c("opal_attach_eval_error", "opal_condition", "error",
"condition")`. The message is identical and the call is `NULL` in both
(verified directly on a non-reproducing `opt`). `tryCatch(error = )` and
`expect_error("does not reproduce")` (`test-opal-fit.R:145`,
`test-random-effect-validation.R:235`, `test-blas-check.R:116`) behave as
before. No test checks for `simpleError`.

**Is every evaluation failure that should be retried in the class?** Yes:
- A NaN or Inf objective at `opt$par` is classed (`R/opal-fit.R:691`).
- A finite value that does not reproduce `opt$objective` is classed
  (`:700`).
- An error thrown inside `fn()` of a random-effect runtime never reaches
  the constructor as an error. TMB's Laplace `ff()` runs the inner solve,
  and the `random.start` evaluation, inside `try()` and returns NaN.
  Verified: a `random.start` that calls `stop()` makes `fn()` return
  `NaN`, which is then the classed non-finite case.
- For fixed-effect runtimes an error inside `fn()` propagates unclassed.
  Those runtimes never get a `random_start`, so this is as on dev.
- The one remaining post-evaluation check, "did not retain a complete
  finite best parameter vector", is unclassed. It needs a finite objective
  with non-finite modes, which cannot happen after a finite Laplace
  evaluation; leaving it unclassed is right.

**Mutations of the class:**
- G1, catch `error` again: caught (3 failures).
- G2, non-finite error unclassed: caught by the end-to-end test.
- **G3, "does not reproduce" error unclassed: survives** (finding R2-1).

### Question 2: `opal_compare(what = "fit")` and atomic records

Yes on both counts. On dev `b69f483b`, on `3dd4f8a3` and on `3068ec8d`,
`opal_attach_fit(x, opt, check = FALSE, diagnostics = list(optimisation =
"custom"))` makes `opal_compare(a = att)` (default `what`, i.e.
`c("fit", "diagnostics")`) and `what = "fit"` fail with "`$` operator is
invalid for atomic vectors". The failure is in `.opal_fit_columns()`'s
gradient fallback (`R/opal-compare.R:24`), which runs only for a fit
without a stored check, so with `check = TRUE` `what = "fit"` works.
`what = "phases"` and `opal_phase_records()` fail on the same record on
all three, with or without a check (`R/opal-compare.R:310`, `o$phases`).

| record | what | dev | `3dd4f8a3` | `3068ec8d` |
| --- | --- | --- | --- | --- |
| `list(optimiser = "custom", elapsed = 12.5)` | diagnostics | ok | ok, `attach_retried` FALSE | ok, NA |
| `list(elapsed = 12.5, attach = "external")` | diagnostics | ok | **error** (introduced by this PR) | ok, NA |
| `"custom"` (atomic) | diagnostics | error | error | ok, NA |
| `"custom"`, `check = FALSE` | fit, and default | error | error | **error** |
| `"custom"` | phases, `opal_phase_records()` | error | error | error |

Should the guard go in this PR? The `what = "fit"` guard: yes, as a nit.
The failure predates the PR, but the PR's new test is titled "does not
fail on odd records" and its SF1 fix was about `opal_compare()`. As it
stands, the default `opal_compare()` call still fails on the very record
the test feeds to `what = "diagnostics"`. One line in `.opal_fit_columns()`:

```r
o <- fit$fit$diagnostics$optimisation; .opal_scalar(if (is.list(o)) o$max_gradient, NA_real_)
```

and add `what = "fit"` (or the default) to that test with `check = FALSE`.
The `what = "phases"` / `opal_phase_records()` guard is not about the
retry; leave it for OPEN-ITEMS, or add the same `is.list()` test at
`:310` if the worker prefers.

### Findings

**R2-1 (should-fix, test only). The "does not reproduce" trigger is not tested in the class (mutation G3 survives).**
This is the trigger measured in round 2: opakapaka with `inner.control`
`maxit = 2`, where the fresh attach gives a finite but different
objective. If `R/opal-fit.R:700` lost its class, a non-reproducing attach
would no longer be retried, and every test would still pass. The
end-to-end test only produces the non-finite case. Fix, one expectation
(in "an invalid optimiser result is not retried", say):

```r
expect_error(opal_fit(data = s$x$data, obj = opal_rtmb(s$x, fresh = TRUE),
  opt = within(s$opt, objective <- objective + 1)), class = "opal_attach_eval_error")
```

**R2-2 (should-fix, test only). The SF2 wiring is not tested (mutation G4 survives).**
"a retry starts every random.start expression from the given modes" calls
`.opal_runtime_reset_random()` directly. If `build_runtime()` went back to
setting only `last.par.best` and `last.par`, every test would still pass,
because the end-to-end test's `random.start` falls back to
`last.par.best[random]`. Fix: in the end-to-end test, change the
expression's `else` branch to `par[random]` (or `last.par1[random]`). The
retry then succeeds only if `build_runtime()` sets the shared slots.

**Nit R2-3.** Mutation G11 survives: nothing tests the guard
`if (all(is.finite(modes))) modes` in `.opal_optimise_attach()`. It
matters now that `random_start` is checked before the first attempt:
without it, non-finite modes would stop a fit whose first attach would
have succeeded. Such modes are hard to reach after a converged
`nlminb()`, so a test is optional.

### Mutations (files `attach-random-start`, `opal-compare`, `attach-diagnostics`, `blas-check`, `opal-fit`; 307 expectations, unmutated 0 failures)

| Mutation | Result |
| --- | --- |
| G1 retry on any `error` | caught |
| G2 non-finite error unclassed | caught |
| G3 "does not reproduce" unclassed | **survives** (R2-1) |
| G4 `build_runtime()` sets only `last.par.best` and `last.par` | **survives** (R2-2) |
| G5 `env$par[random]` not set in the reset | caught |
| G6 no `is.list()` guard in `.opal_diagnostic_columns()` | caught |
| G7 `attach_retried` back to `isTRUE()` | caught |
| G8 `random_start` not checked before the first attempt | caught |
| G9 `gc()` not silenced | caught |
| G10 full multi-line error in message and record | caught |
| G11 no finite-modes guard | survives (nit R2-3) |

### Other checks

- `.opal_runtime_reset_random(object, start)` writes the modes into
  `env$par[random]` of the retry runtime, and that runtime is the one
  cached for the fit. Nothing reads the configured random effects from a
  cached fitted runtime: resets without a start run only on newly built
  unfitted runtimes, and `.opal_refit_runtime()`, jitter centres and the
  stored-fit rebuild all build new runtimes. `parList()` takes the fixed
  part from `env$par`, which is unchanged. Clean.
- Without a start the reset is the same as before (the touched tests and
  the `#261` path are unchanged; plain fits are identical to dev).
- `test-attach-random-start.R`: 51 expectations, 0 failures, 0 skips,
  6.2 s (11 s wall), matching its new `_test-times.csv` row (6.3, 6.2, 51).
  It no longer uses opakapaka.
- Not run: the full suite and R CMD check (out of scope here; the worker
  reports them).
