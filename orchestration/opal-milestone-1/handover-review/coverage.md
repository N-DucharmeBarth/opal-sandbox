# Where each finding of the hand-over review (part 1) and of #320 went

Checked 2026-12-24 against `dev` abd9c282 and the issue texts in this folder. Nothing is without a home.

| # | Finding (`report-part1.md`, section 5) | Home |
| --- | --- | --- |
| 1 | The fit does not hold its configuration | done, #348 |
| 2 | Seasons within a step | stage 6; import in #308 |
| 3 | Setup builds no derived tables | the new engine's setup, #298; DESIGN says so |
| 4 | No diagnosis of a start that is not finite | done, #347 |
| 5 | Outputs by engine position | done, #348 |
| 6 | No table of all estimates | #398 (user, 2026-12-24) |
| 7 | First age class cannot be age 0 | #360 (CONFIG-SPEC 5.2 `min_age` is reworded there) |
| 8 | Simulation through the interface | #363 |
| 9 | Several composition samples in one step | done, #347 |
| 10 | Rows by step number | done (`years =`); bias ramp in calendar years: #381 |
| 11 | Growth as length and SD at age | #391 |
| 12 | `share` has no verb | #381 |
| 13 | Default prior stays at the old start | done, #379 |
| 14 | OSA drops fleets with a small effective sample size | #312 (comment of 2026-12-23), open question in ENGINE-SPEC 13.2 |
| 15 | Two wrong setup messages | done, #347 |
| 16 | One y scale in `plot_cpue()` | #389 |
| 17 | Verb frictions | #381 |
| Table 2.1 | Initial-age bias adjustment | done, #379 |
| Section 4 | Outdated sentences of DESIGN and CONFIG-SPEC | corrected on `dev`, but for the `min_age` cell (7) |

#320 (`replication/summary.md`): silent missing standard errors #388; plot arguments #389; selectivity messages #390; empirical growth #391; units of `lf_addtocomp` #352; fixed selectivity at age and time blocks stage 5, #308; annual recruitment in quarterly steps stage 7; annual rows with an October model year #298.
