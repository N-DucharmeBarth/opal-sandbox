# 183-gradient-kkt

* Issue: #183 (part of #180). Issue text read from the sandbox drafts
  (`gh api` on upstream refused, 403).
* Base: `f5698b413fea89d707e50ae6f835e32b8df03984` (upstream `dev`), **on top of `181-attach-diagnostics`
  (`bfa162d`)** until #181 (PR #197) merges; then rebase onto upstream `dev` (and onto
  #195 (PR #196) / #193 per the merge order).
* Head: `2d8194f0ec4a3bfcb09ad36faea097e6bccfdaff` (fork `183-gradient-kkt`)

## Commits

* `bfa162d` #181 (see its notes).
* `2d8194f` Store the gradient and a KKT-masked max gradient:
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

## Hosted

Pending. Smoke timing A/B expected unchanged (one extra `gr()` after the
optimisation; the harness's gated counts come from its own `nlminb`).
