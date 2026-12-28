# Build, update, save and read a model on the new engine (part of #301)

## What this changes

Second step of #301 (part B1). `opal_setup(cfg, engine = "event_walk")` sets a model up for the new engine, and `opal_obj()` makes an object of it that can be built, updated, saved and read. It cannot be fitted yet; that is the next part. The default stays `engine = "0.2.0"`.

* The new object has the model contract `opal_model_contract_v7`. It holds the configuration (`x$config`) and the engine's inputs (`x$engine_inputs`) instead of `x$data`.
* An exported function that does not work on such an object yet stops with an error of class `opal_engine_unsupported`, which says to use `engine = "0.2.0"`. One table in `R/opal-gate.R` lists every function that takes an object. A later pull request moves a function by changing its row.
* Inside the package, an object's data list is read in one place, `.opal_data_of()`, which stops on a new object. Read as `NULL`, it would lose warnings and give wrong names. A test looks for other reads.
* `opal_update()` of `data`, `parameters`, `map`, `random`, `bounds`, `priors` or `lambdas` is an error on a new object, because its configuration would no longer describe the model. The error names the function to use on the configuration. `control`, `phases`, `makeadfun_args` and `metadata` can be changed.
* An object records a checksum of the engine's code, forms included, and warns when read with another version of it.

`dev/ENGINE-SPEC.md`, `dev/CONFIG-SPEC.md` and `dev/DESIGN.md` say so, with *(proposed)* where you have not decided.

### NEWS entry

Goes under `# opal 0.2.9002 (development version)`:

> - `opal_setup()` has an argument `engine`. With `engine = "event_walk"` the model runs on opal's new engine. For now such a model can be built, updated, saved and read, but not fitted; functions that do not work on it say so. The default is unchanged (#301).
> - `summary()` of a model object names its engine (#301).

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

With the default engine, the setup, the object, the objective, its gradient and the report of Opakapaka and `io_yft`, and a whole fit of Opakapaka, are identical to `dev`. Four things a user can see differ: `print(summary(x))` has a line that names the engine, `summary()` has an element `engine`, the texts for a model that the 0.2.0 engine cannot run name the new engine, and the error for a failed inner optimisation at the start has a class (`opal_inner_failed`).

On the new engine, the four bundled models have the objective of the 0.2.0 engine at the start (13 digits or more). For Opakapaka a test also compares it, and the gradient, at a second point.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes, tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (three expectations in `test-engine-inputs.R` hold the texts named above)
- [x] Backward compatibility considered, and any breaking change documented (objects and files of contract v6 work as before)
- [x] Roxygen documentation regenerated if signatures changed

## Tests

Whole suite with `NOT_CRAN=true`: 48,259 checks in 180 files, 0 failures, 0 errors, 38 tests skipped (extended tests, tests that need opal 0.2.1, and one that needs #303).

Six files of tests (`test-spec-301-*.R`) were written from the specification before the code. Those that need a fit follow with the later parts. `test-object-v7.R` and `test-opal-gate.R` add, among others, that the bounds follow the order of the estimated values, that a tape with another map keeps the priors, that a kept hash is the one a new session finds, and that every refused function stops and names itself.

14 mistakes were made on purpose, such as a hash without the engine's inputs, a function without its gate, or bounds in the wrong order. The tests notice each; one, a function missing in the table, only after a test was added.

R 4.5.3 reads a file written with R 4.6.2, rebuilds the model and finds the same checksums; the new test files pass there too.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
