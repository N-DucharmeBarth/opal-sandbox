# Rulings on Gemini's review of a9cd67b6 (`gemini-review.md`), 2027-01-01

No check passes that should fail, and no range of a management quantity is stored or shown. The findings are about what opal says when a check fails, and about time. Run again by the orchestrator: B1 (R-hat 0.998, tail sample size NA), B2 (two chains that stand at 650 and 670 for 500 iterations: R-hat NA), S2.

| Finding | Ruling |
| --- | --- |
| B1 a sample size that is not known fails the check without a reason | Fix: named, and the known ones are judged beside it. The check stays failed |
| B2 chains that stand at different values are called "too few iterations" or "not finite" | Fix: whether a quantity is finite is stored on its own; chains that do not move but differ get R-hat Inf and a reason of their own ("the chains stand at different values"). In two iterations of four chains posterior gives an R-hat in my run: look at which case gives NA before you word it |
| S1 which draws are kept, and why, when something else than the two limits differs | Fix |
| S2 "1.010, above 1.01" | Fix; also for limits with more decimals |
| S3 23 minutes for an answer that the stored numbers give at once | Fix |
| S4 a test that proves nothing | Fix |
| N1 the capped sample size, said twice | Fix, and given once per call (usability finding 15) |
| N2 | As it is, unless it gets simpler |
| Question 1: grids saved before this change | Such a grid was checked with the old limits; `opal_grid_draws()` checks the members again when the record has no quantities, with a message. If that takes long for large grids, stop with the call to run instead: tell me what it costs |
| Question 1, second part: a check made again is thrown away | Keep it in the object |
| Question 2: seasonal data lists of 0.2.0 | The help says it for both |
