# Profile plots by component and by fleet

**Decided by the project lead, 2027-01-01 (Hawaii):** `plot_opal_profile()` gets an option with one line for each component of the objective, and one with the lines of a component by fishery (and index) where that makes sense, "not dissimilar to the r4ss PinerPlot". A small pull request of its own, after 441 and the names.

**What it is for:** to see which data or penalties determine a parameter. Example run on 441's code, Opakapaka, B0 from 3,000 to 7,000: the penalty on recruitment deviations rises by 13.7 at 3,000, the index by 0.7. Such a table had to be rearranged by hand.

**To build** *(names and details proposed)*

1. `plot_opal_profile(x, name, type = )`: `"total"` (as now, the default), `"components"`, `"fleets"`. In all: the change from the lowest value of each line over the points, as in r4ss's `SSplotProfile()` and `PinerPlot()`; the total as a thicker line; the fit's value marked; points that failed the check visible; no line through a value that was not fitted. Components that are 0 or do not change by more than a small fraction (an argument, as r4ss's `minfraction`) are left out, and the caption says which.
2. `"fleets"`: panels by component that has fleets: index, length and weight compositions; the lines are fleets or indices, by their labels, and the component's sum. Priors by parameter as a further panel if it costs little. An argument `component =` for one panel.
3. **Numbers:** the profile has only totals by component. It needs the terms by fleet of each point: from the numeric pass that the point has anyway. Add them as a table beside `components` (value, component, fleet, objective, and the weight included as in the objective), so that they sum to the component to rounding. An older stored profile: calculate them from its fits, or say that the profile has to be run again.
4. `opal_derived(x, "profile")`: say in the help which table is which, with the wide table as an example that runs.
5. Engines: components on both, since they are stored on both; fleets on the new engine. On 0.2.0's engine an error that says so, unless it is a few lines.
6. Both forms of names (`names =`) work. Colours that can be told apart, also with many fleets (line types or panels); axis text in plain words ("Change in negative log-likelihood"); house style of opal's plots.

**Credit:** the idea is r4ss's (`SSplotProfile()`, `PinerPlot()`); say so in the help and NEWS, with the reference for Piner plots, looked up, not from memory. Write opal's own code: do not copy r4ss's.

**Not:** no change to what a profile fits; no management quantities in these plots.

**Base:** `301-parameter-names` (0464cfb6; it holds 441). Branch `tmp-profile-plot-components`. Look at #311 (tables and plots of the new engine) for its conventions; the function's name and arguments must fit there.

**Done when:** terms by fleet sum to the components on the four bundled models; plots looked at, as pictures, for Opakapaka, io_yft (many fleets) and a model with one index, and sent as PNG in this folder; tests, mistakes on purpose, whole suite counted from the results, R CMD check; draft, notes, NEWS. First in at most 8 lines: the shape of the new table, the arguments, and what a profile grows by; then go on.

**Added by the project lead, 2027-01-01:** an option to connect the points with a line, in the total view too (it has only points today). Orchestrator *(proposed)*: on by default, straight segments, broken where a value was not fitted.
