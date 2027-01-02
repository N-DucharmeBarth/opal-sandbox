# The new engine tells a new user the next call (part of #301)

A reviewer used the new engine as a new user would. This repairs the small things that cost time. One default changes: a fit takes its last steps by itself.

## What this changes

**A fit finishes its last steps (decided 2027-01-01)**

On the new engine `opal_fit()` takes at most 5 Newton steps by itself when the optimiser stops with a gradient above the limit of the check. Before, a default fit of Opakapaka failed its own check for that reason. A message says so, and `print()` shows it:

> Newton steps: 2, taken by opal; largest gradient 0.013 before, 3.6e-10 after

`newton_steps = 0` switches it off, and a number works as before. Nothing changes with random effects or on the engine of 0.2.0. None are taken either when the optimiser stopped at its limit of iterations: that fit is not finished, and the failed check says how to go on. If a step fails, the fit stays as the optimiser left it. Steps that you ask for are shown in `print()` too. Profiles, grids, several starts and the refits of `opal_bias_adjust()` and `opal_tune_sigma_r()` do the same, with one message for all their fits; on the engine of 0.2.0 these refits still take five steps each. The rule is R63 in `dev/ENGINE-SPEC.md`.

**Messages that name the next call**

* A fit check that fails on the gradient gives the gradient, its limit, and the call that lowers it or why the steps did not. A profile says the same once for all its points.
* A `theta` of the Dirichlet-multinomial at its default upper bound gets advice that helps: fix it there, or use the multinomial. Wider bounds do not help.
* A function that advises the engine of 0.2.0 says that it is another model under the default preset.
* `opal_fit(cfg)`, `opal_fit(setup)` and `opal_obj(cfg)` name the calls that are missing, and so does every other function that takes an object. Nothing is built silently.
* `parameter_values()` and `priors()` help with a wrong name: `h`, `log_B0` and `steepnes` each give the right one; so do the slots `l50` and `a50`. A version given as `target` is recognised too.
* `biology()` names the wrong name, such as `K` for `k`.
* What `readRDS()` reads from a file of `opal_save()` is recognised: use `opal_read()`.
* `plot()`, `fitted()` and `residuals()` of an object stop with a text. Before, `plot()` gave an error of base R and the other two gave `NULL`.

**Things that now work**

* `parameter_values(cfg, "recruitment_deviation", random = TRUE)` makes the deviations random effects. Until now the table had to be edited by hand. `print()` of the set-up counts them. For a parameter that is not a deviation, such as `B0`, a message says that it becomes another model, and `opal_setup()` stops when it has no prior, which is its density. Catchability is the exception: it can be integrated out with a flat prior on its logarithm.
* `opal_derived(fit, "outputs")` calculates biomass and depletion with standard errors when the fit does not hold them, and says how to keep them.

**An import that lost data**

* `opal_from_legacy()` dropped the length or weight compositions of a data list that holds them only as `prep_lf_data()` and `prep_wf_data()` prepared them, without `lf_obs_in` or `wf_obs_in`. The engine of 0.2.0 fitted them, the new one did not, and nothing was said. Now the observed proportions are worked out from the prepared counts, with a message. Where that is not possible, the import stops and says what is missing. This concerned none of the bundled models.

**Output that is easier to read**

* `opal_posterior()` on the new engine: the table `parameters` has `B0` in tonnes, no longer its logarithm under the name `B0`. Mean, SD and quantiles are those of the converted draws. `opal_derived(x, "posterior", names = "internal")` gives the table of before.
* `print()` of `opal_compare()` shows the columns that compare the models, with a note on `delta` under the table. The data frame keeps all columns.
* "All parameters are estimable" is no longer said at every fit, only with `options(opal.verbose = 1)`.
* `print()` of an object that is not built gives the number of estimates in place of `NA`; of a checked fit, also the largest gradient.

### NEWS entries

Go under `# opal 0.2.9002 (development version)`:

> - `opal_fit()` of a model of the new engine without random effects takes the last Newton steps by itself when the gradient is above the limit of the check, and records it; `newton_steps = 0` switches this off (#301).
> - `parameter_values(random = )` makes parameters random effects (#301).
> - `opal_derived(fit, "outputs")` calculates the reported quantities of a fit of the new engine that does not hold them (#301).
> - `opal_posterior()` of a model of the new engine summarises the parameters in the unit of `opal_estimates()`; `opal_derived(names = "internal")` gives the engine's scale (#301).
> - A failed fit check names the gradient and what lowers it. Wrong parameter names, a configuration given to `opal_fit()` and a file read with `readRDS()` get a message with the right call (#301).
> - `opal_from_legacy()` no longer drops compositions that a data list has only in prepared form, without `lf_obs_in` or `wf_obs_in` (#301).
> - `print()` of `opal_compare()` shows fewer columns; the data frame has all (#301).

## Numerical impact

- [ ] No change to model output
- [x] Changes model output (described above): a default fit of the new engine that stopped short of its optimum now ends closer to it. The objective is never higher, but for rounding. The engine itself gives the same numbers

An imported model with the Dirichlet-multinomial can have samples whose size ends on half a fish. These are now always rounded up; before, a last digit could turn one down. Only the new engine changes: `prep_lf_data()` and the engine of 0.2.0 round as before. The bundled models as shipped are the same to the last bit.

The numbers in the posterior table `parameters` are in another unit by default, on the new engine only. They come from the same draws.

## What could go wrong

* Refits of the bias adjustment on the new engine now end anywhere below the limit of the gradient, no longer always at 0. Against five steps each time `B0` of Opakapaka changes from 4463.133 to 4463.126 t. The test of #373 that compares the two engines to 1e-8 therefore asks both for `newton_steps = 5`; its tolerances are unchanged.
* A script that reads `opal_derived(x, "posterior")$parameters` on the new engine finds other columns: `label`, `unit`, `internal`, then the summary. With `names = "internal"` it finds those of before.
* A posterior stored before this change keeps its table on the engine's scale until `opal_posterior()` is run again.
* A script that waits for the error of `opal_derived(fit, "outputs")` gets the table and a message.
* **Time.** Each step needs the Hessian: well under a second for a small model, 4 s for Indian Ocean yellowfin (310 parameters), about 25 s for the bundled bigeye (294). In one trial, one pass without a check, a fit of yellowfin took 18 s instead of 9. For a long profile, a grid or many starts of such a model `fit_args = list(newton_steps = 0)` saves that time. The help says so, and the message gives the time when it was above 5 s.
* A configuration of the default preset in which something other than a deviation is random and has no prior is now refused.
* A grid does not reuse a checkpoint of a default fit from before this change, and fits it again.
* A configuration that was imported from such a data list before has no compositions. Import the list again.
* `plot(x)` of a model of the engine of 0.2.0 has another error text.

No vignette changes.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes, tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (no stored number changed; the tests of the old default, of the error of `opal_derived(fit, "outputs")` and of the posterior's scale follow the changes above)
- [x] Backward compatibility considered, and any breaking change documented (above)
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HVjjpKXaLJk2AGgfN
