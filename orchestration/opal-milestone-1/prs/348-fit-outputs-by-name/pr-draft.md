# Fit outputs by name and in table units

Closes #348.

For a model built from a configuration, the fit now reads back in the
configuration's names and units. Objects without that record (0.2.0 objects,
data lists, the bundled fits) keep their engine names. No objective,
gradient, stored value or contract change.

## What changes

* **`opal_estimates()`** returns one row per estimate of every parameter
  block, not only selectivity: the keys of `cfg$parameters`, a label, the
  value and standard error in table units (`se_method` `"delta"` or
  `"direct"`), `effect` (random effects are predictions), `shared`,
  `at_bound`, `origin` and the engine name. Code that assumed only
  selectivity rows should filter on `parameter == "selectivity"`.
  `B0` has the unit mass units times count units while spawning output is
  mature biomass, else none. `year` is the model year (as
  `parameter_values(years =)` takes it). A `cfg` with other fleets, indices,
  model steps or ages than the fit's is an error, as is an `sdreport` made at
  other values.
* **Bounds**: `metrics$at_bounds` gains `label` (the engine name for objects
  without the record); warnings and the progress
  line read `label (engine name)`; `summary()` and
  `opal_compare(parameters = TRUE)` name every parameter, not only
  selectivity.
* **OSA** datasets are `CPUE <index>`, `LF <fleet>`, `WF <fleet>`, with
  calendar `year` (the one the step ends in), `season` and `time`; the time
  plot is against calendar years, and its panels are in index and fleet order.
* **`plot_composition()`** names panels by fleet and time; `fishery =` takes
  fleet ids or labels, and an unknown or ambiguous one is an error. On objects
  without the record (0.2.0 objects, for example) only numbers work:
  `fishery = "1"`, accepted before, is now an error.
* **`opal_catchability()`** adds `index_name` and `fishery_name`.
* **Age selectivity** slots are `a50`, `a95_minus_a50`, `ascending_a50`, ... in
  summaries, messages, outputs and help; `parameter_values()` and `priors()`
  accept these and still the `l50` names.

The names are derived on demand (`R/opal-names.R`). The fit's record gains the
catchability version of each index, non-default version names and each
parameter block's `origin` (run-length encoded).
Two internal helpers with no caller were removed, with the tests that only
called them. CONFIG-SPEC 5.12a and section
9 are updated, and the message-catalogue test now requires a section 9 row for
every id given to `.opal_abort()`, `.opal_warn()` or `.opal_inform()`.

## NEWS entry

* Fit outputs of a model built from a configuration use its names and units
  (#348). `opal_estimates()` returns every estimate (not only selectivity)
  with table units, delta-method standard errors, origin and an at-bound
  flag; random effects are marked as predictions. Bound warnings, `summary()`,
  `opal_compare()`, OSA tables and plots, `plot_composition()` (which now
  selects fleets by name) and `opal_catchability()` name parameters, fleets,
  indices and calendar years.
* Age-based selectivity slots are named `a50` and `a95_minus_a50` (and
  `ascending_a50`, ...). The length names are still accepted as input.

## Verification

* Full suite: 15503 expectations, 0 failed, 0 errors, 28 skipped.
* Extended reference and io_yft tests: 2755 expectations, 0 failed.
* `R CMD check --no-manual`: no errors or warnings, 2 NOTEs (`.renvignore`,
  unimported `head`/`tail`), neither from this change.
* Memory benchmark cases within the baseline limits; against `dev`, allocation
  up to +1.3% and structural size up to +3.3%.
* `assessment-tools` and `io-yft-new-interface` re-render.
