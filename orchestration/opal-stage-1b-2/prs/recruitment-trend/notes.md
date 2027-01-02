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

## After the review (`review.md`, `triage.md`)

* **The line without deviations** (own commit, bdc78d91): the same model with all deviations 0, initial and fixed ones too, dark beside the
  blue line, the area between them shaded, as in `trend3.png`. Column `no_deviations` in `unfished`. Opakapaka ends at 0.88. For draws the
  median over the draws, and their 95% interval is now dotted, because the shading has another meaning.
* Without valid standard errors the caption says that all deviations are in the line, and no longer speaks of pale points.
* Help: p below 0.1 in 10, 17, 28 and 40% of cases at an autocorrelation of 0, 0.2, 0.4 and 0.6; why the dark line is below B0.
* Strip "Unfished / B0". Same order of columns for a fit and for draws. Deviations that are all equal: no trend, p = 1.
* A caption line for draws: the test is that of the means.
* Tests for `sigma_r` of the fit, the limit of 0.1 and pale points.

## Gemini's review of 9c628ef0 (`gemini-review.md`, part B)

All reproduced; the new tests fail on the code before.

| Point | Done |
|---|---|
| B1, question 1 | autocorrelation of the residuals from the line, over pairs of consecutive spawnings; fixed, left out and shared ones have none. `NA` in words: "no neighbours for an autocorrelation" |
| B2 | the standard error without data is **asked of the objective**: twice the difference of its deviation term at 1 and at 0 is the precision. So it follows the count and the weight that the objective has, today and with `deviation_terms` of #361 (read in `361-bias-adjustment`, not merged here; nothing has to change then). One missing standard error beside others leaves its deviation out |
| B3 | `deviation_map$r0` set to 0 too, as long as it exists (#361 takes it away); B0 from the pass |
| B4 | failed scenarios left out with a message (`plot_scenarios_left_out`); a model without deviations keeps its panels with the words; no word of a line that is not drawn; years of their own where models differ in them |
| Question 2 | line black and thicker; the lower axis still from 0 |
| Nits | "from step to step", "(median)" for draws, one model for all draws where nothing else is drawn, three models in the test |

**False alarms, calculated again** for the number that is now shown (20,000 series of 30, `p < 0.1`): at an autocorrelation of recruitment of 0, 0.2, 0.4 and 0.6
the residuals have on average -0.06, 0.10, 0.26 and 0.42, and p is below 0.1 in 10, 18, 27 and 41%. The help has this as a table, because a
user sees the number of the residuals and not the true one.

**With #361 (#452) merged in** all tests of the trend passed without a change to it. The SD without data has a prior on a deviation in it now too, asked of the
objective in the same way. Deviations for each year (`deviations = "per_year"`) are one point a year, neighbours of the next year: tested. Head 94828ae4.

**Final head: 094bc2ba, 2027-01-02.** Whole suite on 94828ae4, which differs in two expectations of `test-selectivity-units.R` only
(`../311-tables-plots/notes-2.md`). `pr-draft.md` is in its final form.

**Final head with the chain before it, and the checks on it:** see the end of `../398-fit-report/notes.md`.
