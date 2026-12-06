# Handover: where the fit roadmap stands

Updated by the orchestrator while the user was away (from 2026-12-05 ~22:40 UTC).
The full board is `STATUS.md`; this page is what to do on return.

## State at hand-over (22:40 UTC)

* Upstream `dev` = `c10b81e` (merge of #210); fork `dev` synced; `dev` CI green up to `daa1723`, `c10b81e` running.
* Merged: 14 PRs (#196-#198, #201-#206, #208, #210 for the roadmap; #207 weekly report).
* Closed: #180, #181, #182, #183, #185, #186, #187, #190, #191, #193, #194, #195, #200.
* Left: **#188** (PR #211; closes parent #184) and **#192** (track Y; closes parent #171).

## Your tasks on return (top first)

1. **PR #211 (#188):** being rebased (NEWS only) by track P; the orchestrator reports when it is green. Merge it, then:
   ```bash
   gh issue close 188 --repo N-DucharmeBarth-NOAA/opal --comment "Done in #211, merged into dev." && gh issue close 184 --repo N-DucharmeBarth-NOAA/opal --comment "All sub-issues (#185, #186, #187, #188) merged into dev."
   ```
2. **#192:** track Y is writing a "Multiple minima" section in `io-yft-ss3-comparison.qmd` from #191's stored results. When its branch is ready, the orchestrator adds the open-PR command below.
3. **Decide the release** (see `after-roadmap-main-release.md`): merge `dev` into `main`, and the version. Recommendation: 0.2.0, because `main` (0.1.1) has never had the scientific contract v6 change (saved v5 fits must be refitted) or the new fitting API.
4. **Housekeeping (any time, as N-DucharmeBarth on the fork):** delete `tmp-191-io-yft-run`, `tmp-207-copilot-fix`, and the merged PR branches (`181-attach-diagnostics`, `182-elapsed-time`, `183-gradient-kkt`, `185-phases-store`, `186-phases-fixed`, `187-phases-random`, `193-fit-start-jitter`, `194-multistart`, `195-fit-verbose`, `200-chol-eigen-fallback`, `191-io-yft-multistart`); keep `188-phases-helper` until #211 merges.
5. **Upstream issues:** close #209 (done in #207); decide #199 later (Opakapaka's lower minimum).
6. **Sandbox:** merge the orchestrator branch into the sandbox's `main` when you want STATUS and the notes there:
   ```bash
   gh pr create --repo N-DucharmeBarth/opal-sandbox --base main --head claude/lucid-ramanujan-59i15u --title "Fit roadmap: status and PR records" --body "STATUS.md, handover, per-PR notes and drafts for opal #181-#195, #200, and the PR #207 review."
   ```

## Log while away

(newest last; the orchestrator appends here)

* 22:40: handover written; release analysis in `after-roadmap-main-release.md`.
* 02:37 (06 Dec): `dev` `c10b81e` all green (R-CMD-check, pkgdown with the regenerated IO yellowfin files, coverage). #211 not yet re-pushed (track P finishing verification after container restarts); #192 in its final tests and render (track Y).
* 02:38: #211 rebased onto `c10b81e` (`3f21bfa`, NEWS only; tests, check, article OK). CI running.
