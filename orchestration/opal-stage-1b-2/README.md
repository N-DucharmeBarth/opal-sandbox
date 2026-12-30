# Stage 1b from #301 on: plan

2026-12-25. Follows `../opal-stage-1b/` (#293 to #300). State: `STATUS.md`; facts and traps:
`HANDOVER.md`; task: `brief-new-orchestrator.md`. End of the milestone: **26 February 2027**.
Dates are my planning, not commitments.

## Waves

| Wave | When | Side by side | Done when |
|---|---|---|---|
| 0 | now to 3 Jan | design and hand-worked tests of #301; **301 A** (one place builds a tape); small ones: #409, #316, #360 if the user agrees | #300 merged |
| 1 | 4 to 17 Jan | **301 B1** (object), **B2** (fits), then B3 (names), C (profiles, MCMC) and D (messages) beside each other | a configuration goes from setup to MCMC on the new engine |
| 2 | 13 to 29 Jan | **#361 + #373**, then #377; beside it #302, #304, #308 (one worker, one after the other) | all numerical changes but #362 are in |
| 3 | 25 Jan to 7 Feb | #311 (+ #389, #398), then #310 (+ #397); beside it #303, #281, #362, MCMC test of #351 | tables, plots, projections on the new engine |
| 4 | 5 to 14 Feb | rest of #312 (+ #390, `opal_osa()`, mean size), #363 (+ #403), #314; then the new engine is the default | no function is refused on a new object |
| 5 | 12 to 26 Feb | #340 B, recovery studies (#380, #377), then **#309**, then #306 | 0.2.0's engine is gone, validation written |

At most two workers. One of them is always on the critical line:
**#300, 301 B1 and B2, #361, #311, #310, #312, #309, #306.**

## Against 26 February

It fits, with about a week in hand, if three things hold: #300 is merged in the first week of
January, the user can review about four pull requests a week, and #309 finds no surprise in
old fits. What is most at risk:

1. **#301** is large: six pull requests, each reviewed and tested on its own (`prs/301-object-workflow/design.md`, section 8).
2. **#309**: every stored fit must be rebuilt or explained. A trial on the stored fits of the
   package runs as soon as 301 B2 exists (wave 2), not in February.
3. **Memory and time with random effects**: see `prs/301-object-workflow/design.md`, section 2.
4. **Studies that need many fits** (#351, #377, #380): designs are written in wave 2 and they run
   in the background on hosted runners.

If time gets short I ask to postpone #362 and #314, in that order. Never #340 or #309.

## Design note per issue (DESIGN 2, 6, 7)

| Issue | Principle or invariant it must keep | Point to settle in its design |
|---|---|---|
| #301 | plain-R setup, legacy results, v6 never reinterpreted | when the new engine becomes the default (user) |
| #361, #373 | statistics before speed; legacy density counts every step | b of a fit, a profile and draws (R35) |
| #377 | the objective does not change | what stops the two methods from chasing each other when sigma_R goes to 0 |
| #302 | default uncentred, legacy centred | none known |
| #304 | one length grid | default (user) |
| #308 | one state axis for time | value of `biology_timing` for "start of step" |
| #303 | outputs can be added to a fit without refitting | which outputs have an SD by default |
| #311 | outputs named, tables before plots | columns that partitions will need |
| #310 | same walk forward as in the fit | which quantities of a fixed future deviation have b = 0 (R46) |
| #312, #363 | one function per likelihood | expected time shown by `opal_osa()` |
| #362, #281, #314 | optimisation never changes the optimum | default window (user) |
| #351 rest | statistics before speed | scale after the MCMC test (user); 1e-6 in very large units |
| #309 | a changed fit is said, never silent | none new: ENGINE-SPEC 11 |
