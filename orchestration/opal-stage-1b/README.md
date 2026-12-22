# opal stage 1b planning: plan

Job: `Orchestrator: opal stage 1b planning` (session_01DnfY2HBpyaHLxcYgNWFW41),
started 2026-12-15 by the milestone 1 wave 3 orchestrator at the user's
request. Planning only: no opal code changes, no PRs, nothing written
upstream.

## Brief (user choices)
1. Existing upstream milestone "Stage 1b: new engine" (holds #281). Scope:
   DESIGN.md §8.1 stage 1b plus everything milestone 1 reserved for 1b.
2. A design pass first (as milestone 1's wave 0): prototypes where a choice is
   open, a short stage 1b spec outline, then the issues.
3. Runs alongside milestone 1's tail.
4. This job writes the posting and project-board script (fields by name, as
   `orchestration/opal-project-board/*.sh` on `claude/opal-project-board-orchestrator`).

## Steps
1. Scope proposal (`proposal.md`): approved 2026-12-15. Prototype P1 done. Drafts reviewed (`review.md`) and posted as #293-#306 (STATUS.md table).
2. After approval: prototype P1 (`prototypes/engine-loop/`), spec outline
   (`spec-outline.md`), issue drafts `issue-draft-NN-<slug>.md`.
3. One independent review of the issue set (coverage against DESIGN.md and
   the 1b reservations, dependency order, no overlap with milestone 1).
4. `post-stage-1b.sh`: posts every issue, captures numbers, sets the
   milestone, adds to project 1 with Stage 1b and Kind, fills `{{KEY}}`
   cross-references; checked with `bash -n` and a fake-gh dry run.
5. Devlog entry at the end.

## Constraints found
* This session cannot read upstream issues (`gh api` 403) and cannot start
  sessions (lineage depth limit 8). Upstream is read from a git clone; issue
  state from milestone 1's records; prototypes and the review run as in-process
  subagents.

## Restart 2026-12-22: step 1, specification

Brief: `orchestration/opal-milestone-1/kickoff/stage-1b-spec.md`; schedule: `orchestration/opal-milestone-1/schedule/` (both on `claude/opal-milestone-1-orchestrator`). 23 December to 13 January; step 2 starts 11 January.

| Order | Issue | PR kind | Review | Starts |
|---|---|---|---|---|
| 0 | posting kit `posting-2026-12-22/` | none | stub-gh dry run | done |
| 1 | #296 ENGINE-SPEC (closes #293-#295) | docs | Opus pre-PR, then Opus stand-in | first |
| 2 | #297 form registry | code | Opus pre-PR (v2), then Gemini | when #296's structure is agreed |
| 2 | #307 reference harness, with reported quantities | code | Opus pre-PR (v2), then Gemini | when #296's structure is agreed |

Inputs, binding decisions and process: the brief. The eight rules for #296 are in `report-part2.md` §3 on `claude/opal-milestone-1-handover-review`; pending DESIGN.md amendments may be cited as pending.

### Workflow refinements that apply (2026-12-17; binding, relayed by the parent 2026-12-22)

* #296 (docs): no spec-test author. Its worker is Opus because the specification makes design choices; tell the parent.
* #297 and #307: Opus workers and two-worker tests. A Sonnet author writes tests from the issue, ENGINE-SPEC and the accepted design message only, on fork `tmp-<n>-spec-tests`, in its own clone (never the worker's), then `prs/<branch>/test-reconciliation.md`. Agreed spec tests go into the PR as their own commit; the pilot measure goes in STATUS.
* Other workers Sonnet; pre-PR reviewers Opus, kept until merge, and they check the reconciliation table.
* After every merge: `git merge-tree` for each open branch, rebase at once on conflict.
* Routine reading of CI and review comments: Haiku.
* Gemini (user, 2026-12-22): up to 3 reviews at once, no serialising. Every Gemini prompt's setup lines say "Use R 4.6.2 (the version opal's CI and the sandbox use)".
* Project board (user rule, 2026-12-22): an issue is "In progress" only once a worker runs on it or its PR is open. When a worker starts, send the parent one line with the issue number.
* Recording decisions (user rule, 2026-12-22; `opal-patches/ORCHESTRATION.md`, "Recording decisions" and "Current rules", on `claude/records-to-main`): log each with the word DECISION and its home here in STATUS, and write it in that home the same day. Devlog entry to `main` after each merged PR and each set of user decisions. Items without a home go to the parent for `OPEN-ITEMS.md`.
* Review fixes go to a `tmp-*` branch; the PR branch moves after the fix check (same reviewer for code, orchestrator for text or tests).
* The DESIGN.md PR (both lists) is drafted by the parent now and merges before #296, which cites DESIGN.md as amended by it.
