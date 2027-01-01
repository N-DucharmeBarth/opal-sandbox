# #312, residuals on the new engine: notes of the worker

Branch `tmp-312-osa` (fork), on `302-catchability-unit` 1c0b6fcf. Merges with `tmp-444-average-catchability` (3f30c1b4) without conflict; its tests, the gate's and `test-osa-v7.R` pass together.

## How it is built

* `R/opal-residuals-v7.R`: what is calculated, the table, the expected time and progress. The calculations stay where #300 put them.
* `.opal_informs_catchability()` (`R/engine-objective.R`) finds the first value that counts of each averaged catchability. It reads the random set, the map and the priors, so it works for a catchability that the user made random and for #444's setting alike.
* `.opal_predict_index(given = )`: these values are given to all others. Without that a value *before* the first one of another catchability had no finite integral and was blank (test).
* `.opal_index_residuals()` and `.opal_engine_composition_residuals()` wrap themselves in `.opal_with_tape_settings()`, so no caller can forget it.
* The clock is an environment at `object$env$opal_clock`; `.opal_predict()` is the one place where RTMB is called and counts. Without a clock nothing changes. Long runs are cut into parts of at least a minute and 20 times the taping, which changes no number.

## Differences from 0.2.0

Order of the indices (by time); `observed` and `predicted` are proportions; rows for data that the fit does not use; `type` is index, length or weight; one data set for an index whose catchability has versions, where 0.2.0 has one per version.

## For #311

Same columns as its tables where the content is the same, with one exception: `year` is the year of the data, as `years` chooses by it, not the model year.

## Found beside it, not changed

* `opal_from_legacy()` drops weight compositions that a data list holds only in prepared form (`wf_*`, as `opal_example_inputs()` has), without a message: the new engine fits without them, 0.2.0's engine keeps them (term of 187). `study/against-0.2.0.R` removes them first.
* Matrix keeps a Cholesky factor in the matrix, and TMB changes that matrix in place: a second `Cholesky(H)` of `spHess()` gives the old factor. Copy it first.

## To do

* The project lead's answer on the default with random effects (`alternatives.md`), then the draw if wanted.
* `simulate()`, mean size, `opal_msy()` and the rest of #312 are not here.
