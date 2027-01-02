# Decisions for the residuals of #312

**Project lead, 2027-01-01: in models with random effects the fast residuals (one draw of the random effects given all data) are the default.** The help has a note that they can hide things, above all a slow change in an index, and recommends the exact residuals as a last step before an assessment is final. The exact ones stay available, also for chosen data, years and fleets (the indices alone).
* *(proposed)* The table and the plots name the kind of residual; the message of each call says it in a sentence.

**Asked for by the project lead: a diagnostic plot of the trend in recruitment deviations,** after Merino et al. (2022). Proposal below, with a picture (`trend.png`, `trend.R`, `figt.R`), not decided yet.

## Proposal: `plot_recruitment_trend()` *(proposed)*

* **Above:** the deviations with 95% intervals, pale where the data say little (SE above 0.8 sigma_r), the fitted trend, in red where p is below 0.1; the slope per 10 years, p, the autocorrelation, the SD beside sigma_r.
* **Below, on request:** spawning biomass with and without deviations (one more fit): is the scale carried by the production function or by the deviations?
* **For a grid:** a small panel for each model, as Figure 2 of the paper.
* **The test:** linear trend with first-order autocorrelation, over the years that the data inform. The paper tests the point estimates (`funtimes::notrend_test()`, Student's t). Point estimates are shrunk and correlated, so how often this gives a false alarm has to be found by simulation first; with random effects the test can use the drawn deviations.
* **No verdict:** it is no part of `opal_check()`, and the limit of 0.1 is the paper's, which calls it arbitrary. A trend can be a real change in the stock.

Example (Opakapaka, penalised): catchability constant: -0.02 per 10 years, p = 0.53, B0 4,560 t with and 4,440 without deviations. Growing 3% a year from 1990: +0.10, p = 0.002 (0.0001 without autocorrelation), B0 5,880 and 4,410.

**Project lead, 2027-01-01: the upper panel is useful; not convinced of the lower one** (spawning biomass with and without deviations), and asks for another way to show the effect of the deviations on the unfished population. Answer: that panel compares two fits, in which everything else is estimated again, so it does not show the effect of the deviations. *(proposed)* instead: the unfished spawning biomass with the deviations of this fit relative to B0 (opal's `dynamic_unfished_spawning_biomass`), from the same fit, no refit; `trend2.png`. With constant catchability it stays within 0.77 and 1.07; with the drift it goes from 0.65 (1990) to 1.57. No limit and no verdict. The model without deviations stays what it is, a sensitivity run (ASPM), and is not part of this plot.

## Measured since (2027-01-01, #312's session)

* **Exact residuals of the indices alone:** about 63 evaluations a value, each much slower along a walk than at the fit: IO yellowfin (176 values) about 2 days on one core, WCPO bigeye (268) about 18 days, on a loaded machine. My estimates to the project lead (10 h and 1.5 days, then 20 h and 3 days) were too low; corrected the same day. Kept Hessian and 3 cores would give about 6 h and 2 days (not built).
* **The last 20 years are enough for a slow drift:** 40 years, catchability growing 2% a year, 51 data sets: the mean of the exact residuals finds it in 100% from all, the last 30 or 20 years and 94% from the last 10; the draw in 22 to 27%. The SDNR finds 45 to 67%: **look at the mean of the late residuals.** So the summary of `opal_osa()` shows the mean beside the SDNR, and the recommended last step is the exact residuals of the indices in the last 20 years.
* **Test of a trend in the deviations** (30 years, all estimated, at 10%): t-test on the estimates: false alarms 12.5% (200 sets, +-2.5), finds 3% a year in 48% and 6% in 91%. With autocorrelation: 15, 49, 91%. On drawn deviations: 10, 25, 61%. So *(ruling)* the plain t-test on the estimates, as in the paper; my claim that allowing for autocorrelation is needed is not supported in models whose true deviations are not correlated. With correlated recruitment the plain test will give more false alarms (not simulated): the plot shows the autocorrelation, and the help says so.

## MSY on the new engine

**Project lead, 2027-01-01: MSY is based on an average of years that the user gives; the default is the last year.** Weights given by hand stay possible. The result says which years and which mix were used.
* **Project lead, 2027-01-01: time periods that the user gives, rather than only years; they apply to everything: the mix of fleets, selectivity and biology.** With two additions: the period for the biology can be given apart, and opal says when something changes within the chosen period.
* *(my reading, told to the project lead)*: a period is any stretch of model time in calendar terms, from one step to several years, and several stretches can be given (`period = c(2015, 2022)`; quarters as in the rest of opal). In a model with seasons each season is averaged over its own steps in the period, because the yearly cycle of the equilibrium needs all of them; a season without a step in the period is an error that names it. The default is the last model year, all its steps.
* *(proposed)*: a fleet without catch in the period has the share 0, and a message names it; the average is of harvest rates, not of catches; the names of the arguments (`period`, `biology_period`).
* **Project lead, 2027-01-01: MSY covers two sexes and seasonal models right away,** everything that the engine runs with pulse catches; continuous F stays refused until the engine has it. Check: the engine itself, fished at the MSY level for a long time, settles at the same biomass and catch.
* **Limit, checked in `R/opal-setup-stage.R` (2027-01-01):** `opal_setup()` refuses partitions by sex until stage 11a (planned March to early April 2027). So the calculation of MSY covers two sexes now and is tested on the engine, but users reach it with stage 11a; seasons work at once. I had told the project lead that the engine "already handles" two sexes; corrected to them.
* **Differs from 0.2.0:** a fleet counts only in the seasons in which it fishes; 0.2.0 took it in all of them (1.3% in the MSY of IO yellowfin, from the worker's notes). Say it in the help and NEWS.
* **The worker's four choices on MSY (2027-01-01), agreed by the orchestrator, to be told to the project lead:** weights by hand are shares of a year's harvest rate, each fleet keeping its pattern of the seasons; a period may have parts of years (the result prints the steps used); selectivity that changes within the period is averaged weighted by harvest rate; MSY is per year, where 0.2.0 gives it per step in a quarterly model.
* **Project lead, 2027-01-02: keep the average of selectivity weighted by harvest rate** (not by catch): mean harvest rate at age over the period, by fleet and season.
