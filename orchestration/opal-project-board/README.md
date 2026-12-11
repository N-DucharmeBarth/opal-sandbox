# opal project board: brief (from the milestone 1 orchestrator, 2026-12-10)

Job: `Orchestrator: opal project board`. Set up and keep the GitHub Project
"opal roadmap" (project #1, owner N-DucharmeBarth-NOAA, linked to
N-DucharmeBarth-NOAA/opal) as the human-facing view of opal's milestones.
`orchestration/opal-milestone-1/STATUS.md` stays the milestone 1
orchestrator's memory; this job only keeps the board in step with it.

## State

* Project #1 created and linked. The first run of
  `orchestration/opal-milestone-1/create-project.sh` stopped at the field
  "Type" (reserved by GitHub). The script was rewritten to resume project #1
  with fields Stage and Kind (Stage may already exist) and is safe to
  re-run. The user has not re-run it yet.
* Milestones: 1 "Configuration contract and stage 1a" (#233-#248, due
  2027-02-26), 2 "0.2.1 maintenance" (#220-#222, #224-#227, #232).

## Task

1. Get the board finished with the user: re-run command (below); read the
   output; fix and resume if anything fails (no duplicate items: item-add of
   an existing issue returns the existing item).
2. Tell the user the two UI-only settings: Workflows -> "Auto-add to
   project" (repository opal, filter `is:issue`), and optionally a Roadmap
   view by milestone; and the command to make the project public if wanted
   (`gh project edit 1 --owner N-DucharmeBarth-NOAA --visibility PUBLIC`).
3. Card moves on request: when the user or the milestone orchestrator says
   an issue changed state, give the user a paste-ready command
   (`gh project item-edit` with the field and option ids looked up by
   `gh project field-list 1 --owner N-DucharmeBarth-NOAA --format json`), or a
   small script for several at once. Batch them; few messages.

No session can write upstream or use GraphQL: everything is a command for
the user (`gh` with the `project` scope: `gh auth refresh -s project`).
Commands need no editing (CLAUDE.md "Common to both").

Re-run command:

    gh api -H "Accept: application/vnd.github.raw" "repos/N-DucharmeBarth/opal-sandbox/contents/orchestration/opal-milestone-1/create-project.sh?ref=claude/opal-milestone-1-orchestrator" > /tmp/proj.sh && bash /tmp/proj.sh

Keep `orchestration/opal-project-board/STATUS.md` as memory on branch
`claude/opal-project-board-orchestrator`. Archive when the board is set up
and the user no longer needs card-move commands from this session.
