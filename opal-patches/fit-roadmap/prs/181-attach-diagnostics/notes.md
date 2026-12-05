# 181-attach-diagnostics

* Issue: #181 (part of #180). Issue text read from the sandbox drafts in
  `opal-patches/optimisation-diagnostics/` (`gh api` on upstream refused, 403).
* Base: `f5698b413fea89d707e50ae6f835e32b8df03984` (upstream `dev`, merge of #189)
* Upstream PR: #197 (opened 2026-12-05, head bfa162d)
* Head: `bfa162dfac03c45a54a28ec829c45d64caab0357` (fork `181-attach-diagnostics`)

## Commits

* `bfa162d` opal_attach_fit(diagnostics = ): new last argument
  `diagnostics = list()`, validated with `.opal_validate_named_list()` and
  `.opal_obj_portable()`, stored as `x$fit$diagnostics` (replaces, does not
  merge). `.opal_optimise()` passes `list(optimisation = list(n_passes,
  passes[, newton]))` through it. Roxygen, `man/opal_attach_fit.Rd`, NEWS,
  `tests/testthat/test-attach-diagnostics.R`.

## Local verification (R 4.6.2, 2026-12-05)

* `devtools::document()`: only `man/opal_attach_fit.Rd` changed, committed;
  tree clean.
* `test-attach-diagnostics.R`: 16 pass.
* Full `devtools::test()` (NOT_CRAN=true): 0 failures; skips are the
  opt-in benchmark/self-test/fresh-process tests; warnings pre-existing.
* `R CMD check --no-manual --ignore-vignettes --no-tests` (tests run
  above): 2 NOTEs, the same as on the base (hidden `.git` from building a
  worktree; `head`/`tail` globals in composition code).
* Opakapaka quickstart `opal_fit(x)` and `opal_fit(x, newton_steps = 5L)`,
  base vs this branch, installed side by side: `fit$opt` identical, pass
  evaluations (179/114, 32/23), iterations (113, 22) and the Newton record
  identical; check results unchanged (fails at 0.00577 without Newton,
  passes at 9.0e-12 with).
* No vignette touched.

## Hosted

PR #197: upstream CI pending. Smoke timing A/B expected unchanged.
