# Closing stage 1a (milestone 1) and 0.2.4

Order matters. Checked at every sweep; the user's steps are marked **U**.

## 0.2.4
- [ ] #393 with the index residuals: Gemini's points, sweep over every count, reviewer, suite, `R CMD check`; **U** second Gemini look; its points
- [ ] `release-0.2.4` fast-forwarded; NEWS, date, PR text, `gh pr edit 392` (**U**); every check read
- [ ] **U** merge 392, tag and GitHub release; the release's notes and version read afterwards
- [ ] **U** close #338, #393 and the milestone; also the milestones 0.2.1 and 0.2.3 (0 open issues, still open)
- [ ] `main-into-dev-0.2.4` rebased, reviewed, PR (**U** open, merge); DESIGN rows of 2026-12-23 and the decisions of 2026-12-24 in DESIGN section 9; version 0.2.9000; `_test-times.csv`

## Stage 1a
- [x] #379, clean-up (394), credits (396)
- [ ] `dev` green after each merge (abd9c282: green)
- [ ] #388 (after #320 is merged): Gemini's points done, review pass 1 done, the 0.1 limit on other models (user if it does not hold), reviewer, PR (**U**)
- [ ] #320: second pass done, article ready (62759fe0); PR (**U**), issue closed
- [x] Gaps of #320 and of `handover-review/report-part1.md`: all covered (`handover-review/coverage.md`)
- [ ] Pre-release: version 0.2.9001, NEWS of `dev` complete (entries of the PR drafts), PR (**U**), tag `v0.2.9001` marked as a pre-release (**U**), `R CMD check` and the articles from a clean install
- [ ] **U** issues and milestone 1 closed; board (`set-status.sh`)
- [ ] Benchmark: `bet_fit` measures a real fit (branch `benchmark-bet-fit` d9d8a597, PR **U**); short prior message (`prior-moved-message`); after the last merge into `dev` **U** dispatches the baseline refresh (hours); baseline files in a PR
- [ ] Test times after the refresh; the four slowest test files profiled (`prs/stage-1a-cleanup/notes.md`), user decides on a second PR

## Housekeeping
- [ ] DESIGN copy in `opal-patches/design-doc/` refreshed from `dev`; roadmap and status line updated
- [ ] CLAUDE.md of the sandbox: opal version and SHA of the case studies, DESIGN copy date, workflow changes
- [ ] `ORCHESTRATION.md`: rules learned in this wave in one place, old ones removed
- [ ] Side lists emptied (review questions, triages, notes "for later") into OPEN-ITEMS or issues
- [ ] Sandbox PR of the orchestrator branches (`claude/opal-milestone-1-orchestrator`, stage 1b, 0.2.4) into `main` (**U**); worker branches merged or listed
- [ ] Fork: `delete-merged-branches.sh` (**U**, fork login), list remade first; finished `tmp-*` branches looked through
- [x] epo-bet converter month; engine report and shared document corrections
- [ ] (#379 and #377 done) Finished sessions archived after their work is on a branch
- [ ] New CI reader; handover to a new orchestrator (brief, open items, this file); devlog entry of the close-out
