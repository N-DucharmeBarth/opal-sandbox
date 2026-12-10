Decision for milestone "Configuration contract and stage 1a" (dev/DESIGN.md §11, "Sequencing and contract"; §8.3).

## Decision (project lead, 2026-12-10)

**Option 3, a prototype by April.** A continuous-F prototype on the new engine for the Task 2 validation against SS3 before the April 2027 freeze; fully supported as a catch method only at stage 10. Continuous F is one catch method among several: an iterative F solve may behave poorly under MCMC (non-convergence at extreme parameter values during warm-up, truncated-iteration gradients), so the harvest-rate and Pope methods remain supported, and catch with error and estimated F stay planned (§5.6). The options below are kept for the record.

**Prototype evidence and default (project lead, 2026-12-10).** Sandbox prototypes (timing-catch and Baranov-under-MCMC) found continuous F solved with 3 Newton steps exact to machine precision up to high F, 1.5-2x the cost of one Pope pulse, and the cheapest catch method per effective sample under NUTS; Pope pulses do not converge to it as pulses grow. The planned default catch method for the new engine is therefore **continuous F** (`"continuous"`): Baranov with a fixed number of Newton steps (3), atomic products in the Newton Jacobian, and a smooth cap on F inside the iteration plus a catch penalty so that infeasible catch gives a finite objective. `"harvest_rate"` (legacy preset) and `"pope"` remain settings; estimated F (catch with error) is a separate model choice later. Option: piecewise-constant F within a step (Baranov per catch interval, e.g. monthly catch in an annual model), see the calendar decision.

## Question

Does the 2027 work plan's Task 2 deliverable ("Pope's approximation and continuous F via the Baranov catch equation") require continuous F (stage 10) on the new engine before the April 2027 freeze?

## Context

* §2 (work plan, Task 2): both formulations, validated against SS3 on the simulated IOTC yellowfin and IATTC EPO bigeye case studies, with simulation self-tests; Tasks 1-3 frozen before the last week of April.
* §8.3 proposed sequencing puts stage 10 in September-November, "if the pulse methods miss tolerance". If the deliverable means continuous F before April, stage 10 moves into the April path and something else moves out (§8.3, last paragraph).
* §9: the catch method is a setting; Pope pulses are the planned default; continuous F is fully supported.

## Options

1. **Yes**: stage 10 joins the April path. Something moves out of it (candidates: minimal outputs, stage 3; or part of stage 7).
2. **No**: by April, Pope pulses (stage 6) plus the harvest-rate method; continuous F after April. Needs agreement that this meets Task 2 as reported to SC23.
3. **Partial**: a continuous-F prototype on the new engine for the Task 2 validation, not a fully supported method until stage 10.

## Not blocking stage 1a

Whatever the answer, the 1a schema accepts `catch_method = "continuous"` (and `"pope"`, `"harvest_rate"`); only `"harvest_rate"` runs on today's engine, and setup says which stage adds the others. This issue only sets the schedule.

## Acceptance

* Answer recorded in `dev/DESIGN.md` §8.3 and §9 by a docs PR into `dev`; this issue closes with it.

## Design note

Invariant 7 (§6) and §7 (catch): the catch method stays a setting either way; only timing is decided here.
