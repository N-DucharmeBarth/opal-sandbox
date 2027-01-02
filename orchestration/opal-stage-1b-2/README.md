# Stage 1b from #301 on: plan

2026-12-25. Follows `../opal-stage-1b/` (#293 to #300). State: `STATUS.md`; facts and traps:
`HANDOVER.md`; task: `brief-new-orchestrator.md`. End of the milestone: **26 February 2027**.
Dates are my planning, not commitments.

## Waves

Order and dates agreed with the user on 2026-12-30; per issue in `schedule/dates.tsv`.

| Step | When | Issues | Done when |
|---|---|---|---|
| 1 | to 15 Jan | **#301** (left: estimates and comparisons, profiles and MCMC with #410 and #411, import); #304, #377, #427 | a configuration goes from setup to MCMC on the new engine; then the handover |
| 2 | 11 to 26 Jan | **#361 + #373**; beside it #302, #303, #308; #360 (first age 0, decided 2026-12-30) | all numerical changes but #362 are in |
| 3 | 20 Jan to 4 Feb | **#311** (+ #389, #398), then **#310** (+ #397); beside it #281, #362, MCMC test of #351; #433 (Opakapaka example) after #360 | tables, plots, projections on the new engine |
| 4 | 29 Jan to 10 Feb | **rest of #312** (+ #390, #415, `opal_osa()`, mean size), then #363 (+ #403); #314 | no function is refused on a new object |
| 5 | 3 to 19 Feb | #340 B, recovery study of #380, then **#309** (closes #352, #364, #412), then **#306** | 0.2.0's engine is gone, validation written |

When the new engine becomes the default is the user's to say (parked).

**Pre-releases from `dev` (user, 2026-12-31):**

| Version | When | What a user can try | After it |
|---|---|---|---|
| 0.2.9003 | **waits (user, 2027-01-01) for the plots of the fit, the residuals, the recruitment trend and the two articles.** With: 442, 451, 452 (#361), 453, 454, #311 parts 1 and 2, #312's `opal_osa()`, recruitment trend, both articles. Not waited for: #398, `opal_msy()`, `plot_prior_posterior()`, #390, #444, likelihood per fleet (in if ready) | the new engine from setup to MCMC, **and whether a model fits its data** | `dev` becomes 0.2.9004; then the handover; case study `satl-alb` moves to the new engine (trial) |
| 0.2.9005 | projections (#310), MSY and the rest of #312, the fit report (#398) | nearly everything of a normal assessment | `dev` becomes 0.2.9006; the other seven case studies move, before #309 |

Each needs: NEWS from the texts of the merged pull requests (they are not in `NEWS.md` yet), a sentence that fits of the new engine made with it may have to be made again and which results will still change, whole suite, extended tests and articles on the tip of `dev`, a pull request with the version, tag and publication by the user, then the small pull request with the next even number. Model: 0.2.9001 (opal pulls 413 and 416, `orchestration/opal-milestone-1/`).

At most two workers. One of them is always on the critical line:
**#300, 301 B1 and B2, #361, #311, #310, #312, #309, #306.**

## Against 26 February

The last issue ends on 19 February, a week in hand as a reserve for #309, if two things hold:
the user can review about four pull requests a week, and #309 finds no surprise in
old fits. What is most at risk:

1. **#301** is large: six pull requests, each reviewed and tested on its own (`prs/301-object-workflow/design.md`, section 8).
2. **#309**: every stored fit must be rebuilt or explained. A trial on the stored fits of the
   package runs as soon as 301 B2 exists (step 2), not in February.
3. **Memory and time with random effects**: see `prs/301-object-workflow/design.md`, section 2.
4. **Studies that need many fits** (#351, #377, #380): designs are written in step 2 and they run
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
