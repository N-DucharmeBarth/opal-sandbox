Biology check: report invalid observed catch as its own problem, not max_relative_catch_error = Inf

Milestone "0.2.3 maintenance".

## Problem

`.opal_diagnose_report()` (`R/opal-validation.R`) sets `max_relative_catch_error` to `Inf` whenever `data$catch_obs_ysf` holds any negative or non-finite value. The biology check then fails `catch_reconstruction`. That reads as though the model failed to reproduce the catch.

The usual cause is a data code, not a model failure. MFCL marks a missing catch with `-1`. `opal_baseline_data` and `wcpo_bet_data` hold one at fleet 12, step 265 (2018 Q1). The engine removes catch only where `catch_obs_ysf > 0` (`R/dynamics.R`), so the `-1` is fished as zero, and the finite relative error at that cell is 1. Setting the cell to 0 leaves the objective unchanged and every biology check passes.

So the `Inf` sentinel hides which fleet and step are invalid, and calls a data problem a reconstruction failure.

## Proposed

* Compute `max_relative_catch_error` over the valid (finite, non-negative) observed catches only.
* Report invalid observed catches as a separate check, for example `catch_observations_valid`, or a named failure in the biology check's details. Name each fleet, step and value, with a message along these lines: "observed catch for fleet 12 in step 265 is -1 (MFCL's missing-catch code?): the model fishes it as zero; set it to 0 or NA".
* Decide whether the new check fails the biology check, or only warns. A `-1` that the engine already treats as zero arguably warrants a warning, not a failure.
* Tests: a `-1`, an NA and an Inf in the observed catch each give the new check, with the fleet and step named; valid data are unchanged.

## Notes

Found while investigating the bundled WCPO bigeye fixture: opal-sandbox `orchestration/opal-milestone-1/prototypes/wcpo-bet-model/report.md`. The fixture itself is replaced in milestone 1 (separate issue). This fix applies to any user data with such codes, so it goes to a maintenance release.
