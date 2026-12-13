# 0.2.2 maintenance issues (copied 2026-12-13 by the wave 3 orchestrator from a haiku reader; no comments on any)

Milestone "0.2.2 maintenance" (upstream milestone 3): #274, #279, #270. All labelled `bug`, open.

## #274 Random-effect start check: inner Newton dropout at a zero-deviation start on some CPUs

Follow-up to #267 (PR #271).

With #271's diagnostics, the intermittent failure of the `phased-estimation.qmd`
`random` chunk (Opakapaka, `rdev_y` random, deviations started at 0,
`log_sigma_r` estimated) on PR #272's pkgdown job reported its cause:

```
Initial objective or gradient is not finite: the start evaluation of the
random effects (rdev_y) failed, even when retried (Newton drop out: Too
many failed attempts).
```

So it is TMB's inner Newton giving up at the start, not memory. The #267
investigation found that the joint Hessian at the zero-deviation start is
indefinite (smallest eigenvalue about -43), the first Newton step is cut by the
line search (step about 0.018), and the solve then converges in about 9
iterations on the CPUs it was run on (three AMD EPYC types, 374 start
evaluations, no failure). Results were bit-identical within a CPU type, so the
failure most likely depends on the runner's CPU type. #271's retry starts from
the same configured random effects, so a deterministic dropout fails again.

Proposed:
* Reproduce: identify the failing runner CPU type from the pkgdown job (log
  `lscpu` in a throwaway workflow) and run the start evaluation there, or
  emulate by perturbing the start or tightening TMB's line search.
* On a Newton dropout in the start check, retry once with more robust inner
  settings (e.g. `inner.control` with a larger `maxit`, a smaller step or
  `smartsearch`), instead of the identical start, and report both attempts.
* Consider a better default start for Laplace fits (the fixed-effect estimates
  with the random effects at 0), as the error message advises. The
  `phased-estimation` article now does this (PR for #220/#225/#227).

Found while reviewing PR #272.

## #279 Random-effect start check runs more often than needed (first fits, jitter centre) and the read-time makeadfun_args error has no way out

Follow-up to #267, #261 and #265 (found by the 0.2.1 release review).

1. **A first random-effect fit runs the start check three times.** `opal_fit()`
   on an unfitted random-effect object builds three runtimes (`opal_build()`,
   the optimiser runtime and the attach runtime in `opal_attach_fit()`), and
   each runs the #267 start check: a Laplace evaluation, a gradient and a
   Hessian tape. A two-phase fit runs it twice and `opal_profile()` with two
   values four times. Main ran the same number of start evaluations, so 0.2.1
   is not worse, but each check is now heavier, an intermittent failure (#274)
   can print the "succeeded when retried" message up to three times per fit,
   and a check that fails at the attach step discards a finished optimisation.
   The start was already checked by `opal_build()`; the optimiser and attach
   runtimes of an unfitted object could use the `check = FALSE` mode that
   refits use since #261.
2. **`opal_jitter()` on a fitted random-effect object runs the full start
   check** (`.opal_jitter_centre()`, `R/opal-multistart.R`) only to read
   `$par`. With a configured start that fails the check, `opal_jitter(fit, 2)`
   errors while `opal_fit(fit, start = ...)` succeeds. Derive the fixed-effect
   start without evaluating (or use `check = FALSE`).
3. **The read-time `makeadfun_args` error (#265) gives no way out.** For an
   object saved with `intern = TRUE` (or `integrate`, `profile`, `ADreport`
   set), `opal_read()` fails with "Rebuild the object without it", but the
   object cannot be read to rebuild it. Name the route in the message
   (`readRDS()` the file, drop the entry from `makeadfun_args`, rebuild with
   `opal_obj()`). Low impact: no fit with these values can exist.

Tests: count start evaluations per fit (trace), jitter with a failing start
check (mock), the read-time message.

## #270 The runtime cache (.opal_obj_cache) never evicts RTMB runtimes

`opal_build()` and `opal_rtmb()` store each object's RTMB runtime in
`.opal_obj_cache` (`R/opal-object.R`), keyed by the object's identity, and
nothing removes them. Each runtime holds its tapes; a random-effect runtime
also holds the sparse Hessian tape, which for the Opakapaka model with `rdev_y`
random is about 1.75 GB at its peak. In a long session (multistart, profiles,
phased fits, rendering several articles in one process) the cache can
therefore grow without bound.

Not the cause of #267 (measured peaks 1.7-4.2 GB of 16 GB on the CI runners),
but found while investigating it.

To do: measure resident memory growth over a long session (e.g. a multistart
and a profile on a random-effect model, or a pkgdown build); if it grows
materially, add eviction (e.g. keep only the most recent N runtimes, or drop a
runtime when its object is updated), plus `opal_clear_cache()` or similar for
users. Low priority.

Found by the pre-PR review of the #267 fix.
