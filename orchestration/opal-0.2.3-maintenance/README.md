# opal 0.2.3 maintenance: plan

Orchestrator: thread "Orchestrate opal 0.2.3 maintenance" (project opal-dev), started 2026-12-17. Handoff: `HANDOFF.md` (rules, scope, do-not-touch list). Rules from `orchestration/opal-milestone-1/README.md` (review tiers, contract sweep, PR tracking option B, no Copilot, workflow refinements) apply.

Workers run as Sonnet subagents of the orchestrator session (this session cannot create sessions); reviewers as Opus subagents. One per PR; R is installed once in the shared container.

| Order | Issue | Fork branch | Base | Depends on | Design note |
| --- | --- | --- | --- | --- | --- |
| 1 | #322 biology check of invalid observed catch (`issue-draft-25-...`) | `322-biology-invalid-catch` | upstream dev b264781 | none | fits: diagnostics only, no engine or contract change (§6 invariants untouched); new check name is additive |
| 2 | #328 failure-path messages + #284 NEWS completion (`issue-draft-26-...`) | `328-fit-check-failure-paths` | dev after PR 324 merges | PR 324 (`opal_read()` hint), and #322 (both touch `opal-lifecycle.R`'s biology call) | messages only |
| 3 | 0.2.3 release | `release-0.2.3`, then `main-into-dev-0.2.3` | main | 1, 2 | per 0.2.2 release plan |
| 4 | #320 scoping report (read-only) | none | dev | none | `320-scoping.md` |

## #322 default decisions (orchestrator, 2026-12-17; user may overrule)
* New check `catch_observations_valid`; invalid observed catch (negative, NA, non-finite) is reported with fleet, step and value, and **warns** (does not fail `passes`), because the engine fishes it as zero. `max_relative_catch_error` is computed over valid cells only.
