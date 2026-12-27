# Refuse a data list whose bin midpoints are missing and cannot be worked out

## What this changes

Closes #409. A data list without `len_mid`, whose `n_len` is not a number or does not agree with the bin edges, was accepted. If the model then used lengths and the user's workspace had a variable called `len_mid`, R took that one, without a message, and the objective was wrong (67,666.7 instead of 67,665.5 in the example of the issue).

`opal_obj()`, `opal_update(data = )`, `rebuild_opal_object()` for older saved fits, and every function that builds the model of an `opal_obj` now stop with the error `opal_data_length_grid` when the model needs `len_mid`: for weight at age when no `weight` is given, or for a fleet with selectivity at length. A `weight` or `sel_fa_external` among the parameters counts, as in the model. `opal_profile()` stops too; it no longer returns a table of failed points. A list whose model reads no lengths still builds.

The old call `opal_fit(data, obj, opt)` takes a model that you built yourself and does not check its list.

No configuration made with `opal_setup()` is affected: the import already refuses such a list.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

A list that gave a wrong objective is now refused.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes, tests run apart: no error or warning, 2 notes that `dev` has or that come from the checkout)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed (no signature changed; one sentence in the help of `opal_obj()`)

## Tests

The new test puts a `len_mid` in the workspace and tries each way in: `opal_obj()`, `opal_update()`, a stored object, weight at length only, one of two fleets with selectivity at length, and everything at age, which must build. It fails on `dev` at each of the refusals. More tests cover weight and selectivity among the parameters, profiles, objects not built yet, and older saved fits: one with such a list is refused, one whose grid can be worked out is rebuilt. The whole suite passes on the last commit: 44,440 checks in 167 files, 0 failures, 32 skipped: the extended tests and those that need an extra library or are switched on by hand. Reviewed by Claude and by Gemini.

**NEWS** (Bug fixes of the next version; the sentence "One rare case is left" stays under 0.2.9001, where it is true): `opal_obj()` refuses a data list without `len_mid` when the model needs it and opal cannot work it out. It could read a variable of that name from the workspace, without a message, and give a wrong objective. An older saved fit with such a list is not rebuilt or converted either: make it again (#409).

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
