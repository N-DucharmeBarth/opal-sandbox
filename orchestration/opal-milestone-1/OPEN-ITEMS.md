# Open items across all work streams

One list, so nothing depends on a session's memory. Checked at every merge and at the start of each wave. Remove a line only when its "done when" holds. Last audit: 2026-12-22.

| Item | Where it is now | Done when | Owner |
| --- | --- | --- | --- |
| DESIGN.md amendments, engine and 1b (11 entries) | in `design-wave-3` on the fork, checked; PR to be opened | merged in opal `dev/DESIGN.md` | orchestrator drafts, user opens the PR |
| DESIGN.md proposals, wave 3 (engine readability, diagnostics-forward, simulation and OSA for every model, form registry, phased random effects, runtime cache, sdreport cost, ...) | README, "End-of-wave 3 DESIGN.md proposals" | same PR | same |
| Records only on job, worker and reviewer branches | sandbox PR 38 (`claude/records-to-main`) | PR merged; 0.2.4 and 1b records follow at their wave ends | user merges |
| Gemini reviews of PRs 353, 354, 355 | user's desktop | triaged, fixed, checked, merged | user, then orchestrator |
| Fork branch deletion (59) | `fork-archive/delete-tmp-branches.sh` | script run as N-DucharmeBarth | user |
| Remaining fork `tmp-*` branches | fork | deleted after PRs 353-355 merge | user |
| Wave 3 clean-up: workflow re-evaluation, project README, status update | not started | sent to the user | orchestrator |
| Benchmark baseline refresh | not started | decided and, if needed, run | orchestrator proposes |
| #320 gaps and remaining part 1 findings as 1a wave issues | `replication/summary.md`, `handover-review/report-part1.md` | posted or marked as covered | orchestrator |
| #338 port to `main` | on `dev` through PR 346 | released in 0.2.4 | 0.2.4 orchestrator |
| #303 text quotes 0.06 s per ADREPORTed value; measured: fixed 10-17 s re-tape plus about 2 ms per value | found by the #296 check | comment posted on #303 | orchestrator drafts, user posts |
| Length samples in a step where their fleet has no catch: 0.2.x fits them to a flat expected composition (69 of 1,114 in `io_yft_data`) and they affect the Dirichlet-multinomial dispersion | found in the #296 work; ENGINE-SPEC covers the new engine | decided whether 0.2.x warns; issue posted if yes | user leans to selectivity x numbers at age (#296 decision 5); confirm the warning in 0.2.x |
| #358 default: user asked why 1. Recommended now: keep 0 in 0.2.4, add the message only, rule by estimation mode with v7 (#361) | on hold in the #356/#358 PR | user decides; #358 gets a comment | user, then 0.2.4 orchestrator |
| CONFIG-SPEC.md: 10 gaps between decisions and text | `prs/design-wave-3/config-spec-gaps.md` | each row fixed where it says; a docs PR for the rest once PRs 353 and 354 are merged | orchestrator |
| #340 dates: starts 19 Feb, but its reference fits must exist before the old engine goes (#309, 15-22 Feb) | `schedule/dates.tsv` | dates changed on the board | orchestrator, user runs |
| Eight decisions for ENGINE-SPEC (#296) | `prs/296-engine-spec/lead-decisions.md` on `claude/opal-stage-1b-orchestrator` | user answers; written into ENGINE-SPEC, DESIGN.md section 9 and the devlog the same day | user, then 1b orchestrator |
| #364: the multinomial saving does not come from skipping zero cells (0.2.0 adds a constant to the data, so no cell is zero) | `issue-draft-comment-364.md` on `claude/opal-stage-1b-orchestrator` | comment posted | user |
| Engine report and shared document repeat the #364 attribution | `engine-study-plan.md`, Claude Doc | both corrected | orchestrator |
| Double-normal joiners: note in the documentation that the age-based curve depends slightly on the step length (up to 0.0016) | decided 2026-12-22 | in CONFIG-SPEC section 10 (docs PR after PRs 353 and 354), DESIGN section 11 and the help page; looked at in stage 5 | orchestrator |
| Stray comma, shared engine document, intro | Claude Doc | fixed | user or orchestrator |
| CLAUDE.md snapshot note for DESIGN.md | CLAUDE.md says last refreshed 2026-12-10 | refreshed after the DESIGN PR | orchestrator |
