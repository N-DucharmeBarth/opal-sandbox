# `plot_recruitment_trend()` *(name proposed)*

**Decided by the project lead, 2027-01-01: both panels.** Draft: `../312-osa/trend2.png` (`figt2.R`, `trend.R`, `dyn.R`). After Merino et al. (2022), Fisheries Research 256, 106478, doi 10.1016/j.fishres.2022.106478: recruitment deviations with a trend are a sign that the model uses recruitment to explain something else, such as a change in catchability, which residuals of the fit do not show.

* **Above:** deviations with 95% intervals (pale where the data say little: SE above 0.8 sigma_r, *proposed*), the trend line, in colour where p is below 0.1; slope per 10 years, p, first-order autocorrelation, SD beside sigma_r.
* **Below:** unfished spawning biomass with the deviations of this fit relative to B0, **and the same model with all deviations 0** (decided by the project lead, 2027-01-01: the second line), the area between them shaded, B0 dashed: `trend3.png`. From the same fit, **no refit**. Without the second line the fall by the bias adjustment (Opakapaka: to 0.88) would look like the work of the deviations.
* **Table** with the numbers of both; a grid or a list of models gives one small panel for each (upper panel), as Figure 2 of the paper.
* From a fit, from draws (fast residuals of #312, MCMC), with fixed or random effects; deviations per year and per step; several recruitment events; shared deviations; initial deviations are not in the trend, the help says so; `sigma_r` estimated or not.
* **The test (settled by simulation, `../312-osa/decisions.md`):** the plain t-test of a linear trend on the estimated deviations of the years that the data inform, as in the paper: false alarms 12.5% at 10%, finds catchability growing 3% a year in 48% and 6% in 91% of data sets. The first-order autocorrelation stands beside it; the help says that correlated recruitment gives more false alarms. Not on drawn deviations (weaker).
* **No verdict:** not in `opal_check()`, no pass or fail. The help says that 0.1 is the paper's limit and arbitrary, that a real change in productivity looks the same, and what to look at next (time-varying catchability, M, the model without deviations as a sensitivity run).
* Credit to the paper in the help; code is opal's own. In the article on diagnostics and in "A first assessment on the new engine", one figure.

In part 2 of #311, as its own pull request; the fast residuals of #312 show it beside theirs.
