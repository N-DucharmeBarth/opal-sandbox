# #261 refit inner start: pre-PR review

Branch `261-refit-inner-start` (fork) at e14595d, base `upstream/dev`
dff254a. Reviewer: a separate session (Opus), report only.
Diff: `R/opal-lifecycle.R` (+31/-2), `R/opal-multistart.R` (+1/-4),
`R/opal-fit.R` and `man/opal_fit.Rd` (one doc sentence),
`tests/testthat/test-random-effect-validation.R` (+56).
`upstream/dev` has since moved to d2b0b30 (#272): e14595d still merges into it
cleanly (`git merge-tree`).

**Verdict: ready to open after S1 and S2.** Both are small: S1 is a
one-argument code change (proposed, tested), S2 is wording in the PR text,
NEWS and `?opal_fit`. 0 blocking, 3 should-fix, 4 nits, 3 design questions.

All numbers come from this container (R 4.6.2, TMB 1.9.25, RTMB 2.0). Base
(dff254a), head (e14595d) and two alternatives were installed side by side.
Probe scripts and raw output are in `review-probes/`.

## Blocking

None.

## Should-fix

### S1. A refit's runtime should not run the start check at the configured start

`R/opal-lifecycle.R:150` (`.opal_obj_make_runtime(.opal_obj_unfitted(x))`),
which goes through `R/opal-object.R:431-435`.

On the branch, each of a refit's two runtimes (the optimiser's and the
attach's) runs #267's start check at the **configured** start, and then
compares that value with `x$build$objective` at 1e-6. Neither is needed for a
refit. The optimiser never evaluates the configured start unless it is the
supplied start. The attach evaluates only `opt$par`, and #260's attach check
already reports a NaN there. Nothing in the result depends on the check,
because the runtime is reset to its construction state afterwards
(`.opal_runtime_reset_random()`).

The check does add a way to fail. A refit of a good fit now stops if the
configured start fails the check on the machine doing the refit, where on
dff254a it went ahead. This happens in the #267 cases: an intermittent Laplace
failure at the start that the single retry does not absorb, or a fit made on
another machine and read with `opal_read()` on one where its start fails, as
the release runner did for the Opakapaka sigma_R start in #260. It is narrow,
since a fit made on the same machine usually passed this check once. But it
is a regression in robustness, and the change exists to make refits more
robust. It also contradicts the point of the change: a refit from `start`
should not depend on anything but `start`.

* Scenario: **plausible**. I can't make the check fail on this container,
  which is the #267 situation. That the check runs, and is what would stop
  the refit, is **verified** by reading the code. The head's start-check stop
  is `.opal_runtime_start_check()` -> `stop()`, called from
  `.opal_refit_runtime()` before `.opal_optimise_start()`.
* Fix (**tested**, `review-probes/alt-no-start-check.patch`): give
  `.opal_obj_make_runtime()` a `check = TRUE` argument. With
  `check = FALSE`, the unfitted branch keeps the layout check, tapes the
  random-effect Hessian (`.opal_runtime_tape_hessian()`, so a taping or
  memory failure is still reported as such, as #267 wanted) and returns before
  any evaluation. `.opal_refit_runtime()` calls it with `check = FALSE` and no
  longer needs to drop `opal_start_objective`. The runtime is then exactly a
  newly constructed `MakeADFun` object, which is the invariant the test checks
  (it passes as is).
  Results for this variant ("alt2"):
  * RE test file plus the discriminating test from S3: 65 expectations, 0
    failures. The full-suite result is at the end of this file.
  * Opakapaka (the #232 model), identical to head to all digits in every case
    below.
  * The time is the same as head's: the start check was not the cost (see
    N1).

  A variant without the Hessian taping ("alt") also gives identical results.
  I prefer alt2 because it keeps #267's taping diagnosis.

### S2. "A refit gives the same result as fitting the unfitted object from the same start" is false for phased objects

The claim appears in the PR text ("a refit's optimisation is a first fit's
from the same start"), in NEWS ("so a refit gives the same result as fitting
the unfitted object from the same start") and, in a weaker form, in
`?opal_fit` ("so the result does not depend on the fit it replaces").

With `phases`, the phases before the last hold the random effects at
`.opal_fit_or(x$fit$parameters, x$parameters)` (`R/opal-phases.R:291`). For a
refit those are the old fit's random effects, not the configured ones, so the
earlier phases, and so the start of the last phase, still depend on the fit
being replaced.

* **Verified** (`review-probes/phased.R`): small fixture, `par_sel` in phase
  2, `rdev_y` random, an earlier "fit" at `log_B0 + 2`. Then
  `opal_fit(old, start = s)` against `opal_fit(x, start = s)`: on head (and
  base, and alt), `fit$opt` is not identical, and neither is the phase 1
  record's `par`. Objectives agree to 17 digits on this tiny fixture.
* Fix: either
  * (a) narrow the text ("for an object without phases", plus "phased fits
    hold the random effects at the stored fit's values in earlier phases, as
    documented") in the PR, NEWS and `?opal_fit`; or
  * (b) make `.opal_phase_parameters()` read `x$parameters` for the random
    effects. That changes documented #187 behaviour ("the starting values, or
    a fitted object's"), so it is a design decision, not this PR (D1).

  I recommend (a) now.

### S3. The test does not discriminate the optimiser change; a cheap test does

`tests/testthat/test-random-effect-validation.R:104-151`. As the worker says,
`expect_identical(refit$fit$opt, first$fit$opt)` and the `again` comparison
pass on dff254a. On this fixture the old fit's random effects differ from the
configured ones by about 2e-4. Only the very first inner solve starts from
them, and it converges to the same bits. So half of the change (the optimiser
runtime) has no failing test.

* **Verified**: `review-probes/test-discrim.R` (about 0.3 s) mocks
  `.opal_optimise_passes()` to capture the optimiser runtime's
  `env$last.par.best[env$random]` on entry. It requires this to equal the
  configured `rdev_y`. It **fails on dff254a** (the old fit's values) and
  passes on head, alt and alt2. It tests the mechanism, not a symptom, so it
  does not depend on finding a fixture whose path changes. Add it, or fold the
  capture into the existing test. A bigger shift (`log_B0 + 2` is already near
  the bound) would not help: the fixture's random effects stay of order 1e-4.

## Nits

### N1. The cost claim in the notes and PR text is not reproduced

The worker measured a default refit at 33.7 s on dff254a against 48.6 s on
the branch, with the suite running in parallel. Here, one process per case,
nothing else running, the default refit of the converged Opakapaka fit took
(`opal_read()` + `opal_fit(n_passes = 1)`):

| Build | Time |
| --- | --- |
| base | 43.7 s |
| head | 43.3 s |
| alt | 44.5 s |

Attach of the optimum on the fitted object: 28.1 s on base, 29.5 s on head,
27.2 s on alt.

The Hessian tape dominates, and every build needs it. The start check's
Laplace solve and gradient at the configured start are small beside it. The
PR's "Cost" paragraph can say "no measurable change in time on Opakapaka" (and
with S1 the extra evaluations go away anyway). Peak memory is the same on all
builds: about 7.0 GB for a refit, 5.7 GB for an attach.

### N2. The empty-fit skeleton now exists in three places

`R/opal-lifecycle.R:74` (`opal_update()`), `:158` (`.opal_obj_unfitted()`)
and `R/opal-object.R` (`opal_obj()`). A `.opal_fit_empty()` helper used by
all three would stop them drifting apart, for example when a field is added
to `$fit`. Optional.

### N3. `?opal_attach_fit` does not mention the new behaviour

The doc sentence was added only to `?opal_fit`. `opal_attach_fit()` on a
fitted random-effect object now attaches with the configured inner start too.
Its attached `last_par_best` can therefore differ from that of the fitted
object in the last bits. Add one sentence to `@details`, or a `@seealso`
pointing to `?opal_fit`.

### N4. Comment on `.opal_refit_runtime()`

"Fixed-effect objects keep the fitted runtime, whose evaluations do not
depend on it" (`R/opal-lifecycle.R:144-146`): "it" reads as the fitted
runtime. Suggest: "... keep the fitted runtime: without random effects an
evaluation does not depend on earlier ones."

## Design questions (not blocking)

* **D1 (§6, §7; phases, stage 1b).** With random effects there are now two
  notions of a refit's "start": the inner start (configured random effects,
  this PR) and the held values of earlier phases (old fit's random effects,
  #187). Should a refit be defined as "a first fit from `start`" throughout,
  so that `.opal_phase_parameters()` uses the configured random effects, or as
  "continue from the old fit"? The first is simpler to state and test. The
  second may give better earlier phases. Worth deciding before stage 5 adds
  more random blocks.
* **D2 (§2 principle 3, §6.1).** The runtime constructor now has three
  modes: stored fit (evaluate and compare), unfitted (start check), and,
  with S1, refit (no evaluation). A short comment block on
  `.opal_obj_make_runtime()` listing which caller uses which mode would help
  the next change. So would naming the modes, e.g.
  `mode = c("auto", "refit")` instead of a bare `check`.
* **D3 (§8, benchmark).** No benchmark case and no sandbox case study refits a
  random-effect object. The only random-effect fit in the vignettes, the
  `random` chunk of `phased-estimation.qmd`, is a first fit. Refit paths are
  covered only by the small-fixture tests. If random effects become common
  (stage 5), a smoke-timing case for `opal_multistart()` on a fitted
  random-effect object would catch both the timing and the robustness of this
  path.

## Verification of the required areas

### 1. Bugs in `.opal_refit_runtime()` / `.opal_obj_unfitted()`

**Fields stripped.** Only `$fit` is reset. `$build` is kept. That is right:
the unfitted branch checks `active_names` and the start objective against
it, and both describe the configured start. `$parameters`, `$map`,
`$makeadfun_args`, `$bounds` and `$identity` are kept, so the runtime is that
of the same model.

`$phases`, `$mcmc` and `$validation` are kept but do not reach the runtime.
The copy is never sealed, cached or returned, so the cache identity is
unaffected. The cache entry for the new fit is written by `opal_attach_fit()`
under the new object's id, as before.

`x$build$objective` could differ from the configured start only if a fitted
object had `build = NULL`. No path produces one: `opal_attach_fit()` and
`opal_fit()` call `opal_build()` first, and `opal_update()` drops `fit`
whenever it drops `build`. With S1 that comparison is skipped anyway.

**Same runtime as a first fit.** At the same parameters, the runtime is
identical to a first fit's. The test compares it with a plain
`RTMB::MakeADFun()` and passes, and my discriminating test confirms the
optimiser's inner start is the configured one.

**`par`.**

* The default start is the fitted optimum, as before: verified on
  Opakapaka, below.
* A supplied start is validated against `object$par`'s names in
  `.opal_fit_start()`, which are unchanged.
* The jitter centre (`.opal_jitter_centre()`) uses the same helper, a pure
  refactor.
* Multistart calls `opal_fit(x, start = )`, so it takes the new path for a
  fitted `x`.
* Phased refits: see S2.
* `opal_profile()` makes its candidates with `opal_update(parameters = )`,
  which drops the fit. They are unfitted, so this PR does not change them.
* `opal_attach_fit()` on a fitted object takes the new path, and is verified
  below.

**Fixed effects.** Unchanged: `!length(x$random)` -> `opal_rtmb(x, fresh =
TRUE)`, as before. The new fixed-effect test passes on base and head.

**All-mapped random block.** It takes the new branch. The start check falls
through to the fixed-effect check (`length(object$env$random) == 0`). The
existing #232 all-mapped test passes.

**`intern = TRUE`.** Not run. It is no new risk: first fits already build the
same unfitted runtime with the same start check and taping code.

**Opakapaka RE (the #232 model).** `review-probes/opaka.R`, one process per
case; columns are objective, convergence, iterations and `sum(last_par_best)`:

| Case | base dff254a | head e14595d | alt / alt2 |
|---|---|---|---|
| Default refit of the converged fit | 1868.410232422977, 0, 1 | identical, `sum(lpb)` identical | identical |
| Default refit of the early-stopped fit (3 iterations) | **ERROR** at the attach ("non-finite objective at `opt$par` ... inner optimisation failed") | 1868.410232422748, 1, 55/5, max gradient 1.5e-3 | identical to head |
| Refit of the converged fit from the configured start | 1868.410232424850, 0, 56, max gradient 4.9e-3 | 1868.410232422882, 0, 52, max gradient 7.4e-5 | identical to head |
| `opal_attach_fit()` of the optimum on the converged fit | 1868.410232422882 | identical | identical |

The default-start refit is identical on base and head (objective,
iterations, evaluations, gradient, complete state), as the worker reported.
The early-stopped case reproduces the bug and the fix. Base's
configured-start refit converged here (code 0, max gradient 4.9e-3), where
the worker saw code 1; that is the platform sensitivity #267 is about. In
both, head's result equals the converged optimum.

### 2. Cost and robustness trade-off

See S1 and N1. The extra start check costs no measurable time, but it makes
a refit fail where it used to succeed (narrowly: the #267 platform cases).
Proposed and tested: skip the evaluation and keep the Hessian taping. Results
are identical, the time is the same, and the failure mode is gone. Checking at
the fitted optimum or at the supplied start instead would add an evaluation
that the optimiser (at `start`) or the attach (at `opt$par`) makes anyway, and
both already report a non-finite value.

### 3. Consistency and downstream

* `opal_check()` and `opal_read(rebuild = TRUE)` rebuild the new fit through
  the stored-fit branch from its own `last_par_best`. The test's
  `opal_check(refit)` passes, and #232's reproduction passes per the worker.
* MCMC, reports, residuals and reference points use
  `opal_rtmb(x, fresh = TRUE)` on the fitted object: unchanged.
* `opal_compare()` reads stored fits: unchanged.
* `opal_globals()` is not affected. No saved-fit contract change: stored
  objects have the same fields and meaning.
* The timing-ab harness (`tests/testthat/helper-benchmark.R`, `dev/`) has no
  random effects. `dev/generate-object-portability.R` uses the fixed-effect
  fixture.
* Sandbox case studies: none uses `random =` (grep of `case-studies/`,
  `shared/`, `simulations/`).

### 4. Test integrity

* The worker's new expectations on dff254a (head's test file run against the
  base build): exactly 4 failures, lines 133, 134, 142 and 143 (the attached
  `last_par_best` and value, for the attach and the refit), as reported.
* The `opt` identities pass on base: S3.
* RE test file on head: 0 failures.

### Cherry-pick onto main

`upstream/main` 34e7515, then `8dd3186 -m 1`, `dff254a -m 1` and `e14595d`:
all apply cleanly. Installed; the RE test file plus the discriminating test
gave 65 expectations and 0 failures.

### Full suite with alt2 (S1's proposal)

Installed package, `NOT_CRAN=true`. alt2 gave 0 failures, 6 skips and 9128 passes; head gave 0 failures, 6 skips and 9127 passes (alt2's test directory also held the discriminating test). Both gave 1 error: `test-performance-gates.R` ("A/B can reuse an idle reference") stops with "Set OPAL_BENCHMARK_ROOT". It is the same on both builds and comes from running the copied test directory outside an opal checkout, not from either change.
