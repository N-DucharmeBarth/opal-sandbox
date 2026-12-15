---
date: 2026-12-15
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [milestone-1, maintenance, review-workflow, catchability, compositions]
issues: [244, 274, 279, 242, 270, 246, 285, 288, 243]
prs: [282, 283, 286, 287, 290]
title: Milestone 1 wave 3 so far - verbs, legacy preset, 0.2.2 fixes merged; review tiers; q kept centred in 1a
---

## What happened
* Merged into opal dev (now 5a24c5c): PR 282 (#244 verbs), 283 (#274 BLAS self-check), 286 (#279 start check once), 287 (#242 legacy preset and adapter), 290 (#270 bounded runtime cache, default 4 runtimes).
* Open and green: PR 289 (#246 data-driven defaults, Dirichlet-multinomial default), PR 291 (#285 format reservations). Started: #288 (convergence at bounds), #243 (opal_setup).
* Orchestration record: sandbox branch claude/opal-milestone-1-orchestrator (orchestration/opal-milestone-1/STATUS.md).

## Decisions (and why)
* Default preset: every composition dispersion row (Dirichlet and Dirichlet-multinomial) estimated with the prior; legacy fixed, no prior.
* Catchability stays centred in the tables in stage 1a. Storing uncentred q forced a model evaluation per conversion, and made priors and bounds exact only at one parameter vector. Uncentred q is reserved for stage 1b (config_format bump), reported after a fit by opal_catchability(). Analytic (profiled) q reserved as spec text.
* Converged at a bound: accepted with a classed warning (as SS3); other checks still fail the fit (#288).
* Review tiers: full Opus review pre-PR; fix checks scoped to the fix diff, reusing the reviewer session (else Sonnet); doc-only fixes checked by the orchestrator. Gemini optional.
* Benchmark baseline refresh deferred to the end of the milestone (CI gates on same-runner timing-ab only).
* Devlog: an entry after every PR merge from now on (user, 2026-12-15).

## Gotchas / lessons
* Put push holds and conditions in the first message to a worker; follow-ups crossed pushes three times.
* Late reviews still found real bugs (double-cached runtimes in #270, stale q after data edits in #285), so keep the rounds and narrow their scope instead.
* The haiku PR monitor is read-only: read its findings with list_events, it cannot push files.

## Open threads
* PRs 289 and 291 to merge (both edit CONFIG-SPEC §5.9/§5.12; the second may need a rebase).
* Cleanup PR and DESIGN.md proposals (form registry, spline knots, phased random effects) at the end of the wave; post-milestone case-study replication.
