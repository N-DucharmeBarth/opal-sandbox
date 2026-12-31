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
| Object in memory after reading | 39 MB | 793 MB | (running) |
| File | 6.8 MB, 0.4 s | 136 MB, 8.1 s | (running) |
| Checksum of the record | 0.0 s | 4.9 s | |
| Fit / profile | 64 s / 672 s | the same but for the checksums | 123 s / (running) |

One fit is 38 MB, 33 of them the configuration and 4 the engine's inputs; the rest of a point is below 0.1 MB.
`opal_derived()` takes 0.1 s. In the session that makes the profile the points share the configuration in either form.


## Mistakes made on purpose

20 in the new code: 18 noticed at first, 2 after additions to the tests (the start of a point, and the order of its elements).
