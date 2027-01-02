# Tables and plots of the stock on the new engine (part of #311)

Contains the pull requests before it: the fit to the data (#311, part 1) and the residuals (#312). Merge those first. Look at the fit first too: its tables and plots lead.

## What this changes

```r
get_ssb(fit)                       # spawning output, unfished, both depletions
get_numbers(fit, by = "year")      # numbers at age
get_catch(fit, by_age = TRUE)      # the catch that the model takes
get_f(fit, by = "year")            # fishing mortality by fleet and age
get_recruitment(fit)
get_selectivity(fit)               # at length and at age
get_ssb(fit, source = "mcmc")      # one value for each draw
```

* **Six tables** in calendar time, by model step or by year, at the fit or for the draws of `opal_mcmc()`. Each is brought to a year by the rule that fits it: numbers and biomass at the start of the year, catch and recruits added, fishing mortality as an annual rate.
* **Six plots** work on the new engine: biomass, recruitment, catch, harvest rate, initial numbers and natural mortality. They look as before.
* **Intervals:** `plot_biomass_spawning()` and `plot_recruitment()` have a 95% band when the fit has standard errors (`fit <- opal_update(fit, outputs = fit$config$outputs)`), or from draws with `source = "mcmc"`.
* `plot_natural_mortality()` takes an assessment object too.

**Two names have a new meaning.** `get_recruitment()` and `get_selectivity()` were steps of the calculation of 0.2.0's engine. They are internal now and go with that engine (#309).

### NEWS entries

Go under `# opal 0.2.9002 (development version)`:

> - `get_ssb()`, `get_numbers()`, `get_catch()`, `get_f()`, `get_recruitment()` and `get_selectivity()` give the stock and its fisheries as long tables, by step or year, for a fit of the new engine or for each MCMC draw (#311).
> - **Breaking:** the functions of the 0.2.0 engine that were called `get_recruitment()` and `get_selectivity()` are no longer exported. The names belong to the new tables (#311).
> - All plots of a fitted model but `plot_prior_posterior()` work on the new engine. `plot_biomass_spawning()` and `plot_recruitment()` show 95% intervals (#311).

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## What could go wrong

* Code that calls the old `get_recruitment(sbio, rdev, ...)` or `get_selectivity(data, par_sel, ...)` stops with an error.
* Recruitment by year leaves out a last year of which only some quarters are in the model.
* The checksum of `opal_model()` changes with the name of a function that it calls. The old one is recorded as equivalent, so stored fits read without a warning.
* The band is lognormal. It has no width where a value is known, as a depletion that starts at 1.
* Tables by age have many rows for each draw: choose some with `draws`.
* `plot_biomass_spawning()` says "model units" where spawning output is not known to be a biomass: with a spawning potential or a fecundity that the user gives. A model imported from 0.2.0 has its unit, also in `get_ssb()` and for `B0` in `opal_estimates()`, if its fecundity is the weight. Its relative axis is called "Spawning output / B0".
* `plot_hrate()` has the largest harvest rate in the strip of each panel.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without tests and vignettes: no error or warning, 2 notes that this branch does not cause; tests run apart)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (no numbers changed; two tests of labels now expect the unit of `B0` of an imported model)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2Kekmvr2TxAtC1ESCk
