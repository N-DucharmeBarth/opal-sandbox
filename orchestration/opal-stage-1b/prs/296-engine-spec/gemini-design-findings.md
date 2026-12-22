# Findings of the design consistency review that concern ENGINE-SPEC

Report and overall triage: `orchestration/opal-milestone-1/prs/design-wave-3/` on `claude/opal-milestone-1-orchestrator`. Checked by the stage 1b orchestrator, 2026-12-22, against 7697b614.

| Finding | Verdict | Change |
|---|---|---|
| B2, empty prediction | Right; reproduced (NaN without a guard) | R32: guard with t = 1e-30; finite objective and gradient checked on an RTMB tape, ordinary prediction unchanged |
| B2, third build | Right | R7: purpose `"simulation"`; R54, #300, #363 follow |
| B3.2 | Right | R35: draws carry the b they were sampled with (0.2.x draws too); R9, R25; test in #361 |
| B4.1, calendar | Right that it is missing; the default is harmless | R48: `calendar` argument, record, bundled model, else steps as years. Objective of `io_yft` identical with `dt` 0.25 and 1 (14920.569362263734) |
| B4.2, names | Right | R48: `rdev_y` renamed in estimates, bounds and draws |
| B4.3, `cfg$legacy` | Right, but the prior term is -63,500, not -61,625 ((700^2 - 999^2) / 8) | R48 lists the differences. The 15 half-integer samples are confirmed: 0.2.0 stored 4 for n = 4.5 because of the last digit. Rounding n before the half-up rule was tried and does not restore 0.2.0's counts |
| B6.1 | Right | R12: default catch timing derived from the method; 1b unaffected |
| S2 | Right | 4.2: settlement adds |
| S3 | Mostly: this branch had already corrected CONFIG-SPEC 5.9 (the review read the version of the design branch) | Precedence rows for 5.9 and for `min_age` |
| S5 | Right | R45: index only in stage 1b; a fleet's keeps a stage message |
| S9 | Right | R41 reworded |
| N2, N3 | Right | 5.12a in the precedence table; `F[r]` is now `u[r]` |
| Gap: first settlements with a delay | Right | 13.2, with a proposal; stage 7 |
| Gap: `project_rec_devs()` with fixed or tied ends | Right | R46 *(proposed, #310)* |
| Gap: annual `get_ssb()` | Right | R44 *(proposed, #311)*: the first spawning record of the year |
| #307 review, question 1 | | R19: under the legacy preset the estimated parameters keep 0.2.0's number and scale |
| #307 review, question 3 | | #309 row: the harness's own changed-model test must stop editing `do_dynamics()` |

With the project lead: B1 (unrounded Dirichlet-multinomial) and B3.3 (b of a deviation fixed at a value other than 0, and in a profile).

**After the check of c9df59b6** (`review-2.md`: 0 blocking, 6 should-fix, 2 nits), all written in, head 7189c67e: old fits are matched to the new parameters element by element (by position `opal_baseline` would be off by 2,162 objective units); a directly edited timing row counts as edited; the calendar default uses `first_yr`, and the step "bundled model it names" is gone because no stored object names one; a recycled per-index parameter keeps one prior; B3.3 is now an open question in 13.2, and R35 and R46 no longer answer it.
