---
date: 2026-12-18
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [specification, selectivity, priors, configuration, units]
issues: [337]
prs: [343]
title: PR 343 merged - CONFIG-SPEC 5.12a, selectivity by name and in natural units (#337 step a)
---

## What happened
* PR 343 merged into dev (fd984a9). It is documentation only: CONFIG-SPEC section 5.12a specifies selectivity slots by name and in natural units for the logistic, double normal and double Richards forms.
  * Each slot has a name, a natural unit and a conversion to the engine on the version's grid, including the len_mid scaling and dt < 1.
  * Bounds and the data-derived starts are given in natural units.
  * It specifies the prior rule, slot = in the verbs, fit outputs (opal_estimates(), display metadata under configuration), the clamp rule for 0.2.0 sentinels, a plausibility guard for widths, and config_format 2.
* Checks: spec-check.R round-trips every slot to 8.9e-16 on four grids, and confirms that the named quantities match the engine curves. A configuration in natural units reproduces today's objective, priors included.
* Reviews:
  * Opus spec review: 7 should-fix;
  * Gemini (user-run): 5 blocking, 7 should-fix, all numeric edge cases, among them the no-grid case, fit-output metadata, infinite bounds, round-off at the default bounds, and prior types on the adapter;
  * three fix checks.
* The new section 9 message ids carry a "from stage 1a (#337 step b; not raised yet)" marker, so that the catalogue test passes until step (b) raises them.

## Decisions (and why)
* User, the prior rule: priors are evaluated on the estimation scale (no Jacobian). The centre is given in natural units, the spread on the estimation scale.
* User, five decisions:
  * config_format bump only, no contract v7;
  * keep today's default priors (any change gets its own PR with refits);
  * logit plus logitnormal for plateau_fraction, start and end;
  * the double normal width is the half-width at half height;
  * the logistic's second slot is l95_minus_l50.
* A plausibility guard for widths is a message, not an error; default bounds are unchanged, to keep today's objective.
* In stage 1a, selectivity priors are normal, lognormal or logitnormal only. Student and beta wait for 1b, which removes the adapter's one-prior-type-per-parameter limit.

## Gotchas / lessons
* A spec PR that adds section 9 message ids fails the catalogue test unless the rows are marked as planned.
* Gemini found numeric edge cases (round-off at bounds, NaN singularities, infinite bounds) that two Claude rounds missed. A spec with formulas benefits from a reviewer that runs numbers at the extremes.
