# #232 random-effect re-evaluation: worker notes

Branch `232-random-effects-reevaluation` on the fork, from `upstream/dev`
1295532. One commit (c0cab64). It cherry-picks cleanly onto `upstream/main`
34e7515 (checked in a throwaway worktree), and it uses nothing from
milestone 1.

## Reproduction (issue text, `repro.R` here)

`repro.R` runs `opal_fit()` on the Opakapaka quickstart model with
`log_sigma_r` estimated and `init_rdev_a`, `rdev_y` random, then runs
`opal_check()`, `opal_save()` + `opal_read(rebuild = TRUE)`, and
`fresh$fn(opt$par)` on a fresh runtime.

* Before (installed opal 0.2.0, `02a0ad2`): `opal_fit()` stops with
  "`obj` does not reproduce `opt$objective` at `opt$par`." after 103 s.
* After (this branch): objective 1868.41, convergence 0, fit check passes,
  `opal_check()` passes, `opal_read(rebuild = TRUE)` gives 1868.41, and
  `fresh$fn(opt$par)` = 1868.41, which was NaN before. The fit took 138 s
  including the fit check. The 103 s run stopped before its check, so the
  two times can't be compared.

The `NA/NaN function evaluation` warning from `nlminb` remains in both
runs. It comes from the optimiser's own trial steps and is not part of this
issue.

## Mechanism (confirmed in TMB's source)

RTMB uses TMB's `MakeADFun` machinery. The default is
`random.start = expression(last.par.best[random])`. A Laplace evaluation of
order 0 with a finite value below `value.best` sets `last.par.best` to the
evaluated point, including the inner optimum of the random effects.
`.opal_obj_make_runtime()` evaluates `fn(par)` at the start for the
finiteness check, and `opal_build()` evaluates it once more for
`build$objective`. After that, the next evaluation starts its inner Newton
from the start's inner optimum. For the reproduction, that is objective
67,371 with extreme deviations, and the evaluation at the optimum returns
NaN. `opal_attach_fit()` sets `value.best <- Inf` but not `last.par.best`,
so the bad inner start stayed.

## Fix chosen

* New `.opal_runtime_reset_random(object)` in `R/opal-object.R`. For a
  runtime with random effects, it sets `env$last.par.best` and
  `env$last.par` to `env$par` (the configured full start) and
  `env$value.best` to `Inf`. Fixed-effect runtimes are not changed.
* It is called at the end of the unfitted branch of
  `.opal_obj_make_runtime()` (after the finiteness and build-objective
  checks), and in `opal_build()` after its `build$objective` evaluation, so
  the cached runtime is also reset.
* After the reset, a fresh runtime's next evaluation is exactly that of a
  newly constructed RTMB object (the issue's `plain$fn(opt$par)` = 1868.41).
  This covers every fresh-runtime path for an unfitted object:
  `opal_attach_fit()`, the optimiser runtime in `.opal_optimise()`, and
  `opal_rtmb(fresh = TRUE)`.
* The stored-fit branch is unchanged. It is built from `x$fit$parameters`,
  so its inner start is already the fitted random effects. It evaluates the
  stored optimum and then sets `last.par.best` to the stored
  `last_par_best`, which reports and checks depend on. `opal_check()` and
  `opal_read(rebuild = TRUE)` on a fitted object take this path. Before the
  fix they were not affected for a fitted object; the failure was at
  attach. The reproduction runs both successfully.
* Clearer error: in the legacy `opal_fit(data, obj, opt)` constructor, used
  by `opal_attach_fit()`, a non-finite objective at `opt$par` on an object
  with random effects now stops with "`obj` returned a non-finite objective
  at `opt$par`: the inner optimisation over the random effects (...) failed
  there." instead of "does not reproduce". There is no retry.
* Not done: passing the optimiser runtime's random effects into the attach
  runtime. After the reset it isn't needed, and the attach evaluation now
  matches a plain `MakeADFun` object, which is what the stored fit records
  and what a rebuild reproduces.

## Contract and stored fits

There is no numerical change to any objective, so no contract bump. The
bundled fits in `inst/extdata` all have no random effects (checked:
`length(x$random) == 0` for every `.rds`), and the fixed-effect and
stored-fit paths are unchanged. The golden Opakapaka, atomic-matmul
stored-fit and Hessian tests pass in the full suite (below).

## Tests (`tests/testthat/test-random-effect-validation.R`, three new)

1. A fresh and a cached runtime of `small_opal_object(TRUE)` have
   `last.par.best == par` and `value.best == Inf`. A fixed-effect runtime
   keeps `value.best` at the build objective. This is fast.
2. `skip_on_cran()`, about 50-57 s (49 s here after the review round, 57 s in the review). The Opakapaka random-effect object from the
   issue is built, a fresh runtime is evaluated at the bundled fixed-effect
   fit's estimates (near the random-effect optimum), and the result must
   equal a plain `RTMB::MakeADFun` object's value (1869.46). It gave NaN
   before the fix. This is the issue's failure without the ~2 min fit.
3. The legacy constructor reports a NaN objective on a random-effect object
   as a failed inner optimisation.

With the R changes reverted (package installed from a stash), all three
fail: 6 failures (tests 1 and 2 fail on the state and NaN, test 3 on the
message). With the fix: 0 failures, 34 passes in the file.

I couldn't get the small two-year fixture to give NaN: its inner state at
the start is about 0.002 from zero. So the real NaN regression uses
Opakapaka (test 2, `skip_on_cran`), and the fast test checks the state
directly.

## Full verification

`R CMD build --no-build-vignettes --no-manual` and `R CMD check --no-manual
--ignore-vignettes` (as in opal's R-CMD-check.yaml) with `NOT_CRAN=true`,
R 4.6.2, run once on c0cab64. Status: 2 NOTEs, both already present before
this branch and in files it doesn't touch:

* the hidden file `.renvignore`;
* "no visible global function definition for head/tail" in the composition
  helpers.

The full test suite gave `[ FAIL 0 | WARN 32 | SKIP 6 | PASS 5527 ]`.
Nothing was rendered, because no docs changed.

## Timing

The reset adds no tape work. For random-effect objects only, the first
evaluation of the optimisation now starts its inner Newton from the
configured start instead of from the already-converged start inner optimum,
which costs one inner solve. Fixed-effect models are unchanged. The
benchmark smoke models are fixed-effect (no `random`), so no smoke timing
change is expected. The PR's benchmark A/B will confirm this.

## Open questions

* A refit of an already-fitted random-effect object (e.g. `opal_fit(x,
  start = jitter)`, multistart) attaches through the stored-fit branch. The
  attach runtime then first evaluates the old optimum, and the new optimum's
  inner start is the old fit's random effects. That is a known point, not
  arbitrary history, so I left it alone. Resetting there too would mean
  resetting after the stored-fit check and then restoring `last.par.best`
  for reports, which is a larger change than 0.2.1 needs.

## User command (open the PR)

```bash
cd /home/user/opal-sandbox && git fetch origin claude/opal-0.2.1-maintenance-232 && git show origin/claude/opal-0.2.1-maintenance-232:orchestration/opal-0.2.1-maintenance/prs/232-random-effects-reevaluation/pr-draft.md | tail -n +3 > /tmp/pr-232.md && gh pr create --repo N-DucharmeBarth-NOAA/opal --base dev --head N-DucharmeBarth:232-random-effects-reevaluation --no-maintainer-edit --title "Fix random-effect fits failing with \"does not reproduce opt\$objective\" (#232)" --body-file /tmp/pr-232.md
```

## Review round 1 (review.md on claude/opal-0.2.1-maintenance-232-review)

Commit ab5e948 on top of c0cab64. The changes, by review item:

* **S1:** the PR text and NEWS now say that, for an unfitted random-effect
  object, reports, diagnostics, plots and the MCMC joint-sampling start are
  at the configured random effects. The "no objective value changes" line
  is replaced by "the objective at any given point is unchanged".
* **N1:** the message is keyed on `length(obj$env$random)` (active random
  effects) and reworded to "...; with random effects (...) this usually
  means the inner optimisation failed there." The test is updated and
  passes.
* **N2:** reworded the comment in `R/opal-phases.R` (`.opal_phase_parameters()`).
* **N3/N4:** the test timing is updated. The PR now says the end-to-end path
  is verified by `repro.R`, not by a test.
* **Open question:** left out; the PR text says "follow-up issue to be
  posted".

Verification on ab5e948: `test-random-effect-validation.R` gives 7 tests and
0 failures (the Opakapaka test took 49 s). Full suite (`test_dir`, NOT_CRAN=true, installed package): 0 failures, 0 errors, 3 skips, 5548 passes, the same as the review's run.

## Round 2 (PR #260 CI and the user's outside review)

Commit 8fbe487 on top of ab5e948.

**A. CI failure (`ubuntu-22.04 (release)`).** The Opakapaka test stopped in
`opal_build()` with "Initial objective or gradient is not finite". That
check is in `.opal_obj_make_runtime()` and runs before any code this PR
changes: the reset comes after it. The same check is in 0.2.0 at the same
place. So the failure was not caused by the fix. The issue's model
(`log_sigma_r` estimated) at the quickstart start (objective ~67,371, with
the inner solve at extreme deviations) is non-finite in the objective or
the gradient on that runner, but finite here (R 4.6.2, conda-forge
OpenBLAS). Users on such a platform can hit the start-check failure for
this model from this start, as in 0.2.0. It needs a better start (e.g. the
fixed-effect estimates, as the opal-documentation vignette now does). This
platform dependence at extreme starts is outside this PR. A NaN-based
regression test at that start can't be made platform-robust, so I dropped
it.

The replacement test uses the small fixture and needs no NaN. An unfitted
random-effect object gets the fitted point through `opal_attach_fit(x,
list(par, objective, convergence = 0L), check = FALSE)`, and the test
requires the attached `last_par_best` and the fresh runtime's objective to
be *identical* to those of a newly constructed `RTMB::MakeADFun()` object
with the same runtime data. With the fix, both run the same inner Newton
from the same start, so they match bitwise. Reverted, the inner start is
the start check's inner optimum (about 0.002 away), and the results differ
in the last bits. Checked: it fails on the reverted build and passes with
the fix. It takes 0.2 s and has no `skip_on_cran`.

**B. Outside review.**

1. `opal_build()` now takes the start objective from
   `.opal_obj_make_runtime()`'s check (an `opal_start_objective`
   attribute, removed before the runtime is cached or returned), with a
   fallback evaluation if it is absent. There is no second evaluation and
   no second reset.
2. Test 1 also checks `last.par` and the build objective. There is a new
   all-mapped `rdev_y` test: the reset is a no-op, `value.best` stays
   finite, and a NaN at attach gives "does not reproduce". The regression
   test goes through `opal_attach_fit()`.
3. The reset also sets `last.par1` and `last.par2` to `par` and
   `last.par.ok` to `NULL` (each only if present).
4. Not applicable: the Opakapaka test that read the bundled fit is gone.
5. The message names `unique(names(obj$env$par[obj$env$random]))`.
6. The PR text covers jittered/multistart starts and the last phase of a
   phased fit.

Verification on 8fbe487:

* `test-random-effect-validation.R`: 8 tests, 0 failures, each under 1 s.
  With the R changes reverted, tests 1 and 2 fail (state, then the bitwise
  attach comparison) and the message test fails.
* Full suite (`test_dir`, NOT_CRAN=true): 0 failures, 0 errors, 3 skips,
  5557 passes.
* `repro.R`: objective 1868.41, fit check passes, `opal_check()` passes,
  `opal_read(rebuild = TRUE)` gives 1868.41. The fit took 127 s, against
  138 s in round 1: one fewer start Laplace solve per build, plus run-to-run
  noise.
