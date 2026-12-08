# Handover: where the fit roadmap stands

Updated by the orchestrator while the user was away (from 2026-12-05 ~22:40 UTC).
The full board is `STATUS.md`; this page is what to do on return.

## State at hand-over (22:40 UTC)

* Upstream `dev` = `c10b81e` (merge of #210); fork `dev` synced; `dev` CI green up to `daa1723`, `c10b81e` running.
* Merged: 14 PRs (#196-#198, #201-#206, #208, #210 for the roadmap; #207 weekly report).
* Closed: #180, #181, #182, #183, #185, #186, #187, #190, #191, #193, #194, #195, #200.
* Left: **#188** (PR #211; closes parent #184) and **#192** (track Y; closes parent #171).

## Your tasks on return (top first)

1. **PR #211 (#188):** green on `3f21bfa`; Copilot's one comment (the article's random-effects example started from the bundled non-zero `rdev_y` while the text said zeros) was real and is fixed in `9ec7552` (vignette only; phase 1 objective 2168.929, final fit unchanged). **CI on `9ec7552` is all green** (release FAIL 0, pkgdown builds the article, timing-ab pass). Post the reply, merge, then close the issues:
   ```bash
   gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/opal-patches/fit-roadmap/prs/188-phases-helper/reply-copilot-rdev-start.md?ref=claude/lucid-ramanujan-59i15u" > /tmp/r211.md && gh api repos/N-DucharmeBarth-NOAA/opal/pulls/211/comments/4814762293/replies -F body=@/tmp/r211.md
   ```
   ```bash
   gh issue close 188 --repo N-DucharmeBarth-NOAA/opal --comment "Done in #211, merged into dev." && gh issue close 184 --repo N-DucharmeBarth-NOAA/opal --comment "All sub-issues (#185, #186, #187, #188) merged into dev."
   ```
2. **#192 is ready to open** (`192-io-yft-minima-article` @ `7d1b0c6`, on `c10b81e`; checked by the orchestrator). A "Multiple minima" section in `io-yft-ss3-comparison.qmd` (after "How we got here"), every number from #191's stored optima, no refits: the minima table (LEN 1, AGE 2, AGE-SF 2, AGE-SF-NP's end points), objective vs B0 for every start, the likelihood components separating the minima, AGE-SF's two minima against SS3 and the truth (the second minimum's SSB is within 1.2% of SS3's, the stored fit's 14.6%), why AGE-SF-NP stops at code 1, and your full-chain vs AGE-SF-only comparison. Local: full tests 4800 pass, article renders, existing cache entries unchanged. Open it:
   ```bash
   gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/opal-patches/fit-roadmap/prs/192-io-yft-minima-article/pr-draft.md?ref=claude/fit-track-y" > /tmp/pr-192.md && gh pr create --repo N-DucharmeBarth-NOAA/opal --base dev --head N-DucharmeBarth:192-io-yft-minima-article --title "IO yellowfin article: multiple-minima section (#192)" --body-file /tmp/pr-192.md --no-maintainer-edit
   ```
   Three choices track Y made conservatively, for you to confirm in review: (a) a section of the existing article, not a new article; (b) the SSB, deviation and selectivity figures show AGE-SF's two minima only (AGE's two appear in the table and the objective and component figures); (c) the text does not say which minimum is "right": "SS3's estimate is close to opal's second minimum, which opal's likelihood, priors included, ranks lower". #192 and #211 conflict in NEWS.md only; whichever merges second gets a quick rebase. After it merges:
   ```bash
   gh issue close 192 --repo N-DucharmeBarth-NOAA/opal --comment "Done in #<PR>, merged into dev." && gh issue close 171 --repo N-DucharmeBarth-NOAA/opal --comment "All sub-issues (#191, #192) merged into dev."
   ```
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
* 02:44: #192 ready to open (`7d1b0c6`); see task 2.
* 02:50: #211 all checks green on `3f21bfa` (release FAIL 0; timing-ab pass). Copilot review requested, not yet in.
* 02:55: Copilot on #211: one low-severity comment (the random-effects example in the article starts from the bundled non-zero `rdev_y`, while the text describes zero deviations). Sent to track P to check and fix.
* 02:58: #211 Copilot comment real, fixed in `9ec7552` (vignette only); reply drafted (task 1). CI on `9ec7552` running.
* 03:13: #211 all green on `9ec7552`; ready to merge after the reply (task 1).
* 2026-12-07: user back. #211 merged (`2a41847`); #188, #184, #209 closed; #212 (#192) opened; #213 (`opal_compare()`) posted, track P on it. Remaining: #212 merge, #213 PR, then the release decision.
* 2026-12-08: all done. Roadmap, #213 and #199 merged and closed; the release continues in `opal-patches/release-0.2.0/` with a new orchestrator.
