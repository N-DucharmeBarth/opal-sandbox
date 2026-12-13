# #261 refit inner start: worker notes

Branch `261-refit-inner-start` on the fork, one commit (e14595d) on
`upstream/dev` dff254a (#260 and #271 merged). Files: `R/opal-lifecycle.R`,
`R/opal-multistart.R`, `R/opal-fit.R` (one doc sentence),
`man/opal_fit.Rd`, `tests/testthat/test-random-effect-validation.R`.

## Reproduction

Model: the #232 model (Opakapaka quickstart, `log_sigma_r` estimated,
`init_rdev_a` and `rdev_y` random). Scripts here; each case runs in its own
R process (a Laplace runtime of this model holds ~1.7 GB of tape, and the
runtime cache is never evicted: one process running all cases was killed at
12 GB).

| Case (script) | dff254a | this branch |
|---|---|---|
| Early-stopped fit (3 iterations, objective 2932.86, max abs rdev_y 1.31), then `opal_fit()` on it with the default start (`repro-refit.R`) | optimiser reaches 1868.41, attach stops: "`obj` returned a non-finite objective at `opt$par`; with random effects (...) this usually means the inner optimisation failed there." | 1868.41 attached |
| A fit stored at the start (objective 67,371, max abs rdev_y 1.11), `opal_attach_fit()` of the good optimum on it (`repro-attach.R`) | same error | 1868.41 |
| Same stored fit, `opal_fit(old, start = good optimum)` (`repro-attach.R`, `optimiser-distant-start-1.R`) | `nlminb()` stops: NA/NaN gradient evaluation (the optimiser runtime starts its inner solves from the old fit's random effects) | 1868.41, convergence 0, 1 iteration |
| Converged fit (1868.41), refit from the configured start values (`optimiser-distant-start-2.R`) | 1868.41, convergence 1, max gradient 7.2e-4 (56/6 iterations) | 1868.41, convergence 0, max gradient 7.4e-5 (52/1) |

The first row is the realistic one: continuing a fit that stopped early (or
a multistart around a poor fit) loses the result at attach. The refit's
fit check in that row fails on the branch (convergence 1, max gradient
1.5e-3), which is the optimiser's result, not the attach's; on dff254a it
never gets that far.

## Approach

Attach on an unfitted copy (the second option in the issue), and, after the
orchestrator's go-ahead on my early question, build the refit's optimiser
runtime the same way. New `.opal_refit_runtime(x)` in `R/opal-lifecycle.R`:

* fitted object with `random` set: `.opal_obj_make_runtime()` on
  `.opal_obj_unfitted(x)` (new helper, also used by `.opal_jitter_centre()`,
  which had the same code inline), `object$par` set to the fitted optimum
  so the default start is unchanged;
* otherwise (unfitted, or fixed effects): `opal_rtmb(x, fresh = TRUE)`, as
  before.

It replaces `opal_rtmb(x, fresh = TRUE)` in `opal_attach_fit()` and
`.opal_optimise()`. This covers `opal_fit(x, start = )`, `opal_fit(x)`,
`opal_multistart()` (which calls `opal_fit(x, start = )`) and
`opal_attach_fit()` on a fitted object.

Why not pass the optimiser's `env$last.par.best[env$random]` to the attach:

* it exists only inside `.opal_optimise()`; `opal_attach_fit()` called by a
  user on a fitted object would keep the old fit's random effects;
* it depends on the optimiser's path (the last improving evaluation, which
  need not be `opt$par`, and inner starts chained from evaluation to
  evaluation), which is the history dependence #232 removed;
* with the unfitted copy, the attached state is bitwise that of a newly
  constructed `MakeADFun` object evaluated at the new optimum, the same
  invariant #232 set for first fits, and the stored fit is then rebuilt
  from its own random effects (`opal_check()`, `opal_read(rebuild = TRUE)`)
  as before.

Why the optimiser runtime too: rows 3 and 4 above. A refit's optimisation is
now a first fit's from the same start (the test checks that `opt` is
identical), so `opal_multistart()` around a fit and around the unfitted
object give the same fits.

Default-start refits are unchanged (`optimiser-default-start.R`, both
builds): converged fit refit, 1868.41023242298, 1 iteration, 3 evaluations,
max gradient 7.37e-5; early-stopped fit refit, 1868.41023242275, 55/5
iterations, 133/25 evaluations, max gradient 1.52e-3; identical digits on
both builds.

Fixed-effect objects never reach the new branch (`!length(x$random)`), so
fixed-effect fits, refits and attaches are unchanged. An all-mapped random
block (`random` set, no active random effects) takes the new branch; its
evaluations are those of a fixed-effect model, so the values are the same,
only the runtime is built from the configured start.

No change to stored fits, the stored-fit branch of
`.opal_obj_make_runtime()`, objectives at any point, or the contract.

## Cost

For a refit of a fitted random-effect object only: each of the two runtimes
is built at the configured start (the start check: Hessian tape, one
Laplace evaluation and one gradient) instead of at the stored optimum (one
Laplace evaluation and its comparison with the stored fit). Measured on the
Opakapaka model, default-start refit of a converged fit: 33.7 s on dff254a,
48.6 s on the branch (both measured while the test suite ran alongside, so
noisy). First fits, fixed-effect models and the benchmark smoke models
(fixed effects) are unchanged.

One behavioural edge: a refit of a fitted random-effect object now runs the
start check at the configured start, so if that start fails the check on
some platform (#267's CI case), the refit stops there, as a first fit
would; before, it used the stored optimum and did not evaluate the start.
The stored-fit checks of the old fit (objective and state reproduce) no
longer run on the refit path; `opal_build(x)` at the top of both functions
still builds the cached runtime of `x` through the stored-fit branch.

## Tests (`test-random-effect-validation.R`, two new, small fixture, < 2 s)

1. "a refit optimises and attaches independently of the earlier fit
   (#261)": an earlier "fit" at a point shifted in `log_B0` (its stored
   random effects differ from the optimum's), then `opal_attach_fit()` of
   the optimum on it, `opal_fit(old, start = )` and `opal_fit(old)`.
   Requires the attached `last_par_best` and the attach runtime's value to
   be identical to a plain `RTMB::MakeADFun()` object's at the new point,
   the refit's `opt` to be identical to a first fit's from the same start,
   the default start to be the fitted optimum, and `opal_check()` to pass.
2. "a fixed-effect refit attaches on the fitted runtime as before (#261)".

On dff254a test 1 gives 4 failures (attached `last_par_best` and value,
for both the attach and the refit; the inner start differs by the old
fit's random effects, so the last bits differ). The `opt` identities pass
on dff254a too: on this fixture the random effects are ~1e-4 and the old
inner start does not change the optimiser's path; rows 3 and 4 of the
reproduction are the evidence for the optimiser change. A failing
end-to-end test would need the ~2 min Opakapaka random-effect fit and is
platform-sensitive (#260's CI), so it is a reproduction here, not a test.

## Verification (e14595d)

Run once on e14595d, R 4.6.2, `NOT_CRAN=true`:

* Full suite (`test_dir`, installed package): 0 failures, 0 errors,
  3 skips, 9115 passes (32 warnings, as on dff254a).
* `R CMD build --no-build-vignettes --no-manual` and `R CMD check
  --no-manual --ignore-vignettes`: 2 NOTEs, both already there
  (`.renvignore`; `head`/`tail` in the composition helpers).
* #232's `repro.R`: objective 1868.41, convergence 0, fit check passes,
  `opal_check()` passes, `opal_read(rebuild = TRUE)` 1868.41,
  `fresh$fn(opt$par)` 1868.41 (fit 136 s).
* `repro-refit.R`: refit attaches, 1868.41. `repro-attach.R`: attach of the
  good optimum 1868.41; `opal_fit(old, start = good)` 1868.41 with the fit
  check passing (63 s).
* `roxygen2::roxygenise()` changed only `man/opal_fit.Rd`.

## Merges and cherry-pick

* `git merge-tree` of e14595d with #272's branch
  (`226-elapsed-makeadfun-args`, 85f1be9): clean.
* Cherry-pick onto `upstream/main` 34e7515 after 8dd3186 (#260) and
  dff254a (#271), each `-m 1`: all three apply cleanly.
  Installed; full suite there: 0 failures, 0 errors, 3 skips, 5021
  passes.

## Open questions

* None blocking. The refit's start check at the configured start (see Cost)
  is the price of making a refit equal to a first fit; if that is unwanted
  for large models, the alternative is to skip the start check and only
  reset the inner start on a stored-fit runtime, which the stored-fit
  branch's final `last.par.best` assignment makes awkward (#232 notes).

## User command (open the PR)

```bash
cd /home/user/opal-sandbox && git fetch origin claude/opal-0.2.1-maintenance-261 && git show origin/claude/opal-0.2.1-maintenance-261:orchestration/opal-0.2.1-maintenance/prs/261-refit-inner-start/pr-draft.md | tail -n +3 > /tmp/pr-261.md && gh pr create --repo N-DucharmeBarth-NOAA/opal --base dev --head N-DucharmeBarth:261-refit-inner-start --no-maintainer-edit --title "Refits of fitted random-effect objects no longer start inner optimisations from the old fit (#261)" --body-file /tmp/pr-261.md
```

## Review round 1 (review.md on claude/opal-0.2.1-maintenance-261-review)

Rebased onto `upstream/dev` 874e8d9 (#272 and #275 merged; clean). Head
431253d = 8980073 (the rebased e14595d) + 431253d (review round).

* **S1:** `.opal_obj_make_runtime(x, silent, check = TRUE)`. With
  `check = FALSE` (unfitted branch only) it keeps the layout check, tapes the
  random-effect Hessian (`.opal_runtime_tape_hessian()`) and returns before
  any evaluation: no start check, no build-objective comparison, no reset
  needed (the runtime is a newly constructed one). `.opal_refit_runtime()`
  uses it and no longer strips `opal_start_objective`. A comment above
  `.opal_obj_make_runtime()` lists its three modes (D2). The reviewer's
  patch, as given.
* **S2:** `?opal_fit`, the PR text and NEWS now say that with `phases` the
  phases before the last still hold the random effects at the stored fit's
  values; the "same as a first fit" claim is limited to objects without
  phases. Phase code unchanged (D1 for the orchestrator).
* **S3:** the reviewer's mock test added as "a refit's optimiser starts inner
  solves from the configured random effects (#261)", extended: the start
  check is mocked to fail and must not run on a refit (this also fails on
  e14595d), and the captured inner start must differ from the old fit's.
  The non-discriminating `opt` identities are kept (cheap, and they state
  the no-phases invariant).
* **N1:** the PR's Cost paragraph now says no measurable change (the
  reviewer's 43.7 s vs 43.3 s, same peak memory) and that, with S1, nothing
  is evaluated at the configured start. My earlier 34 s/49 s figure was taken
  with the suite running alongside and is withdrawn.
* **N2:** `.opal_fit_empty()` (R/opal-object.R) used by `opal_obj()`,
  `opal_update()` and `.opal_obj_unfitted()`; same list, existing tests pass
  unchanged.
* **N3:** one paragraph in `?opal_attach_fit` (description): on a fitted
  random-effect object the inner start is the configured random effects, so
  reattaching a stored optimum can change `last_par_best` in the last digits.
* **N4:** comment reworded ("... keep the fitted runtime: without random
  effects an evaluation does not depend on earlier ones").

Verification on 431253d (R 4.6.2, `NOT_CRAN=true`, once):

* `test-random-effect-validation.R`: 67 passes, 0 failures. On dff254a: 6
  failures (the 4 attached-state expectations and the 2 inner-start ones).
* Full suite: 0 failures, 0 errors, 3 skips, 9163 passes.
* R CMD check: 2 NOTEs, both pre-existing.
* Opakapaka, one process per case, identical to e14595d to all printed
  digits: default refit of the converged fit 1868.41023242298, 1 iteration,
  3 evaluations (= dff254a); default refit of the early-stopped fit
  1868.41023242275, 55/5 iterations, attached (dff254a: error at attach);
  refit of a fit stored at the start from the optimum 1868.41023242298,
  conv 0, check passes; refit of the converged fit from the start values
  1868.41023242288, conv 0, max gradient 7.4e-5; attach of the optimum on
  the start-fit 1868.41023242288.
* #232 `repro.R`: passes (1868.41; check, `opal_check()`, rebuild, fresh fn).
* Cherry-pick onto `main` 34e7515 after 8dd3186 and dff254a (`-m 1`), then
  8980073 and 431253d: all apply; full suite there 0 failures, 5024 passes.

## Round 2 (PR #276, Copilot comment via the orchestrator)

Commit ddb1f83 on 431253d. The refit path (`check = FALSE`) called
`.opal_runtime_tape_hessian()` directly, so a taping failure escaped as TMB's
bare error. Now `.opal_runtime_tape_hessian_checked()` (R/opal-object.R):
tape; on failure `gc()` and one retry; a message if the retry succeeds
("Taping the Hessian of the random effects (...) failed once (...) and
succeeded when retried."); otherwise `.opal_stop_hessian()`, the start
check's error text (random effects named, memory remedy), now shared with
`.opal_runtime_start_check()` (its message unchanged, " at the start").
Still no objective or gradient evaluation.

Tests (two new): taping mocked to fail always on a refit -> the contextual
error from `opal_fit(x, start = )` and `opal_attach_fit()`, 2 taping
attempts; mocked to fail once -> the retry message and a refit at the same
objective (tolerance 1e-10; a refit moves the last digits). On 431253d both
error with the bare TMB message.

Verification on ddb1f83: RE test file 72 passes, 0 failures; full suite
0 failures, 0 errors, 3 skips, 9168 passes. Cherry-picked onto the main
worktree after the earlier picks: applies; RE test file there 72 passes.
R CMD check not rerun (no Rd or NAMESPACE change; internal functions only).
