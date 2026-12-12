# #232 random-effect re-evaluation: pre-PR review

Branch `232-random-effects-reevaluation` (fork) at c0cab64, base
`upstream/dev` 1295532. Reviewer: a separate session (Opus), report only.
Diff: `R/opal-object.R` (+20), `R/opal-fit.R` (+5),
`tests/testthat/test-random-effect-validation.R` (+48).

**Verdict: ready to open after the should-fix item (a PR text/NEWS
sentence).** 0 blocking, 1 should-fix, 4 nits, 3 design questions.

## Blocking

None.

## Should-fix

### S1. Unfitted random-effect objects now report at the configured random effects, not at the inner optimum at the start; the PR text and NEWS don't say so

`R/opal-object.R:439` and `:514` (the reset) affect every reader of
`env$last.par.best` / `env$last.par` on a fresh or cached runtime of an
**unfitted** random-effect object: `opal_report()` (`R/opal-object.R:551`),
`opal_diagnose()` (`R/opal-validation.R:27-28`), the plot helpers
(`R/plots.R:6`, `:123`, `:331`), residuals (`R/opal-residuals.R:235-237`),
posterior/reference-point helpers, and `opal_mcmc()`'s joint-sampling
initial values (`R/opal-mcmc.R:113`, `init = "last.par.best"`).

* Scenario: `x <- opal_build(small_opal_object(TRUE)); opal_report(x)`.
  Before: the report's `rdev_y` is the inner optimum at the start
  (-9e-05, 0, ...). After: the configured start (0, 0, ...). On a model like
  the issue's (start objective 67,371) the difference is large, not 1e-4.
* **Verified** (both builds, probe script; numbers above).
* Not a bug in itself: `opal_report()`'s documentation already says "the
  configured point if the object is unfitted", which now holds literally,
  and an MCMC start at the configured random effects is reasonable. But the
  PR says "Fixed-effect runtimes and the stored-fit path are unchanged" and
  "No objective value changes", which a reader will take as "no output
  changes".
* Fix: add one sentence to the PR's Change section and the NEWS entry, e.g.
  "For an unfitted random-effect object, reports, diagnostics and plots are
  now at the configured random effects rather than at their inner optimum
  for the starting values." No code change needed.

## Nits

### N1. The new error keys on the random-effect *names*, so an all-mapped random block gets the inner-optimisation message

`R/opal-fit.R:679` uses `random <- obj$env$.random` (names), not the active
random indices. With every element of the random block mapped to `NA`,
`env$random` is empty but `env$.random` is still `"rdev_y"`
(**verified** on `small_opal_object(TRUE)` with `rdev_y` all mapped: the
model has no Laplace step). A non-finite objective there would be reported
as a failed inner optimisation over `rdev_y`. Also, with active random
effects a non-finite value can still come from the fixed-effect side
(e.g. a crash penalty or a bad `opt$par`), and the message asserts the
cause. Suggest `if (length(obj$env$random) && ...)` and wording such as
"... at `opt$par`; with random effects (rdev_y) this usually means the inner
optimisation failed there." Plausible only for the misreport (needs an
all-mapped model that also returns NaN).

### N2. Stale comment in the phase code

`R/opal-phases.R:281-287` ("Not the runtime's last.par: building the
runtime runs a Laplace evaluation, which moves the random effects to their
inner optimum for the starting values") describes the pre-fix runtime. For
an unfitted object the runtime's random part is now the configured start
(and for a fitted one, the stored fit's), which is exactly what
`.opal_phase_parameters()` reads from `x`. The code is still right (it
handles tied map levels, which `last.par` would not); reword the reason or
drop the clause.

### N3. The `skip_on_cran` test costs ~57 s here, not ~45 s

Timed alone with `test_file(desc = ...)` on this container: 56.9 s (the
other two new tests: 0.3 s and 0.15 s; the whole file 65 s). Most of it is
four start-point Laplace solves in `opal_build()` + `opal_rtmb(fresh = TRUE)`
plus the two `MakeADFun` tapes. Acceptable for CI; update the number in the
notes/PR text. If it matters, building with `opal_obj()` +
`opal:::.opal_obj_make_runtime()` on an object with `build = NULL` skips
`opal_build()`'s second start evaluation.

### N4. The tests check the mechanism, not the issue's end-to-end path

Test 2 checks `fresh$fn(par)` near the optimum against a plain `MakeADFun`
object; nothing in the suite runs `opal_fit()` -> attach, `opal_check()` or
`opal_read(rebuild = TRUE)` on a random-effect model with a poor start (the
issue's suggested test). That is a fair trade (the fit is ~2 min) and the
worker's `repro.R` covers it by hand; mention in the PR that the end-to-end
path is verified by the reproduction, not by a test.

## Open question from the worker (refit of a fitted random-effect object)

**Verdict: an issue for later, not this PR, and not a bug as such.**

`opal_fit(x, start = jitter)` on a fitted `x` (and so `opal_multistart()`
around a fit, and `opal_attach_fit()` on a fitted object) builds the attach
runtime through the stored-fit branch (`R/opal-object.R:406-426`). Its inner
start for the new optimum is the old fit's random effects. That is
deterministic (a function of the object, not of evaluation history), it is
the same inner start `opal_check()` and `opal_read(rebuild = TRUE)` use, and
the optimiser runtime itself starts from the same point. Checked: on the
small fixture a refit from `opal_jitter(f)["jitter_1"]` attaches and
reproduces the objective on both builds (**verified**, trivially).

The residual risk is a multistart start that converges to a *different*
mode whose random effects are far from the old fit's: the attach evaluation
could then fail as in #232 (**plausible**, not reproduced; it needs a
multimodal random-effect model). With this PR it now fails with the clearer
inner-optimisation message and `opal_multistart()` records that start as
an error, rather than a wrong fit being kept, so nothing is silently wrong.
Suggested follow-up issue (draft by the orchestrator): in
`.opal_optimise_attach()` (`R/opal-lifecycle.R:351`), pass the optimiser
runtime's `env$last.par.best[env$random]` (already at the new optimum's
inner solution) as the attach runtime's inner start, or attach on an
unfitted copy as `.opal_jitter_centre()` does (`R/opal-multistart.R:139`).
Either is outside 0.2.1's scope.

## Design questions (DESIGN.md §2, 6, 7, 8; not blocking)

1. **History-free runtimes as an invariant (§6, §5.6).** §5.6 makes every
   process-error term a candidate Laplace random effect (stage 1b, 11b,
   state-space research track), so inner-start state will matter more.
   Should §6 invariant 1 grow a clause such as "a fresh runtime's
   evaluation at a point depends only on the object (configured or stored
   random effects), never on earlier evaluations", with
   `.opal_runtime_reset_random()` (or a successor that sets the inner start
   from `x`) as the one place that enforces it?
2. **What "the configured point" means for random effects (§5.7 outputs).**
   After this PR an unfitted random-effect report is at the joint-density
   point (configured random effects); before, it was at the Laplace point
   for the starting fixed effects. The two are different quantities. Worth
   one sentence in the outputs section, since plots of an unfitted model are
   a documented workflow.
3. **Check-time evaluations cost Laplace solves (§8.2 performance).**
   `opal_build()` evaluates the start twice (`.opal_obj_make_runtime()`'s
   finiteness check, then `build$objective`) plus a gradient, and every
   `opal_rtmb(fresh = TRUE)` repeats the check. For large random-effect
   models each is a full inner optimisation; reusing the first value for
   `build$objective` would halve it. Not for this PR.

## What I checked and found clean

* **Reset correctness against RTMB 2.0 / TMB (read from source,
  `TMB/R/TMB.R`).** RTMB uses TMB's `MakeADFun` environment. The reset
  (`last.par <- last.par.best <- par`, `value.best <- Inf`) is exactly the
  state `retape(set.defaults = TRUE)` leaves at construction (lines
  657-663). `last.par1`, `last.par2` and `last.par.ok` are only written,
  never read. `random.start` defaults to `expression(last.par.best[random])`
  and is read at each inner solve (lines 866-882). `gr()` with random effects
  re-runs the inner solve (`ff(x, order = 1)`), so it does not rely on
  `last.par` matching. `report()`/`simulate()` default to `last.par` (RTMB
  `advector.R:906`, `:922`); opal always passes a point explicitly. With
  `intern = TRUE`, `env$random` is NULL and the reset is a no-op. Only
  `opal_attach_fit()` and the stored-fit branch use `value.best`, and both
  set it to `Inf` themselves; nothing later relies on it.
* **Coverage of fresh runtimes.** Every unfitted fresh runtime goes through
  `.opal_obj_make_runtime()`'s `else` branch (reset after the check);
  `opal_build()` resets after its own `build$objective` evaluation before
  caching. Callers: `opal_attach_fit()`, `.opal_optimise()`,
  `opal_rtmb(fresh = TRUE)`, `opal_check()` (fitted: stored-fit branch),
  `opal_profile()` (`R/opal-sensitivity.R:66-72`: the candidate is unfitted
  after `opal_update()`, its `parameters` carry the fitted random effects,
  so after the reset the inner start is the fitted random effects, which is
  good), `opal_compare()`/`opal_multistart()` (via `opal_fit()`),
  `.opal_jitter_centre()` (reads only `$par`), MCMC workers (`opal_mcmc()`
  builds `opal_rtmb(x, fresh = TRUE)`; joint sampling rebuilds without
  random effects; see S1). The phase path's random-effect last phase now
  starts its inner solves from the configured random effects, consistent
  with `.opal_phase_parameters()`.
* **No random effects:** `.opal_runtime_reset_random()` returns early;
  verified the fixed-effect `value.best` stays at the build objective
  (test 1) and fixed-effect fits are unchanged.
* **All-mapped random block:** builds and fits on both builds with the same
  objective (-0.3416294); only N1's message issue.
* **Stored fits, contract v6, checksums:** no objective changes; identity
  and checksums are computed from the object, not the runtime state; the
  stored-fit branch is untouched; bundled `inst/extdata` fits are
  fixed-effect. No contract bump needed. `opal_globals()` (the objects
  shipped to MCMC workers, `R/model.R:36`): the new helper is called only on
  the R side of runtime construction, never inside the model, so workers
  need nothing new.
* **Downstream callers:** package (above); vignettes:
  `phased-estimation.qmd` fits a random-effect model from zero deviations
  (its start's inner optimum was near zero anyway; printed numbers may move
  in late digits at most, plausible, not rendered); `dev/vignettes/`
  opakapaka/bet use fixed effects; `data-raw/` has no random effects;
  sandbox case studies have no `random =` calls apart from `repro.R`.
* **timing-ab harness against an older BASE:** the harness and helpers do
  not call the new function; the smoke models are fixed-effect, so no
  timing change is expected.
* **Test integrity (run here):** with the base build (`upstream/dev`
  installed, branch's test file) the new tests give 6 failures/errors
  (lines 72, 73 twice, 103, 110), matching the worker's report; with the
  fix 0 failures. No leaks: the tests create no files and the cached
  runtimes are keyed by object identity. Timing in N3.
* **Error style:** `call. = FALSE`, backticked argument names, one
  sentence, as the sibling "does not reproduce" error.
* **Cherry-pick onto `upstream/main` 34e7515:** applies cleanly (39a4d88 in a
  throwaway worktree); installed, and `test-random-effect-validation.R`
  passes there (all 7 tests, including the `skip_on_cran` one).
* **Issue reproduction on the fix:** the worker's `repro.R` against the fix build gives
  objective 1868.41, convergence 0, fit check passes, `opal_check()`
  passes, `opal_read(rebuild = TRUE)` 1868.41, `fresh$fn(opt$par)` 1868.41;
  `opal_fit()` took 148 s here. The `nlminb` NA/NaN warning remains, as the
  worker says.
* **Full suite on the fix (`test_dir`, NOT_CRAN=true, installed package):**
  0 failures, 0 errors, 3 skips, 5548 passes, 32 warnings (the worker's
  R CMD check run counted 6 skips/5527 passes; the difference is the test
  runner, not the code).
