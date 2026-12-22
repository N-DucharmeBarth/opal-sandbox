# Open items across all work streams

One list, so nothing depends on a session's memory. Checked at every merge and at the start of each wave. Remove a line only when its "done when" holds. Last audit: 2026-12-22.

| Item | Where it is now | Done when | Owner |
| --- | --- | --- | --- |
| DESIGN.md amendments, engine and 1b (11 entries) | `handover-review/design-amendments.md` on `claude/opal-milestone-1-handover-review` | merged in opal `dev/DESIGN.md` | orchestrator drafts, user opens the PR |
| DESIGN.md proposals, wave 3 (engine readability, diagnostics-forward, simulation and OSA for every model, form registry, phased random effects, runtime cache, sdreport cost, ...) | README, "End-of-wave 3 DESIGN.md proposals" | same PR | same |
| Records only on job branches (engine study, handover review, #320 reports, 0.2.3 wave, this folder since wave 2) | `claude/opal-*` branches | merged to sandbox `main` by PR | orchestrator, needs the user's OK |
| Gemini reviews of PRs 353, 354, 355 | user's desktop | triaged, fixed, checked, merged | user, then orchestrator |
| Fork branch deletion (59) | `fork-archive/delete-tmp-branches.sh` | script run as N-DucharmeBarth | user |
| Remaining fork `tmp-*` branches | fork | deleted after PRs 353-355 merge | user |
| Wave 3 clean-up: workflow re-evaluation, project README, status update | not started | sent to the user | orchestrator |
| Benchmark baseline refresh | not started | decided and, if needed, run | orchestrator proposes |
| #320 gaps and remaining part 1 findings as 1a wave issues | `replication/summary.md`, `handover-review/report-part1.md` | posted or marked as covered | orchestrator |
| #338 port to `main` | on `dev` through PR 346 | released in 0.2.4 | 0.2.4 orchestrator |
| #303 text quotes 0.06 s per ADREPORTed value; measured: fixed 10-17 s re-tape plus about 2 ms per value | found by the #296 check | comment posted on #303 | orchestrator drafts, user posts |
| Stray comma, shared engine document, intro | Claude Doc | fixed | user or orchestrator |
| CLAUDE.md snapshot note for DESIGN.md | CLAUDE.md says last refreshed 2026-12-10 | refreshed after the DESIGN PR | orchestrator |
