Part of milestone "Stage 1b: new engine" (decision #{{B3}}).

## Goal

The remaining functions that read the 0.2.0 data list or report run on new-engine objects: `opal_msy()` and reference points, one-step-ahead residuals (`opal_osa()`, `plot_osa_*()`), `opal_sensitivity()`, validation (`R/opal-validation.R`), `opal_catchability()`, `opal_compare()`, natural-mortality helpers.

## Scope

* Each reads the configuration, the engine inputs or the `get_*()` outputs (#{{N5}}) instead of `data$...` and the 0.2.0 report.
* MSY and reference points use the engine's survivorship calculation (invariant 11).
* A test inventory: grep shows no `data$` read of a 0.2.0 data list and no 0.2.0 report field outside `opal_from_legacy()`.

## Acceptance

* Each function on new-engine objects of the bundled models equals its 0.2.0 result (reference harness #{{N1}}).
* The grep test above passes.

## Dependencies

#{{E5}}, #{{N5}}.

## Design note

Invariant 11 (one survivorship calculation); §7 return shapes kept where they are public.
