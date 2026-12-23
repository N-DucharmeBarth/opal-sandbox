# #328 fit-check failure-path messages + #284 NEWS completion: worker brief (0.2.3 orchestrator, 2026-12-17)

Issue: upstream #328, text in `../../issue-draft-26-fit-check-failure-paths.md` (items 1-6, Proposed, Acceptance).
Base: upstream `dev` 80a27ec (PR 324 merged; `opal_read()`'s recovery hint is final). Fork branch `328-fit-check-failure-paths`. Merge order: PR 330 (#322) first, then this; #322 also edits `opal_check()` in `R/opal-lifecycle.R` (adds a warning for invalid observed catch near the biology call), so keep your edits there minimal and local to ease the rebase.
Background: the 0.2.2 release review that found these (sandbox branch `claude/opal-0.2.2-maintenance`, `orchestration/opal-0.2.2-maintenance/release/notes.md`, and `prs/284-blas-check-wider/`, `prs/279-start-check-once/`, `prs/288-converged-at-bounds/` notes).

## Decisions (proceed with them)
* Implement the issue's "Proposed" list as written. Item 6 is NEWS text only: put it in `pr-draft.md` as a separate bullet "Completes the 0.2.2 NEWS entry for #284: ...". Released NEWS sections are not rewritten; NEWS.md is not edited.
* Item 3: the recovery snippet printed by `opal_read()` must build (`opal_build()` on the result) for a built object saved with `profile`, with `integrate`, and for a legacy `opal_fit` file with unsupported `makeadfun_args`. Test each.
* Use `testthat::with_mocked_bindings` for the LAPACK/BLAS failure paths. Each new test must fail with its fix reverted (check it).
* No change to fitted values, the model contract, or passing checks.

## Rules
* Push only `328-fit-check-failure-paths` to origin (the fork). Never push elsewhere or to upstream; no NEWS.md edit. Fixes after any review go to `tmp-328-*` branches.
* Write `notes.md` (base, head, verification, decisions, design questions, the valid input each changed message path might mishandle) and `pr-draft.md` (title, body, NEWS entry) in this folder; do not commit in the sandbox.
* Run the touched test files, then the full suite once (NOT_CRAN=true, OPAL_SOURCE_ROOT set). R CMD check: `_R_CHECK_FORCE_SUGGESTS_=false R CMD check --no-manual` (quarto is unavailable here).
* No code-review skill. Do not touch milestone 1 work.
