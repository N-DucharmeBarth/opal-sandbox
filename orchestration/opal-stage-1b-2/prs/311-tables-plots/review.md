# Review of #311, part 1 (`tmp-311-data-fit` at 1f7fc37d, its own commits on fa4c2822)

**Verdict:** the three tables are right. Nothing blocks. Six things should be fixed, all but the last in the plots: the first look at
compositions can show a misfit that the fit does not have (1 to 3).

The calls below need the test helpers (`testthat::source_test_helpers("tests/testthat")`, opal's namespace attached) and
`counts <- cbind(c(2,30,20,40,7,1), c(1,7,40,20,30,2), c(0,10,20,10,5,5))`.

## Blocking

None.

## Should fix

**1. `plot_composition()` adds Dirichlet-multinomial samples with weights that they do not have in the fit.** `design.md` 3 gives `n`
as "the weight that they have in the fit". That is true of the multinomial only. What a sample counts for is the effective n,
`1 / .opal_sampling_factor()`, which `opal_data_weights()` reports. The Dirichlet-multinomial is the default preset's likelihood, and
with a small theta all its samples count nearly alike.

```r
big <- cbind(c(0,10,20,300,500,170), c(5,20,10,3,2,0), c(5,20,10,3,2,0), c(5,20,10,3,2,0))
x <- s301_object(fit_config(fit_samples(2001:2004, big), distribution = "dirichlet_multinomial", theta = 5))
plot_composition(x)
```

n is 1000, 40, 40, 40; effective n is 5.97, 5.33, 5.33, 5.33. The plot is the first sample alone (observed mean 80.9 cm; 51.4 cm with
the effective n). Use `1 / .opal_sampling_factor(n, theta, distribution)` as the weight: nothing changes for the multinomial, and both
engines have the columns. The help, R63 and `design.md` say `n`. The project lead decided on the sum, not, as far as
`decisions.md` says, on the weight.

**2. Samples compared with flat proportions are in the sum, and turn the misfit round.** Legacy preset, steps without catch. `io_yft`
at its starting values, mean length in cm of the summed samples:

| Fleet | Flat samples | As plotted: observed, expected | Without them: observed, expected |
|---|---|---|---|
| `fleet_10` | 24 of 116 | 62.9, 68.9 | 61.7, 58.8 |
| `fleet_12` | 29 of 135 | 82.6, 84.2 | 82.6, 79.0 |

The plot says "expects fish that are too large", the samples that inform the fit say the opposite. In `plot_mean_size()` one sees steps and
the help explains them; `plot_composition()` shows nothing and neither its help nor its caption speaks of it. Leave these samples out of
the sum and say how many in the caption, or at least say that they are in it.

**3. Samples that the likelihood compares in the same bins are not added when their own bins end elsewhere.** The sum groups by the
widened edges, which depend on each sample's own range. Data without rows for empty end bins (common in long tables) fall apart into many
panels, although `min_size` and `max_size` give them one scheme:

```r
s <- rbind(fit_samples(2001, counts[, 1]), fit_samples(2002, counts[, 2])[1:5, ])
x <- s301_object(fit_config(s, distribution = "multinomial", max_size = 80))
length(x$engine_inputs$schemes)                       # 1
unique(plot_composition(x)$data[c("row", "samples")]) # "1 sample, 5 bins (set 1)", "1 sample, 5 bins (set 2)"
```

Group by the bins before they are widened, and draw the widest end bins of the group.

**4. Data of weight 0 are treated in three ways.** `plot_mean_size()` has open points and a caption. `plot_composition()` leaves the
fleet out without a word, and asked for it alone says "No included compositions match this selection", not that the weight is 0.
`plot_cpue()` draws an index of weight 0 exactly like a fitted one, so a user reads a fit that was never made:

```r
plot_cpue(s301_object(s301_quiet(weights(s301_config(estimate = "B0"), "index", lambda = 0))))  # filled points, no caption
```

The frame of `plot_cpue()` has no `lambda`. Open points and the same line in the caption would do.

**5. Bars and captions.** (a) `plot_cpue()` draws one SD (about 68%), `plot_mean_size()` 95%, and `plot_cpue()` has no caption. Side by
side the index looks fitted worse than it is. Say it under the plot, or use 95% in both. (b) The caption of `plot_mean_size()` says "the 95%
interval of their likelihood". With a `lambda` other than 1 that is not so for a multinomial: `simulate()` and the index residuals use
the SD that the weight implies. With `lambda = 0.25` the interval holds 67% of the samples simulated from the model, SD of the
residual 2.0. Someone who has already down-weighted with `lambda` is told again that the samples have too much weight. R63 decides this
*(proposed)*; I would put `lambda` into the SD for the multinomial, or name the weight in the caption when it is not 1. To be settled
before #312 takes `residual`.

**6. Nine of my twelve deliberate errors went unnoticed** by the three
new test files:
* 0.2.0's frame: `n` not rounded for the Dirichlet-multinomial; `theta` of the Dirichlet n times too large; samples with no fish let in at
  weight 0. The two engines are compared with the multinomial only (I compared all three likelihoods with both kinds of tails: equal to 2e-14).
* `theta` taken from the starting values and not from the fit.
* Model unit of weight bins wrong (no test with weight bins in another unit).
* `plot_cpue()`: bar without the extra SD (the data are tested, the bar is not); limit of the shared scale without the expected line.
* `plot_mean_size()`: band drawn from the observed quantiles; no panel for each sex.

## Nits

* All fish in one pooled bin (`min_size = max_size = 100`): `sd` 0, `residual` NaN, and quantiles 12, 60, 108 beside a mean of 110, because
  a single bin keeps its widened edges in `.opal_binned_quantiles()`. NA for the residual, and the bin itself for the quantiles.
* `add_to_comp` narrows the scatter of the multinomial, which `sd` ignores: SD of the residual of a mean 0.91 with 0.01 and 0.66 with 0.05
  (6 bins). Nothing at 1e-8. One sentence in the help.
* Small theta: the interval is far from normal (theta 0.5, three pooled bins: it holds 100%). With an estimated theta the bars widen with the
  misfit, so "about 95% inside" is then no evidence of a good fit. Worth a sentence, as it is the default likelihood.
* `plot_mean_size()` prints "geom_line(): Each group consists of only one observation" for each panel of lone samples (8 times for `io_yft`).
* `plot_cpue()` draws its line across a gap of years where `plot_mean_size()` breaks it. As before, but now they stand side by side.
* `year` is the model year in the tables, `years =` the calendar year in which the step ends. With model years from October these differ for the
  first quarter. The help of `years` could say so.
* The `.opal_plot_samples_new()` check names `plot_composition` also when `plot_mean_size()` calls it.

## Checked and right

* **SD by simulation from the model** (`simulate()` of the object, 400 or 2000 draws of 5 samples, the constant added as setup does). SD of the
  standardised residual of a mean, and share inside the 95% interval:

| Case | SD | Inside |
|---|---|---|
| Multinomial; with `n_cap` and `var_adjust`; pooled; truncated; n = 3 | 1.00 to 1.01 | 0.947 to 0.961 |
| Dirichlet-multinomial, theta 9; with `n_cap` and `var_adjust` | 1.00 to 1.01 | 0.954, 0.958 |
| Dirichlet, theta 0.5; with a constant of 0.01 and truncated | 0.98, 1.02 | 0.956, 0.945 |

  The factors also follow by hand from the variances of the three distributions. TA1.8 of Francis (2011) is cited for what it is.
* **The objective back from the rows:** index with creep, hyperstability and extra SD; a fit with random effects; compositions with
  `min_age` 0 and 1.
* **Place and time:** samples outside the years, `use = FALSE` for one of two indices (`row` stays right), length and weight for one fleet, model
  years from October. Two samples of one fleet, type and step are refused by `opal_setup()`, so only the sexes can share a step.
* **Both engines,** Opakapaka in the legacy preset, three likelihoods, `accumulate` and `truncate`, `var_adjust` 2: means, bars and sums equal.
* **Likelihood per fleet:** `distribution`, `n`, `theta` and `lambda` are read by sample. Finding 1 matters more with it.
* **Looked at:** 1, 2, 3, 15 and 25 fleets, a gap of years, one sample, quantiles, narrow and wide. Readable but for the points above.
* The three test files pass (287 checks, 18 to 28 s each). `io_yft`: 0.3 to 3.4 s a call.

**Not checked:** the branch on #302 (`tmp-311-on-302`) and averaged catchability; `opal_baseline` against 0.2.0's engine; a full run of the test
suite; R CMD check; a model by sex beyond the worker's own test.

# Check of the fixes (fd8fcae3)

**All six findings and the nits tried are fixed. Two new points should be fixed, both small.**

**A. 0.2.0's engine: a sample that is both without catch and of weight 0 is drawn with the flat line as a prediction.**
`.opal_compositions_without_catch()` leaves out fleets of weight 0, so `.opal_plot_samples_old()` has `flat = FALSE` for them; the new engine
has `TRUE`. `io_yft` with `weights(cfg, "length_composition", target = "fleet_12", lambda = 0)`: 29 flat samples in `plot_mean_size()` on
the new engine, none on the old one. Only the plot of weight-0 data is wrong.

**B. `plot_cpue()`: with an extra SD the open points of weight 0 cannot be seen.** The thick bar is drawn over the point and hides the ring, while
the caption speaks of open points:

```r
cfg <- s301_quiet(parameter_values(s301_config(estimate = "B0"), "index_extra_sd", init = 0.3))
plot_cpue(s301_object(s301_quiet(weights(cfg, "index", lambda = 0))))
```

Draw the bars first and the points on them, the open ones filled white.

**Nits:** `plot_composition(by = "sample")` shows the flat samples with a flat line and no word in the caption (`io_yft`, `fishery = 10, years =
32:33`). With `show = "quantiles"` the crosses do have a bar, which the help denies.

**Checked**
* Weights of the sum, by hand for the three likelihoods: observed and expected equal to rounding. Dirichlet-multinomial, theta 5: n 1000 and 40
  count 5.97 and 5.33.
* SD with `lambda`, against `simulate()` (400 draws of 5 samples): multinomial at 0.25 and 3, SD of the residual of a mean 0.98 and 1.01,
  95% and 94% inside. Dirichlet kinds at 0.5: `NA`, no bar, and the caption says why. Index at 0.25: twice the SD.
* Bars: 95% in both plots; thick from the data, thin with the extra SD.
* Left out and said: weight 0 and flat samples by fleet with their number, also in the error when nothing is left. Same bins in the
  likelihood: one panel.
* Both engines on `io_yft` with weights of 0, 0.5 and 1: sums and indices equal, mean sizes too but for A.
* The nine errors that went unnoticed are all noticed now. The three test files pass (405 checks).

Not checked: the merge with #302 beyond the call that now has its fourth argument; the whole suite.

**5ce44179 (`tmp-311-data-fit-fixes`): A and B are fixed.** `io_yft` with `fleet_12` at weight 0: the two engines mark the same flat samples and are equal. Open
points lie on their bars and can be seen. Flat samples drawn alone are named in the caption. I ran these cases, not the test files.

# Look at the fixes of Gemini's review (0ade7a89)

**Right, but for S3, which is fixed for data with months only. That should be fixed; nothing blocks.**

**S3. Observations given by `season` are still lost.** Such data have `month` `NA`, and `.opal_plot_first_seen()` takes a column of `NA` for a known month. So two observations of one step have one key again, and
what only a later model has is not drawn. An annual model, index in seasons 1 and 3 of 2001 to 2004 with the values 1.0 to 1.7:

```r
# mk(8): without the last observation, 1.7. mk(): all eight. The same with 0.2.0's engine as the first model, and with 1.6 left out.
p <- plot_cpue(list(mk(8), mk()), labels = c("a", "b"), relative = FALSE)
sort(p$data$value[p$data$is_obs])          # 1.0 to 1.6: 1.7 of the second model is missing
```

(`mk()` is `twice_a_year()` of `test-plots-data-fit.R` with `season = c(1L, 3L)` for `month` and `seasons = data.frame(season = rep(1:4, each = 3), month = 1:12)`.) If one model has months and the other seasons, the observations that
both have are drawn twice. Use the month, else the season, as the key; and the order where neither is known in every model, or where the models differ in which they have.

**Nit.** An index whose only two observations are in one step: no expected value is seen, because a line between two points at one time has no length, and the mark for a lone point counts rows. Count the
different times of a model and panel, not its rows.

**Checked:** B1, B2, B3, S1, S2 and S5 read and covered by tests; S4 looked at (open points and key); `io_yft` on both engines: 176 observations once in a plot of both, sums and mean sizes equal, times equal. The three
test files pass (489 checks). Not checked: the whole suite; I did not put errors into the code this time.

**3808eb72 (in 4524c3ea): S3 and the nit are fixed.** My case in all its forms: both models by month, both by season, and one of each in either order; the first or the last observation of a step missing; all pairs of engines:
32 plots, each observation once. Two observations at one time have the mark of the expected value.

Nit, rare, no need to hold anything: where one model has months and the other seasons, values decide. With one value revised in the second model it is drawn beside the old one (9 points for 8), and of two equal values in a step one
can be missing (7 for 8). With as many observations in the step in both models, all could count as the same: that cures the first. With months or seasons in both models neither happens.
