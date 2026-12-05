# 181-attach-diagnostics

* Issue: #181 (part of #180). Issue text read from the sandbox drafts in
  `opal-patches/optimisation-diagnostics/` (`gh api` on upstream refused, 403).
* Base: `b0941d5` (upstream `dev`, merge of #196 / #195), rebased 2026-12-05;
  first pushed on `f5698b4` as `bfa162d`
* Upstream PR: #197 (opened 2026-12-05 at bfa162d; force-pushed f253066)
* Head: `f253066d7aa29d4b5e932d4541f923f1a11525be` (fork `181-attach-diagnostics`)

## Commits

* `f253066` (was `bfa162d`) opal_attach_fit(diagnostics = ): new last argument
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

## Rebase onto b0941d5 (#195 merged)

* Conflicts: \`R/opal-lifecycle.R\` (#195 split \`.opal_optimise()\` into
  steps): took \`dev\`'s file and re-applied the change; the record is now
  passed through \`opal_attach_fit(diagnostics = )\` in
  \`.opal_optimise_attach()\`. NEWS: both entries kept. \`man/\` regenerated.
* Re-verified: full \`devtools::test()\` 0 failures; \`R CMD check
  --no-manual --ignore-vignettes --no-tests\` same 2 NOTEs; Opakapaka
  quickstart (newton 0 and 5) against \`b0941d5\` installed side by side:
  \`fit\$opt\`, pass evaluations (179/114, 32/23), Newton record and the whole
  \`x\$fit\$diagnostics\$optimisation\` identical; check results unchanged.

## Hosted

PR #197: upstream CI pending. Smoke timing A/B expected unchanged.
