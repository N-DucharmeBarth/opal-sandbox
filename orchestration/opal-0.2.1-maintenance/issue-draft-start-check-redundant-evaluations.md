# Random-effect start check runs more often than needed (first fits, jitter centre) and the read-time makeadfun_args error has no way out

Follow-up to #267, #261 and #265 (found by the 0.2.1 release review).

1. **A first random-effect fit runs the start check three times.**
   `opal_fit()` on an unfitted random-effect object builds three runtimes
   (`opal_build()`, the optimiser runtime and the attach runtime in
   `opal_attach_fit()`), and each runs the #267 start check: a Laplace
   evaluation, a gradient and a Hessian tape. A two-phase fit runs it twice
   and `opal_profile()` with two values four times. Main ran the same
   number of start evaluations, so 0.2.1 is not worse, but each check is now
   heavier, an intermittent failure (#274) can print the "succeeded when
   retried" message up to three times per fit, and a check that fails at the
   attach step discards a finished optimisation. The start was already
   checked by `opal_build()`; the optimiser and attach runtimes of an
   unfitted object could use the `check = FALSE` mode that refits use since
   #261.

2. **`opal_jitter()` on a fitted random-effect object runs the full start
   check** (`.opal_jitter_centre()`, `R/opal-multistart.R`) only to read
   `$par`. With a configured start that fails the check, `opal_jitter(fit, 2)`
   errors while `opal_fit(fit, start = ...)` succeeds. Derive the
   fixed-effect start without evaluating (or use `check = FALSE`).

3. **The read-time `makeadfun_args` error (#265) gives no way out.** For an
   object saved with `intern = TRUE` (or `integrate`, `profile`, `ADreport`
   set), `opal_read()` fails with "Rebuild the object without it", but the
   object cannot be read to rebuild it. Name the route in the message
   (`readRDS()` the file, drop the entry from `makeadfun_args`, rebuild with
   `opal_obj()`). Low impact: no fit with these values can exist.

Tests: count start evaluations per fit (trace), jitter with a failing start
check (mock), the read-time message.
