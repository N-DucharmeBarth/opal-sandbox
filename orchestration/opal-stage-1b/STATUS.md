# opal stage 1b planning: status

Plan: `README.md`. Branch `claude/opal-stage-1b-orchestrator`.

## Log
* 2026-12-15: started. Read CLAUDE.md, ORCHESTRATION.md, devlog (12-10 to 12-15), DESIGN.md (dev 549945f), CONFIG-SPEC §5.12-5.13, §9.5, §10, App. A, milestone 1 README/STATUS/gap-routing/cleanup-backlog/reservations/config-gaps, #281 draft, project-board scripts.
* 2026-12-15: gh api to upstream refused (403); create_session refused (lineage depth 8). Work from git clone and records; subagents in-process.
* 2026-12-15: scope proposal written (`proposal.md`): 14 items in, 5 moved out (analytic q -> stage 8, saturating DM -> after April, F output options -> stage 3, projections/get_* -> stages 2/3, dispersion rows -> cleanup); decisions B1-B6; prototype P1; 13 new issues + #281. Sent to the user; waiting for approval.
* 2026-12-15: user: assign project-board dates when posting; no objection to the proposal, taken as approval of the scope and B1-B6 recommendations (decision issues let the user overrule). Started P1 prototype (in-process subagent, installs R; writes prototypes/engine-loop/). Wrote spec-outline.md, 14 drafts (3 decisions + S0 + E1-E9 + V1; proposal said 13, miscount), post-stage-1b.sh (milestone due 2027-03-15, Status Todo, Stage 1b, Kind, Start/Target dates; reuses existing titles on re-run); bash -n and fake-gh dry run clean. #243's registry lists splines at stage 5: E9 moves them to 1b. #281 not dated by the script (user had asked to keep it undated on 12-14); optional set-dates command 2027-01-04 to 01-15. Started issue-set review (Sonnet subagent -> review.md).
