# opal 0.2.0 release: status

Plan: `README.md` in this folder. The orchestrator keeps this file.

| Item | State | Branch @ head | PR | Notes |
| --- | --- | --- | --- | --- |
| W1 release-prep PR into `dev` | PR open into `dev`; CI + Copilot review | `release-0.2.0` @ `4046229` (base `46c6456`) | | drafts on `claude/release-0.2.0` @ `f0f46b2`; check_pkgdown not run (no `quarto` R pkg) |
| Discussions decision | open (user) | | | |
| `dev` → `main` PR | not started | `dev` | | |
| `dev` level with `main` | not started | | | |
| Tag `v0.2.0` and release notes | not started | | | |

## Log

* 2026-12-08: plan written by the fit-roadmap orchestrator; upstream `dev` = `46c6456`.
* 2026-12-08: orchestrator started; fork `dev` = upstream `dev` = `46c6456` (checked). W1 worker started (Sonnet), outcome branch `claude/release-0.2.0`.
* 2026-12-08: W1 worker reported: `release-0.2.0` @ `4046229` (one commit: DESCRIPTION 0.2.0, NEWS 0.2.0 section). Checked: contains upstream `dev` `46c6456`, head matches, diff DESCRIPTION + NEWS only. Tests pass; R CMD check 2 NOTEs (pre-existing); `pkgdown::check_pkgdown()` not run (R `quarto` missing), so CI's pkgdown job is the NEWS check. Worker added #181-#183, portable checksums and #170 to the NEWS bullets (from existing NEWS). Drafts merged into the orchestrator branch. Sent user W2 step 1 command and the Discussions reminder.
* 2026-12-08: user opened the release-prep PR into `dev` (number not yet recorded; this session cannot read upstream).
