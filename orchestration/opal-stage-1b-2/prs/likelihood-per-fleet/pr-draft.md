# A composition likelihood for each fleet on the new engine (part of #301)

On the new engine each fleet can have its own likelihood for its length or weight compositions. Until now one choice held for all fleets.

```r
# The trawl samples scatter no more than random samples of fish: the multinomial for them alone.
cfg <- weights(cfg, "length_composition", target = "trawl", distribution = "multinomial")
x <- opal_fit(opal_obj(opal_setup(cfg, engine = "event_walk")))
opal_data_weights(x)
```

## Why

Where the samples of a fleet scatter like random samples of fish, `theta` of the Dirichlet-multinomial can run to its upper bound, and then no estimate of the model gets a standard error. The multinomial is the right choice for such a fleet, but it had to be taken for all.

## What this changes

* `distribution`, `n_cap`, `add_to_comp` and `tails` can differ between fleets with `engine = "event_walk"`. The engine has read them for each sample since #300; only `opal_setup()` refused.
* The `theta` of a fleet follows its distribution: `weights(target = )` removes its row for the multinomial and adds it for the others, as before.
* Fleets with the Dirichlet and with the Dirichlet-multinomial cannot share a `theta`, which means something else in each: `opal_setup()` stops and says so. A multinomial fleet beside them is fine.
* The message of `opal_compare()` names the fleet or the index where only some of them differ.
* The engine of 0.2.0 refuses as before. Its text now names the new engine.
* The warning on a `theta` at its upper bound, and the error on a missing one, name the multinomial for that fleet only.
* `init_from()` gives one call for each distribution when a fit has several.
* The help of `weights()` says when to use it, with an example.

Two points from the reviews of #459 and #460, each a commit of its own:

* `simulate()` of a model in which `sigma_r` itself is a random effect stopped with an error. It now draws `sigma_r` first, and the deviations with the value drawn (#361). `opal_osa()` was right with such a model, by both methods.
* The advice for a `theta` at its upper bound said that there is no finite optimum and that wider bounds do not help, which a value at the bound does not show. It now says what holds there, and how to look for an optimum further up.

Nothing had to change in `opal_data_weights()`, `opal_compare()`, simulation, residuals and the stored fit: they read each sample. Tests now cover them for a mixed model.

### NEWS entry

Goes under `# opal 0.2.9002 (development version)`:

> - On the new engine each fleet can have its own composition likelihood: `weights(cfg, "length_composition", target = , distribution = )`, and likewise `n_cap`, `add_to_comp` and `tails` (#300).

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

Models that set up before give the same numbers, and the same simulated data for a seed unless a random effect other than the deviations is drawn too: these now come first. Only models that were refused are new.

## What could go wrong

* `opal_compare()` gives no `delta` between a model with one distribution for all and a mixed one: for the changed fleet the observations have another density. That is the rule as it was.
* A new fleet that `weights()` adds takes the options of the first fitted fleet, which can be a matter of order in a mixed model. The help says so.
* A fleet that goes to the multinomial and back gets a new `theta` row: a start, a prior or a `share` of your own has to be given again. The help says so.
* A configuration with different likelihoods cannot go back to the engine of 0.2.0.

No vignette changes.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes, tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HVjjpKXaLJk2AGgfN
