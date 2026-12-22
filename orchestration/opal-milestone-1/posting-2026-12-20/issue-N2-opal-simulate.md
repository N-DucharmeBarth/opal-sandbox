# Simulation at the interface: `opal_simulate()` and the full-likelihood build

Simulation and OSA for every model are a requirement of the project lead (2026-12-18). Follows the bug fix for `simulate()` with random deviations ({{D35}}).

### Problem

A model can be simulated only from the tape: `opal_rtmb(fit)$simulate()` returns engine vectors, and a refit replaces `fit$data` through `opal_update()`, the internal level, using three internal composition fields. The helper that does it lives in the tests. In stage 1b the observation records of #298 give each simulated value its data row.

### Scope

* The runtime builder takes a purpose, `"estimation"` or `"full"`; OSA and simulation always build `"full"` (#296's rule; the tape builder of #300).
* `opal_simulate(fit, n = 1, seed = , what = c("observations", "process"))` returns `opal_data` objects with the fit's keys and simulated values; with random deviations, `what = "process"` also draws the deviations.
* A way to rebuild a configuration on new data of the same shape (same fleets, times and bins), so a simulated data set is refitted without touching internals.
* A self-test helper built on the two (fit, simulate, refit, relative error of B0 and depletion), replacing the test-only helper.

### Acceptance

* For each bundled model, the simulated `opal_data` equal the tape's simulated vectors placed by observation record.
* Works for multinomial, Dirichlet and Dirichlet-multinomial compositions, with zero-cell skipping and lean forms switched on for estimation.
* A random-deviation model simulates and refits.
* #309's acceptance: OSA and simulation give the 0.2.1 results on the new engine.

### Dependencies

#300, #301; with #312 (OSA). Before #309.

### Design note

Proposed invariant 13 (a proposed amendment to dev/DESIGN.md); invariant 8 (simulated data are observations in calendar time).
