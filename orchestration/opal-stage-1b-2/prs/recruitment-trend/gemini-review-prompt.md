You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one branch with two changes, before their pull requests open. Report only: do not change the branch, push, or write on GitHub.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-311b && cd opal-review-311b
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork tmp-311-recruitment-trend
  git checkout --detach 9c628ef0
  git diff fd8fcae3 48c05187     # change A: tables and plots of the stock
  git diff 48c05187 9c628ef0     # change B: the recruitment trend
What is in fd8fcae3 (the fit to the data, and other pull requests) is not under review.
Use R 4.6.2 (the version opal's CI and the sandbox use).
Read both diffs in full and the code around them, plus sections 5, 6, 10 and R44 of dev/ENGINE-SPEC.md. If R is available, run
  Rscript -e 'Sys.setenv(NOT_CRAN = "true"); devtools::test(filter = "stock-tables|stock-plots|recruitment-trend|gate")'
and reproduce any claim you make. Draw the plots and look at them.

What change A does (issue #311, second part): `get_ssb()`, `get_numbers()`, `get_catch()`, `get_f()`, `get_recruitment()` and `get_selectivity()` give the stock and its fisheries as long tables in calendar time, by model step or by year, at the fit or for each MCMC draw (new engine). The plots of biomass, recruitment, catch, harvest rate, initial numbers and natural mortality work on the new engine, those of biomass and recruitment with a 95% band.
What change B does: `plot_recruitment_trend()` and `get_recruitment_trend()` (name proposed) show whether the recruitment deviations have a trend, a sign that the model explains something else, such as growing catchability, with recruitment.

Intended (report code that does not do this, not the decision itself):
1. Decided: `get_recruitment()` and `get_selectivity()` have a new meaning; the functions of that name of the 0.2.0 engine are internal now.
2. Each quantity is brought to a year by the rule that fits it: numbers and biomass at the start of the year, catch and recruits added, fishing mortality as an annual rate.
3. Decided by the project lead: the trend plot has two panels. Above: the deviations with 95% intervals and a straight line with its test, after Merino et al. (2022), doi 10.1016/j.fishres.2022.106478. Below: the unfished spawning biomass with the estimated deviations relative to B0, and the same model with all deviations at 0, with the area between them shaded. The second line is not at 1, because of the bias adjustment.
4. The test is a plain t-test on the deviations that the data say something about. The help gives its false alarms, with independent deviations and with autocorrelated ones.
5. No result of any model changes.

Known, no need to report: fishing mortality of partitions and areas comes with later stages; the test finds a small drift (3% a year) in about half of the cases only.

Look for (examples, not a checklist):
- a wrong value, unit, year, step or fleet in a table: seasons, a model year that starts in October, `min_age` 0, catch in numbers and in weight, fleets without catch, catch that the cap of the harvest rate does not let the model take, incomplete last years, settlement in another step than spawning;
- annual fishing mortality from pulses and from several catches in one step; depletion with each of its two denominators;
- draws: one value for each draw, parameters that are fixed or shared, random effects, deviations fixed at a value other than 0;
- a band that is not the 95% interval it says it is; standard errors that are missing or invalid without a word;
- the trend: which deviations count as informed, the slope and its unit (per 10 years), quarterly recruitment, the line of the model with all deviations at 0, captions and help that are false;
- a plot that an assessment scientist would misread;
- code that could be simpler without another result; tests that would pass with the code they test changed.

Output: a markdown report, with change A and change B apart. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
