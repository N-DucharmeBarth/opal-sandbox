# Trend of the recruitment deviations: notes

Code: `tmp-311-recruitment-trend` in the fork, on part 2 of #311 (`tmp-311-stock-tables`), from which it takes `get_ssb()`.
`R/recruitment-trend.R`: `plot_recruitment_trend()`, `get_recruitment_trend()`. ENGINE-SPEC R64.

**Checked:** slope, error, p and autocorrelation against `lm()` and `acf()`; estimates and errors against `opal_estimates()`; shared,
fixed, weighted and random deviations; quarterly recruitment; draws. Seven deliberate errors, all noticed.

**Choices, *(proposed)*:**
* Names, and a table function that returns a list of three tables (trend, deviations, unfished).
* A deviation counts as informed up to 0.8 times the SD of its density, so `sigma_r / sqrt(lambda)`. Without valid standard
  errors all count.
* Time of a deviation: that of spawning. Deviations that share an estimate are one point at the mean of their times.
* Autocorrelation over neighbours only: none across a deviation that is left out.
* Draws: the test is that of their means. Not simulated.
* **No interval in the lower panel of a fit.** The stored standard errors are of the unfished biomass and not of its ratio to B0.
  From draws there is one. An output for the ratio would be a small change in the table `outputs`.
* For a list of models or a grid: one upper panel each, the numbers in the strip.

Pictures (made data, as in `../312-osa/trend.R`): `trend-drift.png`, `trend-constant-narrow.png`, `trend-two-models.png`.
