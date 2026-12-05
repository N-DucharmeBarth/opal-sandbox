# 182-elapsed-time

* Issue: #182 (part of #180). Issue text from the sandbox draft
  `opal-patches/optimisation-diagnostics/issue-draft-D2-elapsed-time.md`
  (`gh api` on upstream refused, 403).
* Base: `7e6b5cf` (upstream `dev`, merge of #197 / #181; contains #195, #193, #200)
* Head: `44025744e2dc8ff2875c276dc3ead46b793fc752` (fork `182-elapsed-time`)
* Merge order: after #183 (both edit `.opal_optimise_attach()`, the
  `opal_fit()` roxygen, NEWS and `test-attach-diagnostics.R`); rebase when it merges.

## Commit

* `4402574` Store elapsed time per pass and in total:
  * `.opal_optimise()`: `elapsed <- list(passes = run$elapsed, total = ...)`
    after the polish, passed to `.opal_optimise_attach(elapsed = )`, stored
    last in `x$fit$diagnostics$optimisation`.
  * `.opal_optimise_polish()`: `newton$elapsed` around `.opal_newton_polish()`.
  * `opal_fit()` roxygen (paragraph after `start`), `man/opal_fit.Rd`, NEWS.
  * Tests: `test-elapsed-time.R` (new); `test-attach-diagnostics.R` expects
    `elapsed` in the record names; `test-fit-verbose.R`'s `fit_result()` leaves
    the times out when comparing records across verbose levels.

## Design (for the user)

* Per-pass times are #195's (`proc.time()` elapsed around each `nlminb()`),
  not timed again.
* `total`: from the start of the object path of `opal_fit()` (incl.
  `opal_update(control)`, `opal_build()`, building the RTMB objective) to
  the end of the Newton polish; excludes attaching and `opal_check()`,
  which run after the record is written. On Opakapaka: passes ~0.08 + 0.015
  s, polish ~0.17 s, total ~1.0-1.4 s (mostly building the objective). The
  alternative, total = passes + polish only, would hide build cost; #195's
  verbose "done in" line (which includes the check) is unchanged.
* Layout: `optimisation$elapsed = list(passes = <numeric, one per pass>,
  total = <numeric>)`, `optimisation$newton$elapsed` (numeric).

## Local verification (R 4.6.2, 2026-12-05)

* `devtools::document()`: `man/opal_fit.Rd` committed; tree clean.
* Targeted: elapsed-time 12, attach-diagnostics 18, fit-verbose 45,
  fit-start-jitter 105 (+1 skip), newton-polish 24 (+3).
* Full `devtools::test()` (NOT_CRAN=true): 0 failures.
* `R CMD check --no-manual --ignore-vignettes --no-tests`: same 2 NOTEs as base.
* Opakapaka vs `7e6b5cf` side by side (newton 0; newton 5; jittered start +
  newton 5): `fit$opt`, the optimisation record without the times, and
  check results identical.
* No vignette change needed (the quickstart selects named Newton fields).

## Hosted

Pending (PR not yet opened; open after #183 merges and this is rebased).
