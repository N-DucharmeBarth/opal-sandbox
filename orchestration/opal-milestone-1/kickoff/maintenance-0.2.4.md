# Kickoff: opal 0.2.4 maintenance wave (2026-12-22)

You are the orchestrator of the opal 0.2.4 maintenance wave. Parent orchestrator (milestone 1): session_01DnfY2KFsN352tQp3kpf3R6. Report to it with send_message (session_id "@parent"). Never message the user directly: the parent consolidates. Send few and final messages: when a PR is ready for the user to open, when you are blocked, and when the wave is done.

Read first: CLAUDE.md, `opal-patches/ORCHESTRATION.md` (whole), `orchestration/opal-0.2.3-maintenance/` on branch `claude/opal-0.2.3-orchestrator` (the last maintenance wave: README, HANDOFF, a brief, a gemini-review-prompt, a gemini-triage), and `devlog/` per CLAUDE.md.

Your branch: `claude/opal-0.2.4-orchestrator`. Your folder: `orchestration/opal-0.2.4-maintenance/`, with README (plan), STATUS (memory and log, pushed after each event) and `prs/<branch>/` (brief, notes, pr-draft, review, gemini prompt and triage).

## Scope: milestone "0.2.4 maintenance" (number 6), due 2026-12-31

Issue texts are in `orchestration/opal-milestone-1/posting-2026-12-20/` on `claude/opal-milestone-1-orchestrator`. Your sessions cannot read the upstream API; for a posted body or a comment, ask the parent.

| Issue | Draft | What |
| --- | --- | --- |
| #356 | issue-D35-simulate-random-effects.md | simulate() fails with random recruitment deviations (rdev used in the dynamics before get_recruitment_prior() fills the simref; R/model.R:279). Bug. |
| #357 | issue-D36-wcpo-bet-raw-inputs.md | get_data("wcpo_bet") raw inputs: documentation and error message |
| #358 | issue-D6-init-bias-adj-default.md | init_bias_adj_a default aligned with bias_adj_y |
| #359 | issue-D2-bias-adjustment-by-mode.md | 0.2.x part only: Methot-Taylor helper, setup message, warning for random-effect and MCMC fits; values NOT changed (the reset to b = 1 is stage 1b with contract v7). After #358. |
| #338 | `orchestration/opal-milestone-1/` issue draft for #338 (0.2.3 release-review follow-ups; find it by title) | non-finite catch message, duplicate makeadfun_args abbreviations, recovery advice outside opal_read() |
| #349 | `orchestration/opal-milestone-1/issue-draft-33-*` | opal_osa(): `include` is TRUE for composition bins with no residual |

Group small issues into one PR where they touch the same files (ORCHESTRATION §5), at most four PRs. Also open: PRs #353, #354 and #355 (milestone 1) are under review and will merge in the next days; run `git merge-tree --write-tree` against them for each of your branches and avoid their files where you can (they touch R/opal-object.R, R/opal-estimates.R, R/opal-lifecycle.R, R/opal-fit.R, dev/CONFIG-SPEC.md).

## Process (user rules)

- Fork workflow per CLAUDE.md. Branches `<issue>-<topic>` and `tmp-*` on the fork only, from `upstream/dev`. Never write to upstream.
- Each PR gets one worker session (Opus), then an Opus pre-PR review with reviewer prompt v2 (ORCHESTRATION.md), then fixes on `tmp-*` branches and a fix check: by the same reviewer for code, by you for docs-only or tests-only fixes. Only then does the PR branch move (force-with-lease).
- External review: Gemini runs on the user's desktop, up to three at a time; every prompt states R 4.6.2. Write `prs/<branch>/gemini-review-prompt.md` (format: `orchestration/opal-milestone-1/posting-2026-12-20/gemini/gemini-review-prompt-354.md`) for code PRs that change behaviour. Docs-only or tests-only PRs get an Opus stand-in round instead. Copilot reviews again from 2027-01-01.
- PR text in `prs/<branch>/pr-draft.md` (line 1 "# title", then a blank line), with NEWS entries. Each ready PR goes to the parent as a one-line message with the branch, head sha and pr-draft path. The parent gives the user the open command.
- Then the release: follow the 0.2.3 wave's release steps (version bump, NEWS, release PR to main per its README). Confirm the plan with the parent before the version bump.
- Wave end: devlog entry (`devlog/<handle>/`, CLAUDE.md permission), archive your workers, final message to the parent.

Budget: be economical. ORCHESTRATION.md §7 for models (workers and reviewers Opus; a CI reader on the smallest model only if needed).

## Workflow refinements (binding; added 2026-12-22)

Follow "Workflow refinements (user decision, 2026-12-17)" in `orchestration/opal-milestone-1/README.md`. Where it differs, it overrides the process above:
- **Two-worker tests for every code PR with a spec.** A Sonnet spec-test author writes tests from the issue, the spec and the accepted design message only, never from the implementation. It works on `tmp-<n>-spec-tests`, then writes `prs/<branch>/test-reconciliation.md`. The agreed spec tests go into the PR as their own commit. Record the pilot measure in STATUS.
- **Workers run on Sonnet by default.** Use Opus only for PRs with real design choices, and tell the parent which PRs those are.
- **Pre-PR reviewers stay on Opus** and check the reconciliation table.
- **One worker per PR**, archived at merge. Reviewers are kept until merge for fix checks.
- **After every merge:** conflict check (`git merge-tree`), with an immediate rebase on conflict.
- **Routine reading** of CI and review comments goes to a Haiku reader.

For this job:
- Workers are Sonnet.
- #357 (docs) gets no spec-test author; every other code PR gets one.

- **Project board (user rule, 2026-12-22):** an issue is "In progress" only once a worker is running on it or its PR is open. When you start a worker, tell the parent the issue number in one line, so it can give the user the board update.
