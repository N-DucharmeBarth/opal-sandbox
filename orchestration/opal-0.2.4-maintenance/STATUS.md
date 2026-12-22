# opal 0.2.4 maintenance: status

| PR | Branch | Head | State |
| --- | --- | --- | --- |
| A #356 #358 | `356-recruitment-deviations` | | worker running |
| B #357 #349 | `357-raw-inputs-osa-include` | | worker running |
| C #359 | `359-bias-adjustment` | | waits for A |
| D release | `release-0.2.4` | | waits for A-C and the parent's OK |

## Log
* 2026-12-22: plan and briefs written. #338 is already on dev through #346; it needs only the port to main at the release.
* 2026-12-22: create_session refused (lineage depth 8 of 8). Workers and reviewers run as Opus subagents in this container, as in the 0.2.3 wave; one worktree each (`/home/user/opal-a`, `-b`, `-c`). Workers A and B started.
