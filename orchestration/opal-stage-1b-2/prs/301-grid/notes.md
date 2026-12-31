# Part C2 of #301: `opal_grid()` (worker, 2026-12-31)

Branch `301-grid` from ec643924, on the fork as `tmp-301-grid`. Independent of C1. `R/` +60 lines net, 15 of them help.

## What was done

* **Scenarios are configurations** (decision 3). Anything else is the error `opal_grid_scenarios`, before the first fit, with an
  example that runs. Each is set up with `opal_setup()` and gets `control`, `makeadfun_args` and the metadata of `x`. Its phases are
  its own: `phases` that `opal_update()` gave `x` are not used, because they name the elements of another model; the help says so.
* A scenario that cannot be set up is a row with its error, and the others go on.
* **Messages.** A message or warning of the set-up is given for the first scenario that has it. Those that a scenario has alone are
  always given. The texts at the start of a fit were already given once (`.opal_say_once()`).
* **Checkpoints.** The key has the identity (configuration, inputs, signature of the engine), control, fit arguments and phases as
  before, and on the new engine the id of the outputs, which is outside the identity: with #303 a grid with other outputs must not
  reuse a fit without them. A different `origin` of a row reuses the checkpoint; the model then has the stored configuration.
* **Nothing estimated** (decision 5): evaluated, stored as a fit with no parameters, and checked. `opal_check()` failed on such a model with
  an error of RTMB ("Wrong range component"); now the checks without a gradient or a Hessian decide. On the new engine only.
  `opal_fit()` and `opal_attach_fit()` still stop there, as before.
* `opal_grid_mcmc()` and `opal_grid_draws()` stay refused (C3).

* **With dev merged** (925b6f48: #437, #438; no conflicts): `opal_compare()` names `length_grid_tails` among the rules, with
  "renormalise" for 0.2.0's engine.

* **A point of a profile** as `x` is refused (error `opal_grid_point`; ruling on C1): the scenarios would be fitted without what it holds.

## For later

* C1 has the same lines for models without estimates (`.opal_attach_start()`, `opal_check()`), so the two merge there without a conflict.
  Both add rows at the same place in three lists, which conflict and keep both: the gate's table (`R/opal-gate.R`), the catalogue in
  CONFIG-SPEC and the list of calls in `test-opal-gate.R`.
* A saved grid has each configuration twice, in the model and in `settings$scenarios` (as 0.2.0 has its arguments). For
  `opal_baseline` that is 33 MB for each scenario. Not changed.

## Tests

The test author's three tests on grids pass (`test-spec-301-grid.R`); the two on starts belong to C1. New: `test-grid-v7.R` (17 s).
18 mistakes on purpose: 17 noticed at first, one after an addition to the tests (the check's arguments in a model without estimates).

## Checks on d5e100c6 (dev 925b6f48 merged)

Whole suite 204 files, 53,678 passed, 0 failed, 44 skipped; extended 10 files, 3,100 passed, reference 336 passed, 0 failed or
skipped; `R CMD check` 0 errors, 0 warnings, the 2 known notes. Default engine: outputs and messages as at c8b95748, except that
the configurations that `init_from()` returns have the row `length_grid_tails` of #437 (compared element by element: nothing else).
The last commit only adds the refusal of a point; run on it: `test-grid-v7.R`, `test-spec-301-grid.R` and the catalogue test, 0 failed.

## The two reviews of 077c860d (head e74f125d)

* Done, on both engines: `directory` is tried before the first fit; a fit is kept when its checkpoint cannot be written (warning); an invalid
  checkpoint names the file and the two ways out; configurations for 0.2.0's engine and one configuration in place of the list are refused;
  a print method. New engine: the line before each scenario, unknown names in `fit_args`, `settings$scenarios` is no longer stored.
* **Without building:** `opal_obj()` has the same identity and bounds as `opal_build()` of it (tried on `opal_baseline`, and on small models with and
  without random deviations), so the key needs the set-up only. On `opal_baseline` that saves about 7.5 s of 13 to 20 s for a scenario that is
  reused; a model with no estimates is recognised without building too.
* A checkpoint is compared with the target of the scenario's identity, besides key and checksum. What is reused gets the configuration (`origin`) and the
  metadata of this run.
* `.opal_say_once(every = TRUE)` serves the texts of the set-up; the handler of its own is gone.
* A nit N6 (`opal_compare(parameters = TRUE)` with a model without estimates) is fixed in C1.
* C3: `opal_grid_mcmc()` has no checkpoints; `settings$directory` is there to use (ruling: C3 decides).
* 14 mistakes on purpose, 12 noticed at first, 2 after additions (the key of the file; every message held back in a fit).

**Checks on e74f125d:** whole suite 204 files, 53,722 passed, 0 failed, 44 skipped; extended 10 files, 3,100 passed; reference 336 passed, 0 failed
or skipped; `R CMD check` 0 errors, 0 warnings, the 2 known notes. Default engine as at c8b95748, but for the row `length_grid_tails` of #437.
