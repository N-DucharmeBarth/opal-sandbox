# Closing stage 1a (milestone 1) and 0.2.4

Order matters. Checked at every sweep; the user's steps are marked **U**.

## Waits for the user (after the break, from the evening of 26 December, Hawaii)
Done before the break: PRs 407, 408, 413, 414, pre-release 0.2.9001, #415, Gemini on #300 started, new 1b session started, board, baseline refresh dispatched (run 51818380145).
1. (Done 27 December: Gemini on #300, nothing blocking; fixes with the first 1b session)
2. (Done 27 December: PR 416, 0.2.9002)
3. (Done 27 December: PR 418, benchmark baseline; dev 31d9c9fb)
4. (Done 27 December: PR 419, #300 closed)
5. (Decided 27 December: keep the branch of the MCMC draws until part B of #340 is done)
6. The new 1b session asks for itself: its plan, and the TMB memory option for today's engine (#411)

## 0.2.4
- [x] #393 with the index residuals: Gemini's points, sweep over every count, reviewer, suite, `R CMD check`; **U** second Gemini look; its points
- [x] `release-0.2.4` fast-forwarded; NEWS, date, PR text, `gh pr edit 392` (**U**); every check read
- [x] **U** post the issue on the opal_mcmc() starts; its number into the release notes (known problem)
- [x] **U** merge 392, tag and GitHub release; the release's notes and version read afterwards
- [x] **U** close #338, #393 and the milestone; also the milestones 0.2.1 and 0.2.3 (0 open issues, still open)
- [x] **U** `gh workflow run pkgdown.yaml --ref main`; the site shows 0.2.4 (read on gh-pages e243c307)
- [x] `main-into-dev-0.2.4`, PR 407 merged (dev 62620643); DESIGN rows of 2026-12-23 and the decisions of 2026-12-24 in DESIGN section 9; version 0.2.9000; `_test-times.csv`

## Stage 1a
- [x] #379, clean-up (394), credits (396)
- [x] `dev` green after each merge (abd9c282, c4926d37, b5d3d735, 3a12ea7d, 62620643, c03ff47a, ca85ff29: green)
- [x] #388: PR 404 merged, issue closed
- [x] #320: article merged (PR 399), issue closed
- [x] Gaps of #320 and of `handover-review/report-part1.md`: all covered (`handover-review/coverage.md`)
- [x] #340 part A: PR 408 merged; full draws stay on `tmp-340-reference-results` until part B is done (user, 27 December)
- [x] Before the tag of the pre-release: remove the `release` trigger of `pkgdown.yaml` on `dev` (in the PR of 0.2.9001)
- [x] Pre-release (0.2.4 orchestrator, asked 2026-12-25; before #299): version 0.2.9001, NEWS of `dev` complete (entries of the PR drafts), PR (**U**), tag `v0.2.9001` marked as a pre-release (**U**), `R CMD check` and the articles from a clean install
- [ ] **U** issues and milestone 1 closed; board (`set-status.sh`)
- [x] Benchmark: `bet_fit` measures a real fit (PR 400 merged); short prior message (PR 401 merged); after #299 is merged **U** dispatches the baseline refresh (hours); baseline files in a PR (418, merged 27 December)
- [ ] Tests (user, 27 December): the seven slow tests of #300 shortened and its NEWS entry in one small PR after 419 (first 1b session); the four older slow files stay as they are. Then `_test-times.csv` refreshed from a dev run

## Handover of stage 1b
- [x] #299 merged (after the pre-release): **U**
- [x] `orchestration/opal-stage-1b/HANDOVER.md` (branch claude/opal-stage-1b-orchestrator), read; corrections sent. The present 1b session finishes #300 and closes after its merge; the new one starts with #301
- [x] OPEN-ITEMS gone through line by line, by issue (27 December); the second 1b session takes it over
- [x] Brief and one-line start text for the new top-level orchestrator; **U** starts it (25 December)
- [ ] Its first message read; old sessions archived

## Housekeeping
- [x] DESIGN copy in `opal-patches/design-doc/` refreshed from `dev`; roadmap and status line updated
- [x] CLAUDE.md of the sandbox: opal version and SHA of the case studies, DESIGN copy date, workflow changes
- [x] `ORCHESTRATION.md`: one set of rules (27 December), old ones removed
- [x] Side lists emptied (review questions, triages, notes "for later") into OPEN-ITEMS or issues
- [ ] Sandbox PR 40 (opened 28 December on the user's word; merge after opal PR 426) of the orchestrator branches (`claude/opal-milestone-1-orchestrator`, stage 1b, 0.2.4) into `main` (**U**); worker branches merged or listed
- [ ] Fork: `delete-merged-branches.sh` (**U**, fork login), list remade first; finished `tmp-*` branches looked through
- [x] epo-bet converter month; engine report and shared document corrections
- [ ] (#379 and #377 done) Finished sessions archived after their work is on a branch
- [ ] CI reader: `ci-reader.md` (how to create and use it; the second 1b session makes its own, 27 December; ours ends with this session); handover to a new orchestrator (brief, open items, this file); devlog entry of the close-out
