# #267 random-effect start check: pre-PR review

Branch `267-start-check-robust` (fork) at f37b20b, base `upstream/dev`
8dd3186. Reviewer: a separate session (Opus), report only.
Diff: `R/opal-object.R` (+70/-4), `tests/testthat/test-random-effect-validation.R` (+44).
`upstream/dev` has since moved to a856731 (#266 merged): f37b20b still merges
into it cleanly (`git merge-tree`); #266 doesn't touch this code.

**Verdict: ready to open after S1, which is a small code change (or a
decision to keep it silent).** 0 blocking, 1 should-fix, 5 nits,
3 design questions.

All numbers below come from this container (R 4.6.2, TMB 1.9.25, RTMB 2.0),
with base and head installed side by side. The probe scripts are in
`review-probes/`.

## Blocking

None.

## Should-fix

### S1. A successful retry leaves no trace, so the event #267 is trying to diagnose stays invisible

`R/opal-object.R:486-492`. When the first attempt fails and the retry
succeeds, the build returns silently and the first attempt's `stage` and
`error` are discarded. The PR says it does not fix the CI cause, only makes the
next occurrence diagnosable. If the cause is transient, though, the retry
absorbs exactly that occurrence, and the CI log shows nothing.

* Scenario (**verified**): build the vignette's `random` model under
  `ulimit -v` 4.0 GB / 4.5 GB, holding a 1.5 GB vector that is freed before
  the retry (`review-probes/memretry.R`). The first taping fails with
  `Caught exception 'std::bad_alloc' in function 'MakeADHessObject2'`, and the
  retry succeeds with the clean build's objective. No message, warning or
  record is produced.
* Fix (and verdict on worker question (a)): emit a `message()` when a retry
  succeeds, giving the first attempt's stage and error. For example: "The start
  evaluation of the random-effect model failed once (Taping the Hessian ...:
  <error>) and succeeded when retried." It is rare by construction, so it
  will hardly ever appear in an article, and when it does, it is information
  the reader should have. `suppressMessages()` still silences it. A
  `warning()` would be too strong (tests and `options(warn = 2)` callers),
  and silence loses the evidence. Add one expectation to the retry test
  (`expect_message(opal_build(x), "succeeded when retried")`).

## Nits

### N1. A failure on the gradient side reports TMB's generic wrapper, not the inner error

`R/opal-object.R:520-526`. In TMB 1.9.25 `obj$gr` for random effects calls
`ff(x, order = 1)`. On a Newton failure, `ff` itself does
`stop("inner newton optimization failed during gradient calculation")`
inside `gr`'s `try()`, which overwrites the Newton message. If `fn` is finite
and `gr` fails, the reported reason is therefore "Error in ff(x, order = 1) :
inner newton optimization failed during gradient calculation". The real
cause is lost, and the regex doesn't strip that prefix, because the call
deparses with a newline before the message.

* **Verified** (`review-probes/retry.R`, case "gr": `fn` at the start, then
  `gr` with `mgcmax = 1e-12`): the captured error is exactly that text.
* Rare, since `fn` and `gr` run the same inner problem at the same point.
  Possible fix: also capture `geterrmessage()` right after `fn` (when it
  failed), and when only `gr` fails, say "the gradient's inner optimisation
  failed" without quoting the wrapper. Or accept it and say so in a comment.

### N2. "failed ..., twice" reports only the second attempt's error, even when the two failed differently

`R/opal-object.R:486-505`. If attempt 1 fails at the Hessian taping and
attempt 2 at the inner Newton (or the reverse), the message gives one stage
and one error but says "twice". Fold this into S1: keep the first attempt.
When the stages or errors differ, give both, e.g. "failed at the start
(first: ...; retry: ...)". "twice" is also an implementation detail a user
can't act on. "even when retried" reads better.

### N3. `suppressWarnings()` around the taping hides every warning, not only the promise-restart one

`R/opal-object.R:531-534`. Before this change, warnings raised while the
Hessian was taped lazily inside `fn` reached the user, because `try()` does not
muffle warnings. Now they are all dropped. Nothing in the tested models warns
there, so this is **plausible** only. Suggest muffling only "restarting
interrupted promise", e.g. `withCallingHandlers(..., warning = function(w) if
(grepl("restarting interrupted promise", conditionMessage(w), fixed = TRUE))
invokeRestart("muffleWarning"))`.

### N4. The gc() comment overstates what is freed

`R/opal-object.R:475-476` says the collection "frees the tapes of unreferenced
runtimes". `.opal_obj_cache` holds every runtime built by `opal_build()`,
`opal_fit()`, `opal_attach_fit()` and `opal_read()`, so only `fresh = TRUE`
runtimes and dropped objects become unreferenced. The `gc()` is harmless.
Reword to "frees the tapes of runtimes no longer referenced (cached runtimes
stay)". Line 471 also exceeds 100 characters (three lines in the file do).

### N5. The retry test mocks the failed attempt, so it does not exercise TMB's state after a real failure

`tests/testthat/test-random-effect-validation.R:143-161`. The first attempt is
a mock that only moves `last.par.best`. A real failed Newton also sets
`last.par`, may create `L.created.by.newton`, and (for `gr`) moves
`last.par.best`. I checked these by hand (below) and the retry is
bit-identical, but a test that keeps the check would be cheap (~0.3 s). Make
attempt 1 real, with `object$env$inner.control$mgcmax <- 1e-12`, restore it, and
`expect_identical()` the build objective with a clean build (`review-probes/retry.R`
does this).

## Design questions (not blocking)

* **D1 (§6.1, §7).** There are now three places that evaluate a Laplace
  objective and must explain a NaN: this start check, `opal_attach_fit()`'s
  check (`R/opal-fit.R:681`, #260, which still says "usually means the inner
  optimisation failed" without the inner error), and the stored-fit rebuild
  branch (`R/opal-object.R:409-413`, which turns an inner failure into
  "Rebuilt objective differs from the saved fitted objective"). A shared
  helper ("evaluate, and on NaN return TMB's caught error") would make all
  three report the same way. That is worth it before stage 5 adds more
  random blocks. A follow-up, not this PR.
* **D2 (§5.6, §8 stage 5).** The Hessian tape is the memory peak of a
  random-effect build (worker: ~1.75 GB RSS for one Opakapaka block). With
  several random blocks (recruitment, selectivity and F deviations, as in
  §11), memory, not numerics, may become the binding constraint on CI runners.
  Consider recording peak memory for one random-effect case in the
  benchmark harness, so a regression is seen before it shows up as an
  intermittent NaN.
* **D3 (§2 principle 3).** The new messages are in the user's terms and give
  a remedy (start from a fixed-effect fit), which fits the principle. The
  memory variant could add what to do ("free memory or run in a fresh R
  session").

## Verdicts on the worker's open questions

* **(a) message on a successful retry:** yes, a `message()` with the first
  attempt's stage and error (S1). Silence loses the only evidence of a
  transient cause. A message is rare enough not to clutter articles, and it can
  be suppressed.
* **(b) `.opal_obj_cache` never evicts:** worth a follow-up issue, low
  priority, not this PR. Every `opal_build()`, `opal_fit()` and `opal_update()`
  of a changed object adds a runtime whose C++ tapes R's collector can't see,
  so loops (multistart, sensitivity, profile, phased fits, article sessions)
  grow without bound. Measure first (RSS after N builds of the vignette
  model). Then pick a bound (keep the last k runtimes, or replace the entry
  for an object's lineage) or a finalizer keyed by runtime id. It would also
  make N4's `gc()` effective.

## What I checked and found clean

* **Same Hessian object as TMB's lazy build** (TMB 1.9.25 source,
  `R/TMB.R`). `retape()` does `delayedAssign("spHess",
  sparseHessianFun(env, skipFixedEffects), assign.env = env)`, and `ff`'s `H0`
  and the log-determinant read `spHess` lexically from the same `env`. So
  `object$env$spHess` forces the one promise TMB would force. `sparseHessianFun()`
  tapes from `env$parameters` and evaluates at `env$par` (the construction
  values), independent of when it is forced and of `last.par`/`last.par.best`.
  `L.created.by.newton` is created by `newton()` and is unaffected.
  `skipFixedEffects` is set before the `delayedAssign`.
* **No numerical change** (**verified**, `review-probes/numeric.R`, base 8dd3186
  vs head). Bit-identical results for: the small fixture's build objective
  (fixed and random), `fn`/`gr` at the start and `last.par.best` on a fresh
  runtime; the vignette `random` model's build objective (67414.98787900622),
  runtime state after the build; and a 30-iteration `nlminb` fit (`par` and
  objective).
* **Time and memory:** the promise is forced by the first `fn` anyway, so a
  successful build does the same work. Vignette build 9.96 s base vs 9.87 s
  head. The benchmark smoke models are fixed-effect and take the unchanged
  branch, so timing-ab should see no change. A failing build pays a second
  attempt plus a `gc()`, which is acceptable.
* **Retry after a real failure equals a clean first evaluation**
  (**verified**, `review-probes/retry.R`, small fixture and vignette model).
  The first attempt really fails, with `mgcmax = 1e-12` for `fn`, or `fn` ok
  and then `gr` failing. Then `.opal_runtime_reset_random()` runs and the
  retry happens. The build objective and a fresh runtime's `fn` are
  `identical()` to a clean build. TMB's `newton()` has no internal `try()`,
  so a deterministic failure fails identically twice and nothing is masked.
  A deterministic failure can't turn into a different result.
* **Retry after a real failed taping** (**verified**, `memretry.R`, see S1).
  After a `bad_alloc` in `MakeADHessObject2`, re-forcing the promise works,
  and TMBad state is not left corrupted. The build objective is identical to a
  clean build.
* **Error capture:** `try()` always calls `seterrmessage()` (also with
  `silent = TRUE`), and the marker prevents an older error from being
  reported. Newton's message comes through for `fn` failures (test 1,
  probes), except for the gr-only case (N1). A non-finite value without an
  error (`validpar`, non-finite `opt$value`) gives the message without a
  parenthesis, as intended.
* **Branches:** `intern = TRUE` (`random <<- NULL` in `retape()`) and
  all-mapped random blocks (`random <<- NULL` when empty) both have
  `length(env$random) == 0` and take the old fixed-effect path. Verified for
  `intern = TRUE` on the small fixture: same build objective as the Laplace
  build, `env$random` empty. All-mapped is covered by the existing test. The
  stored-fit branch is untouched (see D1).
* **#260 interaction:** the retry's reset is the same function that runs
  after the check, so the runtime handed back is at the construction state
  either way. `opal_build()` still takes `attr(object, "opal_start_objective")`
  from the check, which returns the successful attempt's value.
* **Callers of `.opal_obj_make_runtime()`:** `opal_build()`,
  `opal_rtmb()` (cached and fresh), `.opal_jitter_centre()`, and through
  them `opal_fit()`/lifecycle, `opal_attach_fit()`, `opal_check()`,
  `opal_read(rebuild = TRUE)`, profile, sensitivity, multistart, MCMC,
  residuals, posterior and reference points. All go through the same
  unfitted/fitted split, and the only behaviour change is on a failed
  random-effect start. MCMC workers build their own `MakeADFun` with
  `opal_globals()`, which the new internals don't need. `opal_fit()`'s data
  path (`R/opal-fit.R:1023`) doesn't use the check. No contract or saved-fit
  change.
* **Tests:** on head the file passes (11 tests, each new one <0.4 s). With
  the head test file against the base install, all three new tests fail
  (error). Base gives the old generic message for the `mgcmax` case, so test
  1 fails on content, not just on a missing binding. Tests 2 and 3 would also
  fail on a revert that kept the helper names (no retry gives `calls == 1`,
  and no taping call means no error). The mocks use
  `local_mocked_bindings()` and are scoped to their `test_that()` block,
  with no leaks.
* **Cherry-pick onto `main` 34e7515:** `cherry-pick -m 1 8dd3186` (#260)
  and then f37b20b both apply cleanly. With that tree installed,
  `test-random-effect-validation.R` passes (11 tests, 0 failures). The order
  #260 then #267 is required.
* **Consistency:** the messages follow the sibling style (sentence case,
  `call. = FALSE`, effects named as in #260's attach error). The fixed-effect
  message is byte-identical to before.

Not run: full suite and `R CMD check` (the worker reports 0 failures and
2 pre-existing NOTEs), and the pkgdown render.
