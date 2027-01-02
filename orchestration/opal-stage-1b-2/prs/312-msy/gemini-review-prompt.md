You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one branch, before its pull request opens. Report only: do not change the branch, push, or write on GitHub.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-312-msy && cd opal-review-312-msy
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork tmp-312-msy
  git checkout --detach 9df11db6
  git diff f75f24de 9df11db6     # the change; f75f24de holds other pull requests, not under review
Use R 4.6.2 (the version opal's CI and the sandbox use).
Read the diff in full and the code around it, plus sections 4, 5 and 7 of dev/ENGINE-SPEC.md (the walk, catch and the cap, recruitment) and R/opal-reference-points.R. If R is available, run
  Rscript -e 'Sys.setenv(NOT_CRAN = "true"); devtools::test(filter = "msy|equilibrium|reference-points|gate")'
and reproduce any claim you make.

What the branch does (issue #312): `opal_msy()` works on models set up with `engine = "event_walk"`. One model year of the engine is repeated for ever, with harvest rates in place of the catch, so that seasons, the times of fishing, spawning and settlement, and partitions are those of the model.

Intended (report code that does not do this, not the decision itself):
1. Decided by the project lead: MSY is based on time periods that the user gives (`period`, by default the last model year), for the mix of fleets, selectivity and biology alike; `biology_period` gives the biology its own; opal says when something changes within a period. Weights by hand stay possible.
2. Decided: two sexes and seasonal models are covered by the calculation. `opal_setup()` refuses partitions by sex until a later stage, so tests reach them on the engine only.
3. Harvest rates are averaged, each season over its own steps; where selectivity changes, the average of the harvest rate at age is meant. A season without a step in the period is an error.
4. MSY is per year, also in a quarterly model; that of the engine of 0.2.0 is per step and is not changed.
5. The equilibrium has no recruitment deviations and no bias adjustment.
6. A fleet counts only in the seasons in which it fishes; the engine of 0.2.0 takes it in all of them.

Known, no need to report: continuous F is refused; B0 as the denominator where biology changes over time is an open question for a later stage.

Look for (examples, not a checklist):
- an equilibrium that the engine itself does not settle at: several settlements a year, spawning and settlement in different steps, a model year that starts in October, `min_age` 0, a plus group, several catches in one step, catch in numbers, a natural mortality or maturity that changes over time, two sexes;
- a maximum that is not the global one, lies at the upper limit of the search, or fails without a word; a steepness near 0.2 or 1;
- `f_multiplier`, shares and yield by fleet, weights by hand, and the units of each;
- periods: both ends, decimals, a period across several selectivity blocks, incomplete last years, fleets without catch;
- MCMC draws: each draw with its own biology and selectivity; status probabilities;
- messages, help or printed results that are false;
- code that could be simpler without another result; tests that would pass with the code they test changed.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
