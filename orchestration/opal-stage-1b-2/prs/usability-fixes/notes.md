# Notes: usability fixes

Branch `usability-fixes` (fork: `tmp-usability-fixes`), on `dev` 09672bb7 with 91d7a850 (pull 450) merged. Numbers as in `brief.md`.

* **1:** the text comes from what the check stored. The advice is left out beside another failure and after Newton steps.
* **2:** methods for `plot()`, `fitted()` and `residuals()`; they are not in `.opal_engine_functions`, which lists exported functions. They also stop on 0.2.0's engine (`opal_no_method`), where they never gave anything.
* **3:** one message more: `random = TRUE` for a parameter that is fixed (`verb_random_fixed`). Some deviations random and others not is refused by `opal_setup()`, as before.
* **4:** the result is the same as with `opal_update(x, outputs = )`; not stored, since `opal_derived()` returns the table only.
* **5:** with `engine = "event_walk"` in the advice when 0.2.0's engine cannot run the configuration.
* **7:** only the default table is shortened; columns that were asked for with `what =`, or by subsetting, are all printed.
* **9:** small, since each estimate is converted alone. The default of the table changes its unit, hence `names = "internal"`, as for a profile. Both are stored.
* **11:** the text points to `opal_parameter_names()` without `cfg`: with it the function sets the model up, which fails for a configuration that is not complete.
* New ids *(proposed)*: `profile_gradient`, `outputs_calculated`, `no_method`, `object_steps`, `obj_saved_file`, `verb_random_fixed`.
* **Tests changed:** `test-outputs-v7-fits.R` (the error is now a calculation) and `test-mcmc-draws-v7.R` (the mean on the engine's scale is under `names = "internal"`). New: `test-usability-v7.R`, 13 s.
