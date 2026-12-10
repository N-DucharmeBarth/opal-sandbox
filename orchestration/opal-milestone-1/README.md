# opal milestone 1: brief (from the design-doc orchestrator)

Requested by the user on 2026-12-10: identify and create opal's first GitHub
milestone on `N-DucharmeBarth-NOAA/opal`, with its supporting issues, and
help with project management while the user works through the design
document.

## State

* opal `main` = `dev` = `34e7515` (0.2.0 plus docs). `dev/DESIGN.md` is in
  both (merged in #230, released to `main` in #231). The sandbox copy
  `opal-patches/design-doc/DESIGN.md` is identical.
* The design document's roadmap is §8: stages (§8.1), requirements outside
  the stages (§8.2), schedule (§8.3, with a committed work plan and a
  proposed, not yet agreed, sequencing). §11 lists open questions, several of
  which must be settled before stage 1a starts (e.g. the partition axis and
  v7 contract reservations: §8.3's "December: agree the configuration
  contract").
* No session can write upstream (CLAUDE.md): not milestones, issues, labels
  or comments. Everything is drafted here; the user creates it with
  paste-ready commands.

## Task

1. **Inventory (read only).** Open upstream issues, existing milestones and
   labels. A session can read upstream with `gh api` only if it was started
   with upstream as its `source_url` (ORCHESTRATION.md §3), so either start
   one reader (`Worker: opal milestone 1; upstream inventory`, haiku,
   `source_url` https://github.com/N-DucharmeBarth-NOAA/opal, one message
   back with a fixed table: number, title, labels, milestone, last update,
   one-line summary) or ask the user to paste
   `gh issue list --repo N-DucharmeBarth-NOAA/opal --state open --limit 200 --json number,title,labels,milestone,updatedAt`
   and `gh api repos/N-DucharmeBarth-NOAA/opal/milestones`. Prefer the
   reader; use the paste if it fails.
2. **Proposal, one message to the user.** Two or three candidate first
   milestones derived from DESIGN.md §8 and §11, each with scope (which
   stage items and §8.2 requirements), due date tied to §8.3, the open
   questions it must settle first, and which existing issues it would absorb
   or leave. Recommend one. A likely candidate is "configuration contract and
   stage 1a" (December to February), with the §11 decisions it needs as its
   first issues; the user decides. Ask any other decisions in the same
   message (labels, granularity, whether decisions are issues or
   Discussions).
3. **Drafts**, after the user's choice:
   * `milestone-draft.md`: title, description, due date.
   * `issue-draft-<nn>-<slug>.md`, one per new issue: title; context with
     DESIGN.md section references; scope; acceptance criteria (the §8.1 key
     tests where they apply); dependencies (by draft number, later by issue
     number); a design note against §2, 6, 7 (ORCHESTRATION.md §4a); labels.
     Decision issues state the options and the design document's proposal.
   * Existing issues to add to the milestone, and any to close or relabel,
     with one-line reasons.
   * In this README (or `plan.md`): order, dependencies and which issues are
     ready for a worker first.
4. **Commands for the user**, paste-ready, needing no editing (CLAUDE.md
   "Common to both"): create the milestone
   (`gh api repos/N-DucharmeBarth-NOAA/opal/milestones -f title=... -f due_on=...T08:00:00Z -f description=...`),
   create each issue with its body fetched from this branch
   (`gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/issue-draft-....md?ref=<branch>" > /tmp/i.md && gh issue create --repo N-DucharmeBarth-NOAA/opal --title "..." --body-file /tmp/i.md --milestone "..." --label ...`),
   labels that do not exist yet first, then assign existing issues. Remind
   the user of `unset GITHUB_TOKEN && gh auth login` in a Codespace. After
   creation, the user pastes the issue numbers; record them in `STATUS.md`
   and fill cross-references (dependencies) in a second, short command set
   only if needed.
5. **Ongoing project management**: `STATUS.md` is the milestone tracker (one
   row per issue: number, state, depends on, ready for a worker, design
   note). When the user asks, propose the next ready issues and their worker
   plans (ORCHESTRATION.md); implementation waves are separate jobs.
6. Devlog entry at the end (`devlog/nico/`), pushed to sandbox `main` as
   CLAUDE.md permits; sandbox PR for this branch when the user asks.

Keep turns and messages few; write to the user only when they have
something to do or decide. Session titles follow ORCHESTRATION.md §1
(`Orchestrator: opal milestone 1`, `Worker: opal milestone 1; <task>`).

## User rule (2026-12-10)
Workers are autonomous: every permission or request (approvals, user
actions, decisions) goes through the orchestrator, never a prompt left
waiting in a worker session. Create workers with `extra_allowed_tools`
covering what they need (ORCHESTRATION.md "Worker prompt").
