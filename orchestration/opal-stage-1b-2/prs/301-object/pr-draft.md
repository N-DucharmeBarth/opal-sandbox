# Build, update, save and read a model on the new engine (part of #301)

## What this changes

Second step of #301 (part B1). `opal_setup(cfg, engine = "event_walk")` sets a model up for the new engine, and `opal_obj()` makes an object of it that can be built, updated, saved and read. It cannot be fitted yet; that is the next part. The default stays `engine = "0.2.0"`.

* The new object has the model contract `opal_model_contract_v7`. It holds the configuration (`x$config`) and the engine's inputs (`x$engine_inputs`) instead of `x$data`.
* An exported function that does not work on such an object yet stops with an error of class `opal_engine_unsupported`, also when the object is in a list of models. The error says to use `engine = "0.2.0"` when that engine can run the model, and says "if" when that is not known. Finding out can take a few seconds for a large model. One table in `R/opal-gate.R` lists every function that takes an object. A later pull request moves a function by changing its row.
* Inside the package, an object's data list is read in one place, `.opal_data_of()`, which stops on a new object. Read as `NULL`, it would lose warnings and give wrong names. A test looks for other reads.
* `opal_update()` of `data`, `parameters`, `map`, `random`, `bounds`, `priors` or `lambdas` is an error on a new object, because its configuration would no longer describe the model. The error names the function to use on the configuration. `control`, `phases`, `makeadfun_args` and `metadata` can be changed.
* An object records a checksum of the engine's code, including the code that makes its inputs from the configuration, and warns when read with another version of it. The configuration is the source: when the versions differ, the engine's inputs are made from it again and compared with the stored ones, number by number. If they differ, the model is not built, and the error (`opal_engine_inputs_changed`) says how to set it up again from `x$config`. Such an object can still be read.
* `opal_setup()` says the same of a model on both engines, unless they treat it differently. For the new engine this adds the message on unused bounds of random effects and, under the legacy preset, which keeps these conventions of 0.2.0, those on rounded Dirichlet-multinomial counts, on samples in steps without catch (`composition_no_catch`) and on fish outside the size range with `tails = "truncate"` (`setup_truncate_tails`). `test-engine-messages.R` compares the messages of both engines for 18 models under both presets and gives the reason for every difference. One difference is a gap that stays open: 0.2.0 warns about samples with bins narrower than the model's, the new engine does not yet.

`dev/ENGINE-SPEC.md`, `dev/CONFIG-SPEC.md` and `dev/DESIGN.md` say so, with *(proposed)* where you have not decided.

### NEWS entry

Goes under `# opal 0.2.9002 (development version)`:

> - `opal_setup()` has an argument `engine`. With `engine = "event_walk"` the model runs on opal's new engine. For now such a model can be built, updated, saved and read, but not fitted; functions that do not work on it say so. The default is unchanged (#301).
> - `summary()` of a model object names its engine (#301).

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

With the default engine, the setup, the object, the objective, its gradient and the report of Opakapaka and `io_yft`, and a whole fit of Opakapaka, are identical to `dev`. So are the errors and messages of wrong calls to the functions with a gate, and the tables of `opal_compare()` with odd labels. What a user can see that differs, complete:

* `opal_setup()` has the argument `engine`.
* `print(summary(x))` has a line `Engine: 0.2.0 (opal_model_contract_v6)`, and `summary()` an element `engine`.
* For a model that the 0.2.0 engine cannot run, three texts now say how to use the new engine: the message of `opal_setup()`, the line in the print of a setup, and the error of `opal_obj()`.

On the new engine, the four bundled models have the objective of the 0.2.0 engine at the start (13 digits or more). For Opakapaka a test also compares it, and the gradient, at a second point.

What could go wrong: with the default engine little, because its results were compared with `dev` as above; the likeliest fault is a function that refuses, or lets through, an object it should not. On the new engine, a change to the engine's code makes files saved earlier warn when they are read, and that will happen often while stage 1b goes on. Two models that differ only in the order of their rows count as different.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes, tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (three expectations in `test-engine-inputs.R` hold the three texts named above)
- [x] Backward compatibility considered, and any breaking change documented (objects and files of contract v6 work as before)
- [x] Roxygen documentation regenerated if signatures changed

## Tests

Whole suite with `NOT_CRAN=true`: 49,144 checks in 183 files, 0 failures, 0 errors, 38 tests skipped (extended tests, tests that need opal 0.2.1, and one that needs #303).

Six files of tests (`test-spec-301-*.R`) were written from the specification before the code. Those that need a fit follow with the later parts. `test-object-v7.R`, `test-opal-gate.R` and `test-engine-messages.R` add, among others, that the bounds follow the order of the estimated values, that a tape with another map keeps the priors, that a kept hash is the one a new session finds, that every refused function stops and names itself, and that both engines say the same of a model.

About 130 mistakes were made on purpose, such as a hash without the engine's inputs, a function without its gate, or bounds in the wrong order. The tests notice all but three: one changes nothing on the new engine, one concerns a case that cannot occur there, and one only the printing of the optimiser's trace.

R 4.5.3 reads a file written with R 4.6.2, rebuilds the model and finds the same checksums; the new test files pass there too.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
