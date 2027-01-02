# Triage of the Gemini review of 48c05187 (A, stock tables) and 9c628ef0 (B, recruitment trend), 2027-01-02

A1, A4, B1, B2 and B3 read in the code by the orchestrator: as reported. Reproduce each before the fix, a test that fails before; say so if one is not true. Fixes on a branch for each part, on top of its head.

| Point | Ruling |
| --- | --- |
| A1 `get_selectivity()` stops on curves that the walk does not use; 1 instead of 0 for a partition without a curve | Fix |
| A2 model without any catch | Fix; `plot_catch()` with a clear error |
| A3 spawning step of recruits that settle in another step | Fix from `inputs$settlement` |
| A4 time of a flow by step | Use the start of the step for all flows by step, not the first removal of any fleet: one rule, said in the help |
| A5 order of fleets in `get_f()` | The order of the data; fleets without any catch stay out, as in `get_catch()`, and the help says so (**decided by the project lead, 2027-01-02**) |
| A6 bands and labels, five points | All five; for the third one a gap in the band |
| Nits of A | All |
| B1 autocorrelation, three ways | Fix: neighbours are consecutive spawning events of the model, shared and fixed ones have none; `NA` is said in words in the subtitle |
| B2 shared deviations counted as informed | Fix: the SD of the prior by the number of terms that the objective has for the value, which after 452 (#361) is one under the default preset and one for each element under the legacy one: take it from the objective's own table, not from a copy of the rule |
| B3 fixed deviations in `r0`; B0 by division | Fix; B0 from the pass |
| B4 grids with a failed scenario, models without deviations, captions, x-axis | All four; a model without deviations keeps its panels, above with the words "no deviations estimated" |
| Nits of B | All |
| Question 1, autocorrelation without the trend | **Yes: of the residuals from the line.** A trend by itself makes neighbours alike, so the number shown today is too high where there is a trend. The table of false alarms in the help: calculated again for this number if it changes |
| Question 2, line hard to see; lower axis from 0 | Trend line thicker and black where there is no trend; the axis stays at 0, as shown to the project lead |
| Question 3, axis label; `plot_hrate()` | "Spawning output / B0"; the largest harvest rate in the strip of each panel |
