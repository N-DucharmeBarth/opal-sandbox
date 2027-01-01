You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one branch, before its pull request opens. Report only: do not change the branch, push, or write on GitHub.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-311 && cd opal-review-311
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork tmp-311-data-fit tmp-360-302
  git checkout --detach fd8fcae3
  git diff 8044a5ff fd8fcae3     # the change; 8044a5ff holds other pull requests, not under review
Use R 4.6.2 (the version opal's CI and the sandbox use).
Read the diff in full and the code around it, plus sections 10 and R49, R54 to R56 of dev/ENGINE-SPEC.md. If R is available, run
  Rscript -e 'Sys.setenv(NOT_CRAN = "true"); devtools::test(filter = "data-fit|mean-size|composition-schemes|outputs-by-name|gate")'
and reproduce any claim you make. Draw the plots and look at them.

What the branch does (issue #311, first part, and #389): a user sees how a model fits its data. Three tables, `get_composition_fit()`, `get_index_fit()` and `get_mean_size_fit()` (new engine), give observed and expected values as the likelihood compares them, with standard deviation, sample size, theta and weight. Three plots, on both engines: `plot_composition()`, `plot_cpue()` and the new `plot_mean_size()`.

Intended (report code that does not do this, not the decision itself):
1. Decided by the project lead: `plot_composition()` first adds the samples of each fleet, weighted by their effective sample size (their weight in the fit); `by = "sample"` shows each one. The plot says that a misfit over time does not show in a sum.
2. Decided: `plot_mean_size()` shows each sample's mean with its 95% interval as a point with a bar, the expected mean as a line; `show = "quantiles"` shows 10, 50 and 90% of the sizes, observed and expected. After Francis (2011), TA1.8.
3. Decided: `plot_cpue()` has 95% intervals, a thick bar for the standard deviation given with the data and a thin one with the estimated extra standard deviation where there is one; each index has its own y-axis, the seasons of an index share one.
4. Expected values come from the functions of the objective, not from a copy. No result of any model changes.
5. Samples in steps without catch (legacy preset) are compared with equal proportions by a rule of opal 0.2.0: they are left out of the sum, and the plots say so. Data of weight 0 are shown as such.

Known, no need to report: the intervals do not contain the uncertainty of the estimates; no MCMC draws yet; the line of `plot_cpue()` does not break over missing years.

Look for (examples, not a checklist):
- a wrong expected value, standard deviation, mean, quantile or interval: each likelihood, `lambda`, `var_adjust`, `n_cap`, `add_to_comp`, pooled or truncated tails, theta fixed or estimated, samples by sex, length and weight for one fleet, other units, creep, hyperstability, both units of catchability, `min_age` 0;
- a row at the wrong time, season, fleet or bin; rows lost or doubled without a word;
- a plot that an assessment scientist would misread; captions or help that are false;
- results of the engine of 0.2.0 that changed beyond what is listed;
- code that could be simpler without another result; tests that would pass with the code they test changed.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
