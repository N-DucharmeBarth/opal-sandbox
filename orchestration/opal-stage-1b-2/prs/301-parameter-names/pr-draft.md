# Readable names of parameters by default, internal ones as an option (part of #301)

## What this changes

On the new engine (`opal_setup(cfg, engine = "event_walk")`) `opal_profile()`, `opal_phases()` and `opal_jitter()` take readable names by default and internal ones with `names = "internal"`. A new function and a help page map one to the other. The default stays `engine = "0.2.0"`, where these functions keep their internal names.

```r
fit <- opal_profile(fit, "B0", c(500, 600, 700))                       # tonnes
fit <- opal_profile(fit, "log_B0", c(6.2, 6.4), names = "internal")    # logarithm
plot_opal_profile(fit, names = "readable")                             # either form, no new profile
opal_phases(x, recruitment_deviation = 2, selectivity_length = 3)
opal_jitter(x, 5, parameters = "recruitment_deviation[2003]")
opal_parameter_names()       # all parameters
opal_parameter_names(fit)    # every element of this model
```

* **A name and its number belong together.** With internal names the values of a profile are on the engine's scale, in what you give, in the messages, the table and the plot. A stored profile has both forms; `names` of `opal_derived()` and `plot_opal_profile()` shows either.
* **An element of a vector** is given by its place, `opal_profile(fit, "rdev_est", 0.1, element = 3, names = "internal")`, as on 0.2.0's engine. `"rdev_est[3]"` is an error with both meanings, because `opal_estimates()$engine_name` counts the estimates and not the elements.
* **`opal_phases()` and `opal_jitter()`** take a parameter for all its estimates, a quantity where two share a vector, or the label of one estimate. These are the words of `parameter_values(phase = )`. Before, on the new engine, they took internal names only.
* **`scale` of `opal_jitter()`** and the starts stay on the engine's scale in both forms. The help says so.
* **`opal_parameter_names()`** gives readable name, meaning, unit, scale and the internal name on both engines. With a configuration, a setup or an object it gives every element of the model: label, year or age, estimated, random, fixed or held, shared with what, and its place in the vector. The help page shows the first table, made from the same code.
* **A wrong name** is answered with the right one where there is one (the name in the other form, the nearest estimate, or the first and last year), in the form that was asked for, and with how to use the other form where that helps.
* What `opal_phases()` returns prints with readable names, and so do the phases in `summary()` of an object of the new engine. The list itself keeps the internal names, because it has a value for each element of a vector.

`dev/CONFIG-SPEC.md` and `dev/ENGINE-SPEC.md` have the decision and the new messages, with details marked *(proposed)*.

### NEWS entries

Go under `# opal 0.2.9002 (development version)`:

> - On the new engine (`opal_setup(engine = "event_walk")`) `opal_profile()`, `opal_phases()` and `opal_jitter()` take the readable names of parameters, such as `"B0"` and `"recruitment_deviation[2003]"`, and internal ones, such as `"log_B0"`, with `names = "internal"`. A stored profile can be shown either way (#301).
> - `opal_parameter_names()` maps the readable names of parameters to the internal ones, for all parameters or for each element of a model (#301).

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## What could go wrong

* A script for the new engine that calls `opal_phases()` or `opal_jitter()` with internal names (`rdev_est = 2`) stops. The error gives the readable name and `names = "internal"`.
* `opal_profile()` has the arguments `name` (of the stored result) and `names`. A mix-up ends in an error, not in a wrong profile.
* An internal name with `element` left out means the first element, as on 0.2.0's engine.
* With readable names the list of `opal_phases()` has the class `opal_phases` for its print, so it is not `identical()` to a plain list. An object stores the plain one.
* One estimate named twice with different numbers is an error; a label does not override its parameter. The help of `opal_phases()` has an example that does it in the configuration.

No vignette changes: those that use these functions run on the engine of 0.2.0.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes, with all examples, tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (above)
- [x] Roxygen documentation regenerated if signatures changed

## Tests

The whole suite with `NOT_CRAN=true` and this version installed: 216 files, 55,471 expectations passed, none failed, 42 tests skipped (extended tests, self-tests and benchmarks, or no library of opal 0.2.1). After it the texts for three wrong names were changed, and the ten files concerned were run again. The extended test of names on the four bundled models was run too (59 expectations, none failed).

New: `test-parameter-names.R` (about 15 s): the table by hand, against the conversions and against the help page; the elements of a model against `opal_estimates()`, on both engines; profiles, phases and starts by either name against each other; wrong names, names given twice, random effects, points of a profile.

Older tests that call `opal_phases()` or `opal_jitter()` on the new engine by internal name now give `names = "internal"` or the readable name. Their expectations stay, but for one, which now asks for the error of a former name (`rdev_y`) to give the readable one. All 47 mistakes made on purpose are noticed, two only after additions to the tests.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HY68tBcj9J14nytev
