Report and retry a failed random-effect start check in opal_build() (#267)

Closes #267.

## Problem

`opal_build()` checks that the objective and gradient are finite at the
start. With random effects, each is a Laplace evaluation. TMB's
`MakeADFun()` code (used by RTMB) catches every error of the inner
optimisation and returns NaN: a Newton dropout, or an allocation failure
while the random-effect Hessian is taped on first use. opal then stopped
with "Initial objective or gradient is not finite", which says nothing
about what failed. The `random` chunk of `phased-estimation.qmd` and the
#232 build failed that way, intermittently, on CI.

## Investigation

The failure was not reproduced. These runs all evaluated the start of both
models and gave 0 non-finite values:

* 86 starts in a container: 1 and 4 OpenMP/OpenBLAS threads, libm without
  FMA/AVX2, three OpenBLAS kernel types, `MALLOC_PERTURB_`;
* 288 starts on 12 hosted `ubuntu-22.04` jobs with opal's setup action, R
  `renv` and `release`, on three AMD EPYC types.

Within a CPU type the values are bit-identical; across CPU types only the
last bits differ. The start is not at a rounding edge either. The joint
Hessian at zero deviations is indefinite, so the inner Newton damps its
first step, but it converges in 9 iterations, and relative perturbations
of the start up to 1e-2 stay finite.

Only one mechanism produced the exact message: memory. Taping the sparse
Hessian of the random effects fails with `std::bad_alloc` under a 3 GB
virtual-memory cap, and TMB turns that into NaN. The hosted pkgdown and
R CMD check jobs peak at 4.2 GB and 2.6 GB of 16 GB, so measured memory
does not explain the CI failures.

**The cause of the CI failures is not established.** This PR does not claim
to fix it. It adds one retry (which helps only if the cause is transient)
and an error message that surfaces the inner error RTMB's evaluation
caught. If the failure happens again, the message will say what failed
(Hessian taping, or the inner Newton and why) instead of only "not
finite".

## Change

* New internal `.opal_runtime_start_check()`, called by
  `.opal_obj_make_runtime()` for unfitted objects. Fixed-effect runtimes
  are checked exactly as before, with the same message.
* With random effects, the check:
  1. tapes the random-effect Hessian itself, outside TMB's `try()`, so an
     error there (e.g. `bad_alloc`) is caught and kept;
  2. evaluates the objective and gradient at the start and, on failure,
     keeps the error TMB caught. If only the gradient fails, a specific error
     there (e.g. in the gradient's own tape or solve) is kept as it is.
     TMB's generic "inner newton optimization failed during gradient
     calculation" becomes "the inner optimisation of the gradient evaluation
     failed";
  3. on failure, runs `gc()`, resets the inner start to the configured
     random effects (#232's reset), and tries once more;
  4. if the retry succeeds, emits a `message()`: "The start evaluation of
     the random effects (rdev_y) failed once (...) and succeeded when
     retried." A transient failure therefore still leaves a trace in CI
     logs (`suppressMessages()` silences it);
  5. if the retry also fails, stops with a message that names the random
     effects and gives the inner error, or both errors when the two
     attempts failed differently. That is either "Taping the Hessian of
     the random effects (rdev_y) failed at the start, even when retried:
     ... This is usually a lack of memory: free memory (e.g. start a new R
     session), use a machine with more memory, or estimate fewer random
     effects.", or "Initial objective or gradient is not finite: the start
     evaluation of the random effects (rdev_y) failed, even when retried
     (Newton dropout because ...)." The hint about better starting values
     is added only when both attempts were inner-optimisation failures.
* While the Hessian is taped, only R's "restarting interrupted promise
  evaluation" warning (from a retry after a failed taping) is muffled.

There is no numerical change: the Hessian tape is the one TMB would build
at the same point, and the evaluation is the same. There is no contract
bump. Stored fits, the stored-fit rebuild path and the article are
unchanged. A random-effect build that fails now makes a second attempt
before it stops. Successful builds do the same work as before.

## Verification

* New tests in `test-random-effect-validation.R` (small fixture, each under
  0.5 s). The three from the first round fail on `dev` 8dd3186.
  * An inner Newton dropout at the start (via `inner.control`) is reported
    with the random effects and TMB's message. A fixed-effect NaN keeps the
    old message.
  * A real failed first attempt (every inner Newton drops out) is retried
    once from the configured random effects. The retry emits the message,
    and the build objective is identical to a clean build's.
  * A Hessian-taping failure is reported as such, with the remedies.
  * Two attempts that fail differently (taping, then the inner Newton) are
    both reported.
  * A specific gradient-side error (mocked in TMB's `ff(order = 1)`) is
    reported as it is, without the starting-value hint. TMB's generic
    gradient error gets the inner-optimisation wording and the hint.
* Full test suite (`NOT_CRAN=true`): 0 failures, 0 errors, 3 skips, 8755 passes (on 2403bf3).
* `R CMD check --no-manual --ignore-vignettes`: tests OK; 2 NOTEs, both
  already present on `dev` (hidden `.renvignore`; `head`/`tail` without
  `utils::` in the composition helpers).
* `vignettes/phased-estimation.qmd` renders. In the `random` chunk the
  phase objectives are 2168.93 and 1863.91, and sigma_R is 0.304, with no
  retry message.
* The commit cherry-picks cleanly onto `main` after #260's merge, and the
  random-effect tests pass there. It needs #260 first, because it uses
  `.opal_runtime_reset_random()`.

Timing: no change for fixed-effect models (the benchmark smoke models) or
for successful random-effect builds.

## NEWS

```
## Bug fixes

* `opal_build()` (and everything that builds a runtime) now reports a
  failed start evaluation of a random-effect model as such: the error names
  the random effects and gives the inner optimiser's message, or says that
  taping the random-effect Hessian failed (usually a lack of memory, with
  remedies), instead of only "Initial objective or gradient is not finite".
  A failed start evaluation is retried once from the configured random
  effects first, and a retry that succeeds is reported in a message (#267).
```

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2H5EqxL2Yqj5hZaVSA
