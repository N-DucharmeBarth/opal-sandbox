# Part C1 of #301: profiles, jitter, several starts (worker, 2026-12-31)

Branch `301-starts-profile` from ec643924, on the fork as `tmp-301-starts-profile`.

## What was done

* **`opal_jitter()` and `opal_multistart()`** needed only the gate taken away: they change the start of the optimiser, not the
  object. Each start of a multistart is a fit of the same model (same identity, tested). One seed gives the two engines
  different starts, because their vectors have another order; the help says so.
* **`opal_profile()`**: the new file `R/opal-pinned.R`. `.opal_pin()` makes a point from the fit: map, bounds and values at the top
  of the object, `config` and `engine_inputs` untouched, so the elements that are held keep prior, density and b (R9, R35).
  `x$pinned` has `at` (parameter, position, value) and `configured`, the parameter list that follows from the configuration;
  it is part of the identity. A point of a point adds rows.
* **After a change of the engine** `.opal_check_engine_inputs()` makes the inputs again, holds the same elements in them, and
  compares map, bounds, random set, parameters (with `configured`) and constants. If they differ, the message says to fit
  again and to run `opal_profile()` again, not to make an object of the configuration, which would be another model.
* **Stored form** (decision 2): a point in `x$derived` is without `config` and `engine_inputs` and of class `opal_point`, so that no
  function takes it for an object; `opal_derived()` gives whole ones. 0.2.0's points are stored as before.
* A point with nothing left to estimate is evaluated: `opal_attach_fit()` lets a point through, `opal_fit()` still stops.
* The components of a profile are the names of `objective_terms`. `summary()` of a point has a line "Held by a profile: ...".
* No outputs with standard errors exist on this base; when #303 is merged, multistart has to leave them out of each start.

## Measured on `opal_baseline`, 20 values of `log_B0` (4 cores, tests running beside it)

| | New engine, stored form | New engine, whole points | 0.2.0 |
|---|---|---|---|
| Object in memory after reading | 39 MB | 793 MB | 223 MB |
| File | 6.8 MB, 0.4 s | 136 MB, 8.1 s | 86 MB, 3.1 s |
| Checksum of the record | 0.0 s | 4.9 s | 0.9 s |
| Fit / profile | 64 s / 672 s | the same but for the checksums | 123 s / 2,003 s |

One fit is 38 MB, 33 of them the configuration and 4 the engine's inputs; the rest of a point is below 0.1 MB.
`opal_derived()` takes 0.1 s. In the session that makes the profile the points share the configuration in either form.
At 17 of the 19 values that both fit, the objectives of the two engines are within 1.1e-4 (each fit has its own estimate, 5.8e-6 apart, so the
values are too); at two they differ by 0.003 and 0.007, once each way: `nlminb()` without Newton steps, whose gradients
there are above 1e-3. At the lowest value 0.2.0's engine stops at the start (the catches exceed the stock), the new one fits.
Nearly all points fail their check on both engines: gradients above 1e-3, and `harvest_penalty` (tried at the third value on both).


## Mistakes made on purpose

20 in the new code: 18 noticed at first, 2 after additions to the tests (the start of a point, and the order of its elements).

## Checks on 81f33004 (base ec643924)

Whole suite 202 files, 53,530 passed, 0 failed, 44 skipped; extended 10 files, 3,097 passed (4 fewer: a test in
`test-values-v7.R` goes over the refused functions, now four fewer), reference 336 passed, 0 failed or skipped; `R CMD check`
0 errors, 0 warnings, the 2 known notes; default engine identical to c8b95748.

## The two reviews of 81f33004 (triage.md, 2026-12-31)

dev 925b6f48 is merged (no conflicts). All rows but A2 are done:

* **A1:** `opal_profile()` checks the engine's inputs of the fit once, before the first point.
* **A2** (decided by the project lead, 2026-12-31): below.
* **A3:** the check of a model without estimates is the one of C2 (the same lines), and so is `.opal_attach_start()`;
  `opal_compare(parameters = TRUE)` takes such a point.
* **A4, D1:** a migration makes each stored point whole with the object as it was stored, migrates it and stores it again. What a stored
  point has from its fit is all that describes the configuration, with `configuration` (`outputs_id` of #303); ENGINE-SPEC R6 has the rule.
* **S2, N1:** error `opal_stored_point` and a print method of two lines.
* **D3:** `.opal_configured_model()` gives the inputs with the pin; the check after a change of the engine uses it, #310 and C3 can.
  `init_from()` names what was held (`init_from_held`). `opal_grid()` of a point is in C2.
* **Question on `opal_compare()`:** a line "held by a profile" among the rules, no note on `delta`.
* **N3:** the errors of `opal_update()`, of a point changed by hand, of nothing to estimate and of changed inputs end with what is held and
  "run opal_profile() again". **N4:** a shared estimate once. **N5:** `opal_multistart()` stops at once.
* **B nits:** messages `profile_below_fit` (more than 1e-3 below the fit) and `profile_failed`, and a line in an empty plot. New engine only.
* **`newton_steps = 5` on `opal_baseline`:** gradients of 1e-12 in place of 1e-3, but two of three points still fail
  `harvest_penalty` (penalties of 1e-4 and 3e-4 against 1e-10), and so does the fit itself (2e-4). That is the model, not the
  optimiser. The help says what the steps do, and not that every point then passes.
* **Four cuts:** done.
* The test author's two tests on starts, missed at first: `test-spec-301-starts.R`.

The five mistakes that reviewer A found unnoticed are noticed now (one of them, the results of the fit in a point, changes nothing
in the end, because attaching a fit clears them; tested on the point before its fit). 22 mistakes on purpose in this round: 20 noticed
at first, 2 after additions to the tests. `test-profile-v7.R` takes 45 s with other processes.

## Names and units of `opal_profile()` (head def182a8)

* `.opal_profile_estimate()` turns a label of `opal_estimates()` and values in its unit into the vector, the positions and the engine's
  values. 0.2.0's form is in `.opal_profile_element()`, unchanged, messages too. `element` is an error on the new engine.
* A name of an engine, also with a number (`log_B0`, `rdev_est[2]`, `rdev_y[2]`; the number is that of the estimate, as in `opt$par`), is an
  error that gives the label. Random, fixed and held parameters each have their text.
* Any label of a shared estimate holds all its rows; message `profile_shared`.
* Values without a place on the scale (B0 of 0, a negative width, a share of 1 or so close that the scale cannot hold it) and values beyond
  the bounds are errors before the first point; the bounds are given in the unit. A value at a bound, up to rounding, is the bound.
* `pinned$at` has `estimate` (rows that share one have the same number), `label`, `value`, `unit`, and the place and value in the
  engine's vectors. The result has `parameter` (the label given), `labels` and `unit`; `element` and `mapped_elements` are not there.
* The two specification tests on profiles use the new form, as decided; their expected numbers stay.
* Tested with half-year steps: a rate of growth, an age, and a double normal, whose slots have several scales, each at its estimate.
  Growth reference ages cannot be estimated on the new engine, so they have no profile; the age tested is `growth_t50`.
* 17 mistakes on purpose: 15 noticed at first, 2 after additions to the tests.

## What the same names would take elsewhere (asked by the orchestrator; read, not tried)

| | Now, on the new engine | What it would take |
|---|---|---|
| `opal_jitter(parameters = , scale = )` | names of the engine's vectors (`rdev_est`) | labels, and a parameter's name for all its estimates (`recruitment_deviation`), found through `.opal_fit_elements()`: about 25 lines. The scale stays that of the engine (0.1 is 10% for a parameter on the log scale), because one number is for all. The starts themselves keep the engine's names: `opal_fit(start = )` reads them |
| `opal_phases(x, ...)` | the same | the parameter's name (`recruitment_deviation = 2`, `B0 = 2`), translated to the vector; what is stored stays: about 20 lines. A vector can hold two quantities (`par_sel`: length and age). The configuration has phases already (`parameter_values(phase = )`), by name |
| `random = ` | no argument on the new engine: the column `random` of the configuration has it, by name | nothing. `opal_from_legacy(random = )` describes a model of 0.2.0 and keeps its names |

One small pull request after C1 (about 50 lines of `R/`), with the lookup of names that `opal_profile()` has now.

## The second look at def182a8 (head 36caeebe)

All points of both reviewers are done:

* **F1:** a value that is beyond a bound but agrees with it in 5 digits is the bound, so what a table or the message prints is accepted.
* **F2:** a shared estimate is held under the name that was given, in all texts. **F3:** every reader of a stored point names
  `opal_derived()`; `summary()` prints as `print()`. **F4:** a comma between held estimates.
* **F5, B2:** a name of an engine with a number is the element of the vector, as in a script for 0.2.0's engine, and the text says when it is
  fixed or random. Where the number of the estimate (`engine_name`) is another one, that is said too. **F6:** names that begin with
  what was given come first. **F7:** name and unit in `profile_below_fit`. **B1:** a name that a point holds says so.
* For #361 (review B): `.opal_profile_estimate()` looks for names in `label` only; when one element stands for several years, look in
  `also` too.
* 10 mistakes on purpose, all noticed.

**Checks on 36caeebe:** whole suite 204 files, 54,000 passed, 0 failed, 44 skipped; extended 10 files, 3,097 passed; reference 336 passed, 0 failed
or skipped; `R CMD check` 0 errors, 0 warnings, the 2 known notes. Default engine as at c8b95748, but for the row `length_grid_tails` of #437 in
the configurations that `init_from()` returns.
