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
