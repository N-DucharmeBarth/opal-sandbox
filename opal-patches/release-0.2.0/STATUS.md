# opal 0.2.0 release: status

Plan: `README.md` in this folder. The orchestrator keeps this file.

| Item | State | Branch @ head | PR | Notes |
| --- | --- | --- | --- | --- |
| W1 release-prep PR into `dev` | merged (#217, `93f05b3`); worker archived | `release-0.2.0` @ `4046229` (base `46c6456`) | | drafts on `claude/release-0.2.0` @ `f0f46b2`; check_pkgdown not run (no `quarto` R pkg) |
| Discussions decision | done: on, discussion created by user | | | |
| `dev` → `main` PR | open, one check failing; Copilot review (max) requested | `dev` @ `93f05b3` | #218 | timing-ab harness error (BASE=main lacks io_yft data); on hold until the fixes PR merges |
| Release fixes PR into `dev` (Copilot 1, 2, 4, 6 + timing-ab) | PR open, CI + Copilot | `release-0.2.0-fixes` @ `92a4555` (base `93f05b3`) | #219 | drafts merged into orchestrator branch; worker session_01DnfY2J3JJSXxuCkoVufets |
| Issues for Copilot 3, 5, 7 | drafts written; user to post | | | `issue-draft-{render-force-push,composition-pooled-bins,cessation-sd-defaults}.md` |
| `dev` level with `main` | not started | | | |
| Tag `v0.2.0` and release notes | not started | | | |

## Log

* 2026-12-08: plan written by the fit-roadmap orchestrator; upstream `dev` = `46c6456`.
* 2026-12-08: orchestrator started; fork `dev` = upstream `dev` = `46c6456` (checked). W1 worker started (Sonnet), outcome branch `claude/release-0.2.0`.
* 2026-12-08: W1 worker reported: `release-0.2.0` @ `4046229` (one commit: DESCRIPTION 0.2.0, NEWS 0.2.0 section). Checked: contains upstream `dev` `46c6456`, head matches, diff DESCRIPTION + NEWS only. Tests pass; R CMD check 2 NOTEs (pre-existing); `pkgdown::check_pkgdown()` not run (R `quarto` missing), so CI's pkgdown job is the NEWS check. Worker added #181-#183, portable checksums and #170 to the NEWS bullets (from existing NEWS). Drafts merged into the orchestrator branch. Sent user W2 step 1 command and the Discussions reminder.
* 2026-12-08: user opened the release-prep PR into `dev` (number not yet recorded; this session cannot read upstream).
* 2026-12-08: user merged #217 into `dev` (`93f05b3`, DESCRIPTION 0.2.0); fork `dev` synced to `93f05b3`; W1 worker archived. Discussions enabled and "Weekly Development Reports" discussion created by the user. `pr-draft-main.md` updated (Discussions done, #217). Sent user the `dev` → `main` command (W2 step 3).
* 2026-12-08: user opened #218 (`dev` → `main`), requested a Copilot review; one CI check failing. Started CI/review reader (Sonnet, session_01DnfY2H3LzNgK3sRm8Tu6GE): read-only, diagnose the failure, collect Copilot points, at most two reports.
* 2026-12-08: CI reader could not read upstream: `add_repo` read gives only anonymous git; `gh api` on upstream is 403 (API needs a push attach, which the Claude App cannot get for the NOAA org). Reader archived. Asked the user to paste the failing check log and the Copilot comments. Lesson for ORCHESTRATION.md: CI reader sessions no longer work; use user pastes.
* 2026-12-08: #218 checks (user paste): 9 pass, 4 pending, 1 skipped (instructions), 1 fail: `benchmark.yaml/timing-ab` (smoke A/B, HEAD = test merge, BASE = `main` 0.1.1; run 48156906180 still in progress, log not yet available). Waiting for the log: a timing gate is waivable with `performance-accepted` + `Performance rationale:`; convergence/count gates are not (see 174-multistart-count-gate).
* 2026-12-08: cause of the reader failure: it was started with the sandbox as source and `add_repo` upstream read (anonymous git only). The fit roadmap's reader had upstream as its `source_url`, which gives `gh api` read. New reader started that way (Sonnet, session_01DnfY2KUmWWFkikr9sS1rpo); user paste no longer needed.
* 2026-12-08: CI reader: #218 timing-ab (BASE `ad6ba77` = main, HEAD test merge `4422356`) fails in step "Measure interleaved BASE and HEAD timing" at case `io_yft_fn`: `data set 'io_yft_data' not found` in the BASE (0.1.1) library, then RTMB `Not compatible with requested type`. No gate ran: harness error, not waivable by `performance-accepted`. opaka cases ran. Fix location if wanted: `tests/testthat/helper-benchmark.R` `benchmark_timing_cases()` / `dev/run-benchmark-ab.R` (skip cases whose data are absent from BASE). memory, oldrel, Copilot pending. Asked the user: merge over it (recommended; one-off, `main` gets io_yft data with this merge) or fix in `dev` first.
* 2026-12-08 21:04: CI reader final report (reader archived). All checks green except timing-ab (harness error). Copilot review on #218 (7 comments):
  1. `R/opal-io.R:87` (High): re-saving an R<=4.5 assessment with an `opal_profile()` result leaves legacy identities on nested fits; on R>=4.6 they error. Recursive migration + test.
  2. `R/utils.R:3` (High): `.opal_matmul` missing from `opal_globals()` (`R/model.R`), so `opal_mcmc()` workers cannot resolve it. **Verified** by the orchestrator. One line + test.
  3. `.github/workflows/render-rmarkdown.yaml:58` (Med): force-push to `dev` makes the diff empty and skips renders. CI only.
  4. `R/opal-par-index.R:11` (Med): zero-length parameter blocks make `data.frame()` error in `opal_par_index()` / `opal_compare(parameters = TRUE)`. **Verified** (`array` has length 1 when n = 0).
  5. `R/opal-posterior.R:113` (Med): minbin/maxbin pooled rows lose the pooled tail edges; plot edges and density divisor wrong.
  6. `R/opal-sensitivity.R:129` (Med): grid checkpoint key omits `phases`, so scenarios differing only in phases reuse one fit. Key code checked: identity + control + fit_args only.
  7. `R/parameters.R:63` (Med): cessation + SD-linear growth: default SD reference lengths from the cessation curve at A1/A2, not log_L1/log_L2. Changes numeric defaults if fixed.
  Proposed to user: one fix PR into `dev` for 1, 2, 4, 6 and the timing-ab harness (skip cases whose data BASE lacks); 3, 5, 7 as issues for later (7 changes defaults, 5 is plotting).
* 2026-12-08 21:10: user decided: fix 1, 2, 4, 6 and timing-ab before merging #218; 3, 5, 7 as issues later. Started the fixes worker (opus, session_01DnfY2J3JJSXxuCkoVufets; NEWS "Bug fixes" under 0.2.0) and a Haiku session (session_01DnfY2EvJnDBG6heN2ftWd4, upstream source) to write Copilot's comments verbatim, with suggestions, to `copilot-218.md` on `claude/release-0.2.0-copilot-218`.
* 2026-12-08 21:56: fixes worker reported: `release-0.2.0-fixes` @ `819c9ff`, one commit on `93f05b3` (checked: ancestor, head matches; 13 files). Fixes 1, 2 (+ `do_dynamics`, `log1pexp`, `log_2pow_m1` also added to `opal_globals()`; the MCMC failure did not reproduce with an installed package, so completeness fix), 4, 6 (key includes phases only when set), T (skip cases whose data either library lacks; local smoke A/B vs 0.1.1 exit 0). Tests 0 failures; R CMD check 2 pre-existing NOTEs. The Haiku Copilot-dump session was blocked (add_repo to the sandbox denied) and archived; the worker used STATUS.md. Issue drafts for 3, 5, 7 written from the reader's summary. Sent user the PR and issue commands.
* 2026-12-08: user opened #219. Copilot: the `opal_globals()` coverage test calls `codetools` without declaring it. Kept the test (it found 3 more missing globals); orchestrator added `codetools` to Suggests and `skip_if_not_installed("codetools")`, pushed `92a4555` (codetools is a recommended package, already in renv.lock). Not run locally (no R here); CI verifies.
