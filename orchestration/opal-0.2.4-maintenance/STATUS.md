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
* 2026-12-22: parent's correction (kickoff d6b522d): two-worker tests for every code PR except #357, workers Sonnet, reviewers Opus. A and B had started on Opus and are kept; C and the release worker will be Sonnet. One Sonnet spec-test author covers #356, #358 and #349 (`brief-spec-tests-ab.md`); #359 gets its own once its design is accepted.
* 2026-12-22: parent: up to 3 Gemini reviews at once; every Gemini prompt states R 4.6.2 (README, "Gemini prompts").
* 2026-12-22: user rule for the project board: an issue is "In progress" only once a worker runs on it or its PR is open. **Send the parent one line with the issue number(s) at every worker start.** Sent for #356, #358, #357, #349; still to send: #359, and #338 when the release port starts.

## Pilot measure (two-worker tests)
| Issue | Spec tests | Failed on the worker's branch (bugs found) | New and passing | Duplicates | Disagreements |
| --- | --- | --- | --- | --- | --- |
