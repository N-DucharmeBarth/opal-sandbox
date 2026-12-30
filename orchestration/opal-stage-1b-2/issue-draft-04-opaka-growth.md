# The bundled Opakapaka example grows one year ahead

`opaka_quickstart_inputs()` sets `min_age = 0`, `A1 = 0` and `A2 = 43`. Labels and selectivity at age follow `min_age`, but `opal_model()` counts the ages of growth from 1, so the youngest class gets the length of a fish one year older. The help of `opaka_data` states the right values: `A1 = 1`, which stands for Stock Synthesis age 0, and `A2 = 44`.

| | now (0, 43) | corrected (1, 44) | Stock Synthesis |
|---|---|---|---|
| Mean length of the youngest class, cm | 19.2 | 6.0 | 6.0 |
| Unfished spawning biomass per recruit | 18.76 | 16.39 | 16.40 |
| B0 of the fit | 4,499 | 4,490 | |
| Unfished recruitment of the fit | 240 | 274 | |

The fit hides it: spawning biomass by year differs by less than 0.1%, while unfished recruitment is 12% too low and recruitment is in the wrong years.

**Scope**

* `A1 = 1` and `A2 = 44` in `opaka_quickstart_inputs()`, and in the articles under `dev/vignettes/` that set the ages themselves.
* The stored fits `opaka_quickstart_fit.rds` and `opaka_mcmc_fit.rds`, the articles that use them, and their text where a number is quoted.
* Tests that compare with opal 0.2.1, or the new engine with the old one, keep today's inputs as a fixed copy, so that no check gets weaker.
* The help says what the values stand for. NEWS names the change of the example's results.

**Done when**

* Mean length of the youngest class is 6.0 cm, and unfished spawning biomass per recruit is that of Stock Synthesis within 0.1%.
* A test holds both.

After #360, in a pull request of its own. No change to any other model.
