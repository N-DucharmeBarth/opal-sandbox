# opal design document: status

Orchestrator: session_01DnfY2GNPCVuE5LwauCmzan (this branch, `claude/opal-design-doc-orchestrator`).
Brief: `README.md`. Base: upstream `dev` = `main` = `02a0ad2`; fork `dev` = `02a0ad2` (checked 2026-12-09).

| Item | Branch / where | State |
| --- | --- | --- |
| opal PR: `dev/DESIGN.md` + CONTRIBUTING, copilot-instructions, .Rbuildignore | fork `design-doc` (no issue) | worker session_01DnfY2JeZLvXQe9VHd72ErC (Sonnet, sandbox `claude/opal-design-doc-worker`) |
| Pre-PR review | sandbox `claude/opal-design-doc-review` | pending |
| Sandbox workflow (ORCHESTRATION.md §4a, CLAUDE.md) | this branch | done |
| Target `main` | proposed: PR into `dev`, then one docs-only `dev` -> `main` with #228 | to propose to user |
| Devlog entry | `devlog/nico/` on sandbox `main` | at end |

## Decisions
* Branch `design-doc` (no opal issue for it). Worker and reviewer on Sonnet (docs PR).
* No NEWS entry: `dev/DESIGN.md` is developer documentation excluded from the build.
* DESIGN.md line 547 bullet join fixed here first; `dev/DESIGN.md` must be byte-identical to `opal-patches/design-doc/DESIGN.md`.

## Log
* 2026-12-09: fork attached, `/home/user/opal` set up, patch applies to `02a0ad2`; line 547 fixed in sandbox copy.
* 2026-12-09: worker started; ORCHESTRATION.md §4a + checklist, worker and reviewer prompts, CLAUDE.md pointer written.
