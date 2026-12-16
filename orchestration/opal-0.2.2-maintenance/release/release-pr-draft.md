opal 0.2.2: maintenance release

## What this changes

Bug-fix release on top of 0.2.1 (`main` = v0.2.1, e02006d). The scientific
model contract stays `opal_model_contract_v6`: **fits saved with 0.2.0 or
0.2.1 read unchanged**, and no fitted value changes. The branch is `main`
plus the five merged fix PRs below, cherry-picked from `dev` with
`git cherry-pick -m 1 -x`, the release commit (e0cba6f: version 0.2.2, NEWS,
README), one release-only adaptation (b5898ce: the #288 at-bounds advice
no longer names `parameter_values()`, which is unreleased stage 1a work) and
the review round 1 fixes: the `status` label fix from `dev`
(`fix-check-status-label`, cherry-picked with `-x`: a failed check's
`status` reads `"check failed"`) and NEWS corrections.
Milestone: "0.2.2 maintenance". No stage 1a code is included.

## Included PRs and issues

| PR | Issue | What |
|---|---|---|
| #283 | #274 | A start check that fails in the inner optimisation checks the BLAS library and names the remedy; CI sets `OPENBLAS_CORETYPE=Haswell` on affected runners |
| #286 | #279 | The random-effect start check runs once per fit; `opal_read()` names how to recover a file with an unsupported `makeadfun_args` value |
| #290 | #270 | Bounded runtime cache (`opal.runtime_cache_size`, default 4, least recently used dropped first); new `opal_clear_cache()` |
| #292 | #288 | `opal_check()` accepts fits converged at a parameter bound, with a warning; new metrics `status`, `at_bounds`, `positive_hessian_full` |
| PR from `fix-check-status-label` (number when opened) | #288 | Follow-up: `status` reads `"check failed"` for a failed check (was `"not converged"`) |
| #315 | #284 | The BLAS check also runs after a failed Hessian test, Hessian inversion or non-finite attach objective; metric `blas` |

Behaviour changes to know about: `opal_check()` now passes a fit whose only
gradient failure is a parameter held at a bound (with warning class
`opal_converged_at_bounds`), and `opal_mcmc()` warns that such parameters'
posteriors are truncated (#288). `positive_hessian` is now the deciding
Hessian test (the full one is `positive_hessian_full`), and fit checks stored
by 0.2.1 keep their result until `opal_check()` is run again.

## NEWS

```
# opal 0.2.2

- 2026/12/16: Maintenance release (bug fixes) on top of 0.2.1. There is no
  change to the scientific model contract: it stays
  `opal_model_contract_v6`, and fits saved with 0.2.0 or 0.2.1 read
  unchanged. The fixes below are from the "0.2.2 maintenance" milestone. No
  fitted values change; `opal_check()` now accepts fits that converged at a
  parameter bound (#288), and the start check of random-effect fits runs
  fewer times (#279).

## Bug fixes

- On some CPUs, notably the Intel Xeon 6973P-C of some GitHub-hosted
  runners, the kernels Ubuntu 22.04's OpenBLAS 0.3.20 selects give wrong
  results, which made the random-effect start check fail with a Newton
  dropout (#274). When the start check fails in the inner optimisation (also
  when retried), opal now checks the BLAS library and, if it is faulty, says
  so and names the remedy (e.g. `OPENBLAS_CORETYPE=Haswell`).
- A faulty BLAS library is now also diagnosed beyond the random-effect start
  check (#284). When `opal_check()`'s Hessian test fails, a Hessian cannot be
  inverted (`get_cor_pairs()`, the MVN projection), or a random-effect fit's
  objective is not finite at attach, opal runs its BLAS check (under a
  second, only after the failure) and, if the library gives wrong results,
  names the faults and the remedy (`OPENBLAS_CORETYPE`, e.g. Haswell, or
  another BLAS library). `opal_check()` records the result in the fit metric
  `blas`.
- A random-effect fit runs the start check once: `opal_fit()` no longer
  repeats it on the optimiser and attach runtimes (a first fit: 3 before,
  now 1; `opal_profile()` with two values, e.g. 6 before, now 2), and
  `opal_jitter()` on a fitted object no longer evaluates the start (#279).
  Fits are unchanged.
- `opal_read()` of a file with an unsupported `makeadfun_args` value names
  how to recover its configuration (#279).
- opal's runtime cache keeps at most `getOption("opal.runtime_cache_size", 4)`
  RTMB runtimes and drops the least recently used first. It kept every
  runtime before, which in a long random-effect session could take several
  GB (#270). A dropped runtime is rebuilt from the same object when needed.
  New `opal_clear_cache()` drops them all.

## Behaviour changes

- `opal_check()` accepts a fit that converged at a parameter bound, as SS3
  does (#288): a parameter within a small tolerance of a bound (`1e-6` of the
  bound range, or `1e-8` of the bound's magnitude when the other bound is
  infinite) with the gradient pointing out of the bounds is held. The
  gradient criterion uses the other parameters (`max_gradient_kkt`), and the
  positive-definite Hessian test leaves out the held parameters whose
  gradient exceeds `gradient_tolerance`. The check warns (class
  `opal_converged_at_bounds`) and names them, `print()` shows them, and
  `opal_mcmc()` warns that their posteriors are truncated. Fix such
  parameters or change their bounds. New fit metrics `status`
  (`"converged"`, `"converged at bounds"` or `"check failed"`, from the
  check's result), `at_bounds` and `positive_hessian_full`; `opal_profile()`
  judges conditional fits the same way (new column `max_gradient_kkt`).
  `positive_hessian` is now the result of the Hessian test that decides the
  check (as above, without the held parameters whose gradient exceeds
  `gradient_tolerance`); the full Hessian's result is
  `positive_hessian_full`. `opal_compare()` and `opal_multistart()` still
  show `max_gradient` over all parameters, so a fit that converged at bounds
  can show a large `max_gradient` with `check_passed` TRUE. Fit checks
  stored by an earlier version keep their result; run `opal_check()` again
  to apply this rule.

## Documentation and CI

- opal's CI setup (`setup-opal-env`) checks the runner's BLAS library and,
  where OpenBLAS gives wrong results, sets `OPENBLAS_CORETYPE=Haswell` for
  the later steps (#274).
```

## Verification

- Full test suite with `NOT_CRAN=true` (inside `R CMD check`, at 966edd0 and at b5898ce): FAIL 0, WARN 32, SKIP 7, PASS 5315 (skips: development setup not in package builds 3, simulation self-tests 2, benchmarks 1, `check-blas.R` not in the tarball 1; `test-blas-check.R` run from the source tree with `testthat::test_local()`: passes) (R 4.6.2).
- `R CMD check --no-manual --ignore-vignettes` on the built tarball: 0 errors, 0 warnings, 2 NOTEs (hidden file `.renvignore`; `head`/`tail` without a visible global function definition), both already on `main` in 0.2.1.
- Bundled models with the quickstart settings (`opal_fit(x, newton_steps = 5L)`), 0.2.1 against 0.2.2 on the same machine:

| Model | Objective (both) | Max gradient (both) | Check 0.2.1 | Check 0.2.2 | `status` 0.2.2 |
|---|---|---|---|---|---|
| opal_baseline | 1622411.9663983835 | 1.427 (`log_B0` at upper bound; KKT 4.77e-11) | fails | fails, lists `log_B0` at bounds | "check failed" |
| opakapaka | 1832.4121283811 | 9.03e-12 | passes | passes | "converged" |
| io_yft | 14406.5847982760 | 1.36e-11 | passes | passes | "converged" |

  Identical objectives, gradients and pass/fail. opal_baseline fails both for
  its biology (catch) check, not a 0.2.2 change; 0.2.2 adds the #288 metrics
  and the at-bounds warning for it.
- `git diff main...release-0.2.2`: the five PRs' files plus `DESCRIPTION`,
  `NEWS.md`, `README.Rmd`, `README.md`. Each PR file is identical to `dev`
  except for stage 1a hunks that stay on `dev` (and b5898ce's text).
- Cherry-picks: no conflicts. Dry-run merge of the branch into `dev`: two
  conflicts (`R/opal-lifecycle.R`, `man/opal_check.Rd`), both b5898ce's
  hunk; `dev`'s side is kept when `main` is merged back into `dev`.

## Conflicts and resolutions

- PR 283, 286, 290, 292, 315: cherry-picked without conflicts; git
  auto-merged `_pkgdown.yml`, `NAMESPACE`, `man/opal_check.Rd` and
  `R/opal-object.R`, whose `dev` stage 1a hunks are elsewhere in those files.
- PR 292's advice text referenced `parameter_values()` (stage 1a): removed on
  the release branch (b5898ce); found by R CMD check's missing-link warning.

## Follow-up steps

1. Merge with a merge commit when CI is green.
2. Tag `v0.2.2` on the merge commit and create the GitHub release.
3. Merge `main` into `dev` (keep `dev`'s side in `R/opal-lifecycle.R` and
   `man/opal_check.Rd`).

## Numerical impact

- [x] No change to model output
- [ ] Changes model output

Fitted values are unchanged; `opal_check()`'s decision changes for fits at
bounds (#288), and random-effect fits run fewer start evaluations (#279).

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check --no-manual --ignore-vignettes`: 0 errors, 0 warnings, 2 NOTEs already on `main`)
- [x] Regression / golden-output tests unchanged; new tests for each fix
- [x] Backward compatibility considered and documented in NEWS
- [x] Roxygen documentation regenerated (only `man/opal_check.Rd` beyond the PRs', by b5898ce)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2FJBRKoxpNJwiHWd41
