# 183-gradient-kkt

* Issue: #183 (part of #180). Issue text read from the sandbox drafts
  (`gh api` on upstream refused, 403).
* Base: `7e6b5cf` (upstream `dev`, merge of #197 / #181). Previously stacked
  on #181.
* Upstream PR: #204 (opened 2026-12-05 at c28038c; merged as ca00631)
* Head: `c28038c37df30f8b36ffd553bb99fce16f51b476` (was `2d8194f` on f5698b4, `443995e` on b0941d5, `6bc16ed` on 323b565) (fork `183-gradient-kkt`)

## Commits

* `c28038c` Store the gradient and a KKT-masked max gradient:
  * `.opal_kkt_held()`: the held-at-bound rule (within 1e-8 of a bound, gradient
    outward), now shared with `.opal_newton_polish()` (same rule and tolerance).
  * `.opal_kkt_gradient()`: `max_gradient`, `max_gradient_kkt` (0 if all
    masked), `kkt_masked` (expanded names, `name[i]`).
  * `.opal_optimise()`: one `gr()` at the final point; stores `gradient`
    (named like `opt$par`), `max_gradient`, `max_gradient_kkt`, `kkt_masked`
    in `x$fit$diagnostics$optimisation`.
  * `opal_check()`: metrics gain `max_gradient_kkt`, `kkt_masked` (after
    `max_gradient`); pass/fail still on `max_gradient`.
  * Roxygen for `opal_check()` and `opal_fit()` (the optimisation record),
    `man/`, NEWS, `tests/testthat/test-gradient-kkt.R`; #181's test relaxed to
    check the first fields' names only.

## Design choices (accepted by the user, 2026-12-05)

* Also stores the raw `max_gradient` in the record (the issue lists the
  gradient and the masked value; the raw max is one `max()` and saves readers
  recomputing it). Kept.
* `kkt_masked` uses expanded names (`rdev_y[3]`, as in the bounds) so each
  masked element is identified; `gradient` is named exactly like `opt$par`
  (repeated names for vector parameters), as the issue says. Kept.
* The bound tolerance is absolute (1e-8), shared with the Newton polish. Kept.

## Local verification (R 4.6.2, 2026-12-05)

* `devtools::document()`: `man/opal_check.Rd`, `man/opal_fit.Rd` committed; tree clean.
* `test-gradient-kkt.R` 31 pass, `test-attach-diagnostics.R` 16,
  `test-newton-polish.R` 24 (+3 NOT_CRAN skips when run without NOT_CRAN; run
  in the full suite).
* Full `devtools::test()` (NOT_CRAN=true): 0 failures.
* `R CMD check --no-manual --ignore-vignettes --no-tests`: same 2 NOTEs as base.
* Opakapaka quickstart, base vs this branch: `fit$opt` identical, pass
  evaluations and iterations identical, Newton record identical, check
  results unchanged. Stored record: 127 gradient components, nothing at a
  bound so `max_gradient_kkt == max_gradient` (0.00577 without Newton,
  9.0e-12 with).
* The synthetic bound test uses a tight check tolerance (1e-5): the small
  fixture is flat in `log_B0` (gradient 1.5e-4 at 0.3 above the optimum).

## Rebase onto f253066 (#181 rebased onto b0941d5, #195 merged)

* Conflicts: new helpers next to #195's `.opal_optimise_report_end()` (kept
  both); `opal_fit()` roxygen (kept #195's `verbose` paragraph and this
  record paragraph); NEWS (all entries). The gradient code moved into
  #195's `.opal_optimise_attach()`, which now takes `object` (its one caller
  updated). `man/` regenerated.
* Re-verified: full `devtools::test()` 0 failures (includes #195's verbose
  tests); `R CMD check --no-tests` same 2 NOTEs; Opakapaka quickstart (newton
  0 and 5) vs `b0941d5`: `fit$opt`, evaluations, Newton record and the
  existing record fields identical; check results unchanged; new fields:
  max_gradient = max_gradient_kkt (0.00577 / 9.0e-12), nothing masked.

## Rebase onto 323b565 (#181 on f47eb4b: #193, #185, #200 merged)

* Took #181's side of `R/opal-lifecycle.R`, `R/opal-fit.R` and NEWS and
  re-applied this commit: helpers placed before #200's `.opal_chol()`; the
  Newton polish keeps #200's `.opal_hessian_pd()` and uses `.opal_kkt_held()`;
  `.opal_optimise_attach()` takes `object` alongside #193's `start`; the
  `opal_fit()` record paragraph follows #193's `start` paragraph and lists
  `start`. #181's new start test checks the first four names only.
* Re-verified: targeted tests (gradient-kkt 30, attach-diagnostics 18,
  hessian-pd 33+1 skip, newton-polish 24+3, fit-start-jitter 105+1); full
  `devtools::test()` 0 failures; `R CMD check --no-tests` same 2 NOTEs;
  Opakapaka vs `f47eb4b` (newton 0; newton 5; jittered start + newton 5):
  `fit$opt`, existing record fields (incl. `start`) and check results
  identical; new fields appended (record order n_passes, passes, [start],
  [newton], gradient, max_gradient, max_gradient_kkt, kkt_masked); nothing
  masked, max_gradient_kkt = max_gradient (0.00577, 9.0e-12, 1.5e-11).

## Rebase onto 7e6b5cf (#181 merged)

* Clean; #181's commit dropped out. The tree of `c28038c` is identical to the
  verified `6bc16ed` (upstream `dev` is `323b565` merged), so the
  verification above holds unchanged.

## Hosted

PR #204 merged into upstream `dev` as `ca00631` (branch head `c28038c`
unchanged), 2026-12-05; #183 closed by the user. Smoke timing A/B expected unchanged (one extra `gr()` after the
optimisation; the harness's gated counts come from its own `nlminb`).
