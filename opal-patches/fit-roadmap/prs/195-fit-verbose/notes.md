# #195 `opal_fit(verbose = )`: notes

* Fork branch: `N-DucharmeBarth/opal@195-fit-verbose`
* Upstream PR: N-DucharmeBarth-NOAA/opal#196 (head a4c4ebf)
* Base: `f5698b413fea89d707e50ae6f835e32b8df03984` (upstream `dev`, merge of #189)
* Head: `a4c4ebfd0b34b04dcb4fe54d5fa57a3c060d6792`
* Issue text: the upstream issue API was refused in this session (upstream is
  not attached; read access is git-only), so the work follows
  `opal-patches/fit-verbosity/issue-draft-fit-verbosity.md`.

## Commits

1. `6abe2e5` Split `.opal_optimise()` into named steps:
   `.opal_optimise_check_args()`, `.opal_optimise_start()`,
   `.opal_optimise_passes()`, `.opal_optimise_polish()`,
   `.opal_optimise_attach()`. Same calls in the same order; no change in
   behaviour.
2. `a4c4ebf` `verbose` (default `getOption("opal.verbose", 0L)`; 0, 1, 2,
   or TRUE/FALSE): `message()` lines per pass, polish and end (level 1);
   `nlminb` `trace = 1` for the call (unless `control$trace` is set) and
   RTMB's inner trace on the transient object (`env$silent`, `tracemgc`,
   `inner.control$trace`, the three switches of TMB's `beSilent()`) at level 2.
   Per-pass elapsed time measured and returned by `.opal_optimise_passes()`
   (`$elapsed`) for #182; not stored. NEWS entry, `man/opal_fit.Rd`, tests in
   `tests/testthat/test-fit-verbose.R`.

Per-pass max gradient: taken from the last `gr()` call that `nlminb()` made
when that was at the returned point (a wrapper records it; installed only at
`verbose >= 1`), so it costs no evaluation. If not, it is evaluated for
fixed-effect models and shown as `n/a` for random-effect models. On the
Opakapaka quickstart with `n_passes = 4`, all 4 passes used the recorded
gradient (0 fallbacks); pass 2's value (5.77e-03) equals `opal_check()`'s.

## Local verification (R 4.6.2, roxygen2 8.1.1, this container)

* `devtools::document()`: only `man/opal_fit.Rd` changed, committed;
  `git status --porcelain` empty.
* Default path unchanged: Opakapaka quickstart (`opaka_quickstart_inputs()`,
  `opal_obj()`), `opal_fit(x)` and `opal_fit(x, newton_steps = 5L)`, with
  base `f5698b4`, commit 1, and commit 2 at `verbose = 0, 1, 2` installed in
  separate libraries: `fit$opt` (objective 1832.41212839071, evaluations
  32/23 on the last pass), all passes, Newton record (2 steps, objective
  1832.41212838113), `x$control`, check result and max gradient are
  `identical()` across all five runs.
* `devtools::test(filter = "fit-verbose")`: all passed, no failures.
* Full `devtools::test()`: 0 failed, 0 errors, 4 skipped, 4061 passed.
* `R CMD check --no-manual --ignore-vignettes`: 2 NOTEs, both already on
  `dev` (hidden `.renvignore`; `head`/`tail` without `utils::`); tests OK.
* No vignette touched (vignettes keep the default, silent).

## Hosted results

(to fill once the PR is open: upstream CI run ids, smoke timing A/B)
