# Triage of the Gemini review of 9df11db6 (`gemini-review.md`), 2027-01-02

Points 1 to 4 and 7 read in the code by the orchestrator: as reported. Fixes on top of a077c4fd, a test for each that fails before; say so if a point is not true.

| Point | Ruling |
| --- | --- |
| 1 maximum missed: very low steepness, or several peaks | Fix both: the search starts where there is a yield, and every local peak of the grid is refined. Gemini's three models as tests; time for IO yellowfin and for 1,000 draws before and after |
| 2 weight averaged with harvest rates | Fix as proposed. The project lead's decision: biology is the plain average over the steps of its period, selectivity the average with harvest rates as weights. So both the same with and without `biology_period`, no jump. The help says it in one sentence each. No effect today for users: biology that changes over time comes with stage 8 |
| 3 `r_msy` without the share of a settlement | Fix |
| 4 no harvest rate lasts: factor above 0 and two sentences that disagree | Strict `>`, `NA` for the factor and the rates, one sentence |
| 5 `2016.0` is `2016` in R | The help is wrong: fix, and name the table with `year` and `step_in_year` for single quarters; error text in calendar time for decimals |
| 6 selectivity 0 at all ages | A classed error at the fit; an unresolved row for a draw |
| 7 iteration stops early above the crash | Fix |
| 8 messages before an abort, unfished years proposed, fleets with weight 0 | All three |
| 9 weak tests | All three |
| 10 to 12 | All; 12 with a comment that several pulses come with #308 |
| Question 1, scale of shares by hand | Keep: where selectivity is 1, as in the help and 0.2.0. One sentence that a dome-shaped fleet then takes less at any age |
| Question 2, spawning in one season only | `resolved` asks for spawning in the year, not in the last season; which season `b_msy` shows is noted for stage 7 |
