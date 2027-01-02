# Review: `plot_prior_posterior()` on the new engine (#312)

Head 23cc4399, base f75f24de, 2027-01-02.

**Right in every density that I compared with the engine. Nothing blocks. One point to fix (the name of a shared value), three small ones.**

## Should fix

1. **A shared value is found under one of its names only, and the message about the other is wrong.** Two fleets share `l50` (`share = "both"`):

   ```
   plot_prior_posterior(y, parameters = "b:l50")
   `parameters` must be names of estimated parameters with a prior: 'B0', ..., 'a:l50', .... Not 'b:l50'.
   ```

   `b:l50` is estimated and has a prior; its panel is called `a:l50`. The full plot does not say either that `a:l50 (cm)` also stands for fleet b. `opal_estimates()` has this in its column `shared` (`b:l50`). Accept those names in `parameters`, and name the others in the panel or in a message.

## Small

2. **A Student prior with a weight below 1.** The integral runs over 10 widths on each side, too short for its tails: with weight 0.5 the highest density is 0.205 instead of 0.184 (12% too high). With a weight of 0.25 or less the tails have no finite integral, so there is no density to draw and the height of the line follows from the range chosen. Integrate `dt()` to infinity, and leave such a prior out with a message. Normal, lognormal and beta priors with weights are right to 1e-5.
3. **Tests without a step shorter than a year and without the unit in the label.** Both mistakes below pass unnoticed. A model with `dt = 0.25` and `growth_k` estimated would catch the first.
4. A weighted or combined prior that is more than about 1,000 of its SDs away from the draws is missed by the grid (`normal(5, 0.001)`, weight 0.25, draws at 40: 86 times too high). Only a model in gross conflict with its prior gets there; no change needed if the integral of point 2 is taken from the prior's own centre.

## Checked and right

- **The line is the engine's prior.** For each panel I moved the one estimate along the line and compared the change of the engine's own prior term with that of the logarithm of the density: equal to 1e-11 in 9 models, among them opakapaka (8 panels), io_yft (54), wcpo_bet (2), models with random deviations, with one of them fixed, and with shared deviations.
- **The change of scale.** The natural density times the numerical slope of the natural value gives the estimated one, to 1e-6 (the error of the difference) in all those panels; draws and line have the same conversion.
- **Quarterly steps.** wcpo_bet with `growth_k` estimated: the line is the lognormal density of K per year as configured, to 1e-15, and the label says `1/yr`.
- **Shared values.** `normal(33.5, 10)` on two sharing fleets: SD 10 under the default preset, 7.07 under legacy (the product). Different priors on a shared value are refused by `opal_setup()` under the default preset.
- **Without a prior:** named, deviations not; asked for by name, refused with the list of those that have one; a model without any, refused. `NA`, an empty and a numeric `parameters`, a name given twice, an object without draws and a parameter with constant draws behave sensibly.
- The code for the 0.2.0 engine is the earlier code, moved.
- Tests of the new file and of both gate files: 360 checks, no failure.

## Mistakes on purpose

9, each in a copy. Noticed (7): multiplied by the slope instead of divided; total prior weight ignored; priors not in use counted; product not divided by its integral; weight of a single prior ignored; deviations named as without prior; draws not converted. Not noticed (2): steps per year left out; unit left out of the label.

## Not checked

The whole suite and the package check were not repeated. No real sampling run; the draws were made up around the start values.
