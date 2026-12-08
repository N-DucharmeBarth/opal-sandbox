# 181-attach-diagnostics

* Issue: #181 (part of #180). Issue text read from the sandbox drafts in
  `opal-patches/optimisation-diagnostics/` (`gh api` on upstream refused, 403).
* Base: `f47eb4b` (upstream `dev`, merge of #202 / #193), rebased 2026-12-05;
  first pushed on `f5698b4` as `bfa162d`, then on `b0941d5` as `f253066`
* Upstream PR: #197 (opened 2026-12-05 at bfa162d; force-pushed f253066, then 323b565)
* Head: `323b565c44e5212946941c80ea396cfb33523c95` (fork `181-attach-diagnostics`)

## Commits

* `323b565` (was `bfa162d`, `f253066`) opal_attach_fit(diagnostics = ): new last argument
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

* Conflicts: `R/opal-lifecycle.R` (#195 split `.opal_optimise()` into
  steps): took `dev`'s file and re-applied the change; the record is now
  passed through `opal_attach_fit(diagnostics = )` in
  `.opal_optimise_attach()`. NEWS: both entries kept. `man/` regenerated.
* Re-verified: full `devtools::test()` 0 failures; `R CMD check
  --no-manual --ignore-vignettes --no-tests` same 2 NOTEs; Opakapaka
  quickstart (newton 0 and 5) against `b0941d5` installed side by side:
  `fit$opt`, pass evaluations (179/114, 32/23), Newton record and the whole
  `x$fit$diagnostics$optimisation` identical; check results unchanged.

## Rebase onto f47eb4b (#193, #185, #200 merged)

* Conflicts: `R/opal-lifecycle.R` (#193 records `optimisation$start` for a
  supplied start in `.opal_optimise_attach()`): took `dev`'s file and
  re-applied; the whole record, `start` included, now goes through
  `opal_attach_fit(diagnostics = )`, same field order (`n_passes`, `passes`,
  `start`, `newton`). NEWS: all entries kept, #181's moved to the top and
  now lists `start`. Roxygen for `diagnostics` mentions `start`. New test:
  a fit with a supplied start keeps its start record. `man/` regenerated.
* Re-verified: full `devtools::test()` 0 failures; `R CMD check --no-tests`
  same 2 NOTEs; Opakapaka quickstart against `f47eb4b` installed side by
  side, three cases (newton 0; newton 5; `start = opal_jitter(x, 2, seed =
  174)[2]` with newton 5): `fit$opt`, the whole optimisation record
  (including `start`) and check results identical; evaluations 179/114,
  32/23 (default) and 223/142, 35/20 (jittered start).

## Hosted

PR #197: upstream CI pending. Smoke timing A/B expected unchanged.
