# Review of `plot_recruitment_trend()` (`tmp-311-recruitment-trend` 2eb7eb88, on f75f24de)

**Verdict: the upper panel, its test and the table are right. The lower panel says something that is not so, under the default preset by a
lot: blocking until its text or its reference line is changed.**

## Blocking

**1. "Without deviations it would stay at 1" is false.** Help and caption say it, and the dashed line at 1 shows it. Recruitment has the bias adjustment
`exp(dev - b sigma_r^2 / 2)`. With deviations of 0 and b above 0 it is below that of the curve, and the unfished stock falls. Unfished spawning
output over B0 with **every deviation 0**:

| Model | sigma_r, b | Unfished / B0 |
|---|---|---|
| Default preset, `engine_config()` with 40 years | 0.6, 1 | 0.87 in year 10, 0.83 in year 20, 0.82 in the end |
| Opakapaka (legacy) at its fit, deviations set to 0 | 0.52, ramp | 0.88 at the end |

```r
d <- engine_data(years = 1981:2020)
x <- engine_quiet(opal_obj(opal_setup(engine_config(data = d), engine = "event_walk")))  # deviations start at 0
s <- get_ssb(x); u <- s$value[s$quantity == "dynamic_unfished_spawning_biomass"]; range(u / s$value[1])
```

A user reads a fall of up to 18% as the work of the deviations where there are none. It is strongest where the data say little and b stays 1. 1 is
the level around which a stock with well-estimated deviations varies, not the one without deviations. Options:
* *(recommended)* draw the line of the same model with deviations of 0 (one more numeric pass, no refit) beside the one at 1, and say what each is. What lies
  between the two lines is what the deviations do;
* or only change the text: "1: B0. With deviations of 0 it falls below 1 by the bias adjustment".

The project lead decided "1 as the line", so the choice is theirs. The initial deviations are in this line as well, as the help could say: they are not in
the upper panel.

## Should fix

**2. Without valid standard errors the plot says the opposite of what it shows.** `get_recruitment_trend()` then counts all deviations as informed, also those
at the end that no data reach. The caption still says "estimates with 95% intervals; pale: the data say little, not in the line". Say in the caption that there are
no standard errors and that all deviations are in the line.

**3. The help could give a number for correlated recruitment.** "More often than it should" is a lot more often. The plain t-test on 30 values of a first-order
autoregressive series without a trend (4,000 series each, the series alone, no model fitted) gives p below 0.1 in:

| Autocorrelation | 0 | 0.2 | 0.4 | 0.6 |
|---|---|---|---|---|
| p below 0.1 | 10% | 17% | 28% | 40% |

This does not speak against the ruling for the plain test. But the plot shows the autocorrelation for the reader to judge by, and this is how to judge by it.

**4. Strip of the lower panel is cut off** at 6 x 5 and 3.5 x 5 inches ("Unfished spawning output / with these deviations / B0"). Shorter, e.g. "Unfished / B0".

**5. Three of my four errors in this file's calculations and drawing went unnoticed:** sigma_r of the start in place of the fit; the limit of the red line at 0.05 and not 0.1; points that are
not informed drawn like the others. Noticed: B0 from the first step.

## Nits

* Columns of `unfished` are `value`, `high`, `low` for a fit and `value`, `low`, `high` for draws (`out$low <- out$high <- NA`).
* Deviations that are all equal give p `NaN`, and the plot stops with "missing value where TRUE/FALSE needed".
* With draws the plot shows intervals of the deviations and a test on their means that holds none of this spread. The help says it; the caption does not.

## Checked and right

* Slope, standard error and p equal `lm()` on the informed deviations of the Opakapaka fit (73 of 75).
* Deviations that share an estimate are one point at the mean of their times, with the right standard error; one that no data reach is left out.
* Limit of 0.8 times `sigma_r / sqrt(lambda)`; the 12.5, 48 and 91% of the help are those of `../312-osa/decisions.md` (not simulated again).
* Lists of models: a panel each with its numbers; one model, four models, draws, narrow and wide looked at.
* The test file passes (41 checks).

**Not checked:** the simulations themselves, a grid from `opal_grid()`, real chains, the article figures of the brief (not in this branch).

# Check of the fixes (9c628ef0)

**All five points and the nits tried are fixed. Nothing new.**
* The dark line with all deviations 0 ends at 0.88 on Opakapaka, as in my own calculation. Caption and help say what each line is, and why the dark one falls.
* Without standard errors the caption says so, and no longer speaks of intervals or pale points. The help has the numbers for correlated recruitment. The strip is whole at 6 x 5 and 3.5 x 5 inches.
* The test file passes (67 checks) and has a test for each of the three errors that it missed. I read these tests and did not put the errors in again.

Not checked: that the dark line of draws is right for a real chain.

# Look at the fixes of Gemini's review (094bc2ba)

**Right. Nothing to fix.** Run on 14fd1406, which contains this head.
* **Shared deviations that no data reach:** five steps, index in the first two, the last two deviations shared. Their standard error is the one that the code calculates for no data, to four digits, and they are not counted as informed:

| Preset, `lambda` | Single deviation: standard error, without data | Shared one: standard error, without data |
|---|---|---|
| default, 1 | 0.6000, 0.6000 | 0.6000, 0.6000 |
| default, 0.5 | 0.8485, 0.8485 | 0.8485, 0.8485 |
| legacy, 1 | 0.6000, 0.6000 | 0.4243, 0.4243 |
| legacy, 0.5 | 0.8485, 0.8485 | 0.6000, 0.6000 |

* **Line with all deviations 0,** one of them fixed at 1.5: 1, 1, 0.9601, 0.9094, 0.8777, 0.8573, the same as a recursion by hand with the bias adjustment of the model.
* **Autocorrelation** of the residuals on Opakapaka: 0.1982 by my own calculation and in the table. The averages in the help (-0.06, 0.10, 0.26, 0.42) come out again in 4,000 series each.
* A list of a long model, a short one and one without deviations: each panel with its own years, and words where there is nothing to draw. The test file passes (107 checks).

Not tried: a grid with a failed scenario, deviations for each year, real chains.
