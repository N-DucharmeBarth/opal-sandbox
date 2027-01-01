# The new engine tells a new user the next call (part of #301)

A reviewer used the new engine as a new user would. This repairs the small things that cost time. No result, no default and no name of a function changes.

## What this changes

**Messages that name the next call**

* A fit check that fails on the gradient gives the gradient, its limit and, without random effects, the call that lowers it: `opal_fit(x, newton_steps = 5)`. A profile says the same once for all its points.
* `opal_fit(cfg)`, `opal_fit(setup)` and `opal_obj(cfg)` name the calls that are missing. Nothing is built silently.
* `parameter_values()` and `priors()` help with a wrong name: `h`, `log_B0` and `steepnes` each give the right one. A version given as `target` is recognised too.
* `biology()` names the wrong name, such as `K` for `k`.
* What `readRDS()` reads from a file of `opal_save()` is recognised: use `opal_read()`.
* `plot()`, `fitted()` and `residuals()` of an object stop with a text. Before, `plot()` gave an error of base R and the other two gave `NULL`.

**Things that now work**

* `parameter_values(cfg, "recruitment_deviation", random = TRUE)` makes the deviations random effects. Until now the table had to be edited by hand. `print()` of the set-up counts them.
* `opal_derived(fit, "outputs")` calculates biomass and depletion with standard errors when the fit does not hold them, and says how to keep them.

**Output that is easier to read**

* `opal_posterior()` on the new engine: the table `parameters` has `B0` in tonnes, no longer its logarithm under the name `B0`. Mean, SD and quantiles are those of the converted draws. `opal_derived(x, "posterior", names = "internal")` gives the table of before.
* `print()` of `opal_compare()` shows the columns that compare the models, with a note on `delta` under the table. The data frame keeps all columns.
* "All parameters are estimable" is no longer said at every fit, only with `options(opal.verbose = 1)`.
* `print()` of an object that is not built gives the number of estimates in place of `NA`; of a checked fit, also the largest gradient.

### NEWS entries

Go under `# opal 0.2.9002 (development version)`:

> - `parameter_values(random = )` makes parameters random effects (#301).
> - `opal_derived(fit, "outputs")` calculates the reported quantities of a fit of the new engine that does not hold them (#301).
> - `opal_posterior()` of a model of the new engine summarises the parameters in the unit of `opal_estimates()`; `opal_derived(names = "internal")` gives the engine's scale (#301).
> - A failed fit check names the gradient and what lowers it. Wrong parameter names, a configuration given to `opal_fit()` and a file read with `readRDS()` get a message with the right call (#301).
> - `print()` of `opal_compare()` shows fewer columns; the data frame has all (#301).

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

The numbers in the posterior table `parameters` are in another unit by default, on the new engine only. They come from the same draws.

## What could go wrong

* A script that reads `opal_derived(x, "posterior")$parameters` on the new engine finds other columns: `label`, `unit`, `internal`, then the summary. With `names = "internal"` it finds those of before.
* A posterior stored before this change keeps its table on the engine's scale until `opal_posterior()` is run again.
* A script that waits for the error of `opal_derived(fit, "outputs")` gets the table and a message.
* `plot(x)` of a model of the engine of 0.2.0 has another error text.

No vignette changes.

## Checklist

- [ ] `devtools::check()` passes locally (running)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (above)
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HVjjpKXaLJk2AGgfN
