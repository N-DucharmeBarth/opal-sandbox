---
date: 2026-12-16
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [maintenance, fit-checks, release]
issues: [288]
prs: [325]
title: PR 325 merged - opal_check() status "check failed" replaces "not converged"; 0.2.2 release unblocked
---

## What happened
* PR 325 merged into opal dev (874bfb6). A failed `opal_check()` now has `status` "check failed"; the other values are "converged" and "converged at bounds".
* Found by the 0.2.2 over-arching release review. "not converged" was wrong whenever the optimiser converged and another criterion (bounds, population, biology) failed, e.g. the old bundled bigeye fixture.
* The same change is already on `release-0.2.2` (cherry-picked with `-x`), so the release PR can now go in.
* Copilot: a lite review whose agentic part timed out; no issues.

## Decisions (and why)
* The user chose the label. Every fix reaches dev through its own PR before the release takes it, so main and dev say the same thing.

## Open threads
* Release PR `release-0.2.2` into main, then the tag v0.2.2 on its merge commit, then main into dev. In that merge, keep dev's side of R/opal-lifecycle.R and man/opal_check.Rd: the release drops the `parameter_values()` advice.
