# 182-elapsed-time

* Issue: #182 (part of #180). Issue text from the sandbox draft
  `opal-patches/optimisation-diagnostics/issue-draft-D2-elapsed-time.md`
  (`gh api` on upstream refused, 403).
* Base: `ca00631` (upstream `dev`, merge of #204 / #183); first written on `7e6b5cf`
  (`4402574`, `dbf54a2`)
* Upstream PR: #205 (opened 2026-12-05 at 8ec4686; merged as cb21045)
* Head: `8ec46862f0e5e4434601a5203a2983af44465ffd` (fork `182-elapsed-time`)
* Last sub-issue of #180 (close #180 with it).

## Commit

* `0485a73` (was `4402574`) Store elapsed time per pass and in total:
  * `.opal_optimise()`: `elapsed <- list(passes = run$elapsed, total = ...)`
    after the polish, passed to `.opal_optimise_attach(elapsed = )`, stored
    last in `x$fit$diagnostics$optimisation`.
  * `.opal_optimise_polish()`: `newton$elapsed` around `.opal_newton_polish()`.
  * `opal_fit()` roxygen (paragraph after `start`), `man/opal_fit.Rd`, NEWS.
  * Tests: `test-elapsed-time.R` (new); `test-attach-diagnostics.R` expects
    `elapsed` in the record names; `test-fit-verbose.R`'s `fit_result()` leaves
    the times out when comparing records across verbose levels.

* `8ec4686` (was `dbf54a2`) Store the build time separately (user's decision, option (c)):
  `elapsed$build`, everything before the first pass; docs say what each
  time covers; tests check build + sum(passes) + newton <= total (1e-2 s
  tolerance for proc.time() rounding).

## Design (decided 2026-12-05: option (c))

* Per-pass times are #195's (`proc.time()` elapsed around each `nlminb()`),
  not timed again.
* `total`: from the start of the object path of `opal_fit()` (incl.
  `opal_update(control)`, `opal_build()`, building the RTMB objective) to
  the end of the Newton polish; excludes attaching and `opal_check()`,
  which run after the record is written. On Opakapaka: passes ~0.08 + 0.015
  s, polish ~0.17 s, total ~1.0-1.4 s (mostly building the objective). The
  alternative, total = passes + polish only, would hide build cost; #195's
  verbose "done in" line (which includes the check) is unchanged.
* Decision: keep `total` (start of the object path to the end of the polish,
  build included) and also store `build` separately.
* Layout: `optimisation$elapsed = list(build = <numeric>, passes = <numeric,
  one per pass>, total = <numeric>)`, `optimisation$newton$elapsed` (numeric).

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

## Verification of the build-time commit

* Targeted: elapsed-time 13, attach-diagnostics 18, fit-verbose 45.
* Full `devtools::test()` 0 failures; `R CMD check --no-tests` same 2 NOTEs.
* Opakapaka vs `7e6b5cf`: `fit$opt`, record without times, check results
  identical. Times (s), e.g. newton 5: build 0.943, passes 0.077 + 0.014,
  newton 0.170, total 1.204 (sum of parts = total to the ms).

## Rebase onto ca00631 (#183 merged)

* Took `dev`'s `R/opal-fit.R`, `R/opal-lifecycle.R`, NEWS and
  `test-attach-diagnostics.R` and re-applied the first commit; the second
  conflicted on one line (the `.opal_optimise_attach()` call), resolved by
  hand. The record keeps #183's gradient fields and appends `elapsed` last
  (n_passes, passes, [start], [newton], gradient, max_gradient,
  max_gradient_kkt, kkt_masked, elapsed). `opal_fit()` docs: #183's record
  paragraph, then the elapsed paragraph. `test-gradient-kkt.R`'s exact
  record names gain `elapsed`. `man/` regenerated.
* Re-verified: full `devtools::test()` 0 failures; `R CMD check --no-tests`
  same 2 NOTEs; Opakapaka vs `ca00631` (newton 0; newton 5; jittered start +
  newton 5): `fit$opt`, the record without times and check results
  identical; build + passes + newton = total to the ms.

## Hosted

PR #205 merged into upstream `dev` as `cb21045` (branch head `8ec4686`
unchanged), 2026-12-05. #182 and parent #180 closed by the user.
