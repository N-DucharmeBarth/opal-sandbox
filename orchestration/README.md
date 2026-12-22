# Orchestrated jobs

| Folder | What | State (2026-12-22) |
| --- | --- | --- |
| `opal-milestone-1/` | Stage 1a, waves 1-3; the top-level STATUS, `OPEN-ITEMS.md`, schedule, #320 replication, handover review | wave 3 closing; the live copy is on `claude/opal-milestone-1-orchestrator` |
| `opal-engine-study/` | Random effects, MCMC and engine study; `engine-study-plan.md` is the report, `HANDOVER.md` the guide to the rest | done |
| `opal-stage-1b/` | Stage 1b plan and issue drafts | running; live copy on `claude/opal-stage-1b-orchestrator` |
| `opal-0.2.1-maintenance/`, `opal-0.2.2-maintenance/`, `opal-0.2.3-maintenance/` | Maintenance releases | done |
| `opal-0.2.4-maintenance/` | Maintenance release | running; on `claude/opal-0.2.4-orchestrator` until the wave ends |
| `opal-doc-5-opal-0.2.0-vignettes/`, `opal-catch-method-research/`, `opal-project-board/`, `sandbox-17/` | Earlier jobs | done |

Running jobs work on their own branch and merge here at the end of each wave (`opal-patches/ORCHESTRATION.md`, "Recording decisions").

## Large files left on their branches

Fit objects over 1 MB are not on `main`. Read one with `git show <branch>:<path>`. Do not delete these branches.

| MB | Branch | File |
| --- | --- | --- |
| 15.3 | `claude/opal-milestone-1-io-yft-re-mcmc` | `orchestration/opal-milestone-1/prototypes/io-yft-re-mcmc/output/03-mcmc-random-dense.rds` |
| 11.8 | `claude/opal-milestone-1-io-yft-re-mcmc` | `orchestration/opal-milestone-1/prototypes/io-yft-re-mcmc/output/03-mcmc-fixed-dense.rds` |
| 8.5 | `claude/opal-milestone-1-io-yft-re-mcmc` | `orchestration/opal-milestone-1/prototypes/io-yft-re-mcmc/output/02b-re-warm-sd.rds` |
| 4.3 | `claude/opal-engine-study-wcpo-levers` | `orchestration/opal-engine-study/w-wcpo-levers/output/11-pen-fit-full-opal-default-bounds.rds` |
| 4.3 | `claude/opal-engine-study-wcpo-levers` | `orchestration/opal-engine-study/w-wcpo-levers/output/11-pen-fit-full.rds` |
| 1.6 | `claude/opal-engine-study-zero-cell` | `orchestration/opal-engine-study/z-zero-cell-osa-sim/output/02-compare-patched-off.rds` |
| 1.6 | `claude/opal-engine-study-zero-cell` | `orchestration/opal-engine-study/z-zero-cell-osa-sim/output/02-compare-base.rds` |
| 1.6 | `claude/opal-engine-study-zero-cell` | `orchestration/opal-engine-study/z-zero-cell-osa-sim/output/02-compare-patched-on.rds` |
| 1.0 | `claude/opal-milestone-1-baranov-mcmc` | `orchestration/opal-milestone-1/prototypes/baranov-mcmc/cache/mode-estf05_c.rds` |
