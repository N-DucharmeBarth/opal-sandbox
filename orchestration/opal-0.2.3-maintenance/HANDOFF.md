# Handoff: orchestrator for opal 0.2.3 maintenance

You are the orchestrator for the **"0.2.3 maintenance"** milestone of opal (upstream `N-DucharmeBarth-NOAA/opal`). The wave 3 orchestrator of milestone 1 (session_01DnfY2KFsN352tQp3kpf3R6) runs in parallel. Your work must not collide with it.

## Read first
* `CLAUDE.md`, `devlog/README.md` and `devlog/INDEX.md` (sandbox `main`).
* `opal-patches/ORCHESTRATION.md`.
* On sandbox branch `claude/opal-milestone-1-orchestrator`, in `orchestration/opal-milestone-1/README.md`, the sections:
  * "Review tiers";
  * "Contract sweep and fuzz tests";
  * "PR tracking (option B)";
  * "No Copilot until the quota resets";
  * "Workflow refinements".
  These rules apply to you too.
* The 0.2.2 release plan: `orchestration/opal-0.2.2-maintenance/README.md`, "Release plan" (branch `claude/opal-0.2.2-maintenance`), and the devlog entry `2026-12-17-opal-0.2.2-released.md`.

## Scope, in this order
1. **#322: biology check of invalid observed catch.** The issue text is `orchestration/opal-milestone-1/issue-draft-25-biology-check-invalid-catch.md` (orchestrator branch). It is small and self-contained in `R/opal-validation.R`, and does not overlap any open PR. Start it now.
2. **#328: failure-path messages from the 0.2.2 release review, plus the NEWS completion for #284.** The issue text is `issue-draft-26-fit-check-failure-paths.md` (same place). It touches `R/opal-lifecycle.R`, `R/opal-mcmc.R` and `R/opal-io.R`. **Start it only after upstream PR 324 (#321) has merged into dev:** PR 324 changes `opal_read()`'s recovery hint in `R/opal-io.R`. Base it on dev after that merge.
3. **The 0.2.3 release,** if both merge in time. Follow the 0.2.2 release plan:
   * a branch from main with the merge commits cherry-picked (`git cherry-pick -m 1 -x`);
   * the release commit (version, NEWS, README);
   * an over-arching review;
   * the release PR;
   * the GitHub release, with a command that pins the merge SHA (`gh release create v0.2.3 --target <merge sha>`);
   * a main-into-dev branch.
4. **Optional, read-only: scope #320 (case-study replication).** Write a report in `orchestration/opal-0.2.3-maintenance/320-scoping.md`. For each sandbox case study (`case-studies/*`), say what it needs to run through `opal_config()`/`opal_setup()` on current dev, what is missing, and a rough size. No opal PRs; it informs milestone 1's #320 briefs.

## Do not touch
* Milestone 1 issues or PRs (#248, #319, the test-time issue, the cleanup PR, #320, PR 324).
* The branch `claude/opal-milestone-1-orchestrator`, its STATUS.md, and the end-of-wave DESIGN.md PR.
* Fork branches you did not create.

## Workflow
* **Your folder:** `orchestration/opal-0.2.3-maintenance/`, holding `README.md` (plan), `STATUS.md` (log), and `prs/<branch>/` with brief, notes, pr-draft and reviews.
* **Your branch:** sandbox `claude/opal-0.2.3-orchestrator`.
* **Fork branches:** `322-biology-invalid-catch` and `328-fit-check-failure-paths`; fixes after any review go on `tmp-*` branches.
* **Workers:** Sonnet, one per PR, archived at merge. Each gets a written brief with push holds in the first message.
* **R set-up for workers:** `bash shared/setup/install-r-opal-fast.sh > /tmp/install-r.log 2>&1` (about 1 min, on sandbox main).
* **Reviews:**
  * an Opus pre-PR review with the contract sweep first;
  * the no-Copilot additions: run documented examples, try random effects, `opal_update()` and supplied map/bounds/parameters, check classed errors, and name a valid input each new rule might reject;
  * fix checks reuse the reviewer session;
  * docs-only fixes you check yourself.
* **Copilot is out of quota.** Write a Gemini review prompt per PR (template: `orchestration/opal-milestone-1/prs/321-wcpo-bet-baseline/gemini-review-prompt.md`). The user runs it and pastes the result.
* **Two-worker tests (pilot):** optional for #328. A Sonnet spec-test author writes tests from the issue and the design message only, then reconciles them with the worker's tests (README "Workflow refinements").
* **After each merge:** a conflict check of your open branches (`git merge-tree --write-tree upstream/dev <branch>`), a devlog entry (`devlog/nico/YYYY-MM-DD-...`, a new file pushed to sandbox main from a worktree of `origin/main`), and archive the PR's sessions.
* **PRs:** the user opens each one from the fork. Give a command that needs no editing:
  ```
  url=$(gh pr create --repo N-DucharmeBarth-NOAA/opal --base dev --head N-DucharmeBarth:<branch> --no-maintainer-edit --milestone "0.2.3 maintenance" --title ... --body-file ...) && gh project item-add 1 --owner N-DucharmeBarth-NOAA --url "$url"
  ```
  The NEWS entry lives in the PR text, not NEWS.md. The user closes issues.
* **Upstream:** never write to it. If this session cannot read upstream with the API, ask the user to paste review comments and CI results.

## Budget
About $100 of credits shared with the milestone 1 thread, expiring tomorrow night. Rough costs: #322 $15-25, #328 $20-30, #320 scoping $10-20, the release $15-20. Keep your own context lean: delegate reading, and stay brief in messages.

## Coordination
Message the wave 3 orchestrator (session_01DnfY2KFsN352tQp3kpf3R6) only to ask whether PR 324 has merged, or for a cross-milestone conflict. Keep it to one short message. The user can tell you directly too.
