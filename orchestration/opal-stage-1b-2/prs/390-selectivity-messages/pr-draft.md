# Selectivity: estimates off the length grid, and the slots that a form has (#390)

* **`summary()` names estimated locations outside the bins of the model**, on both engines: `Selectivity off the grid: a:l50 150 cm (bin midpoints 15 to 95 cm)`. `opal_setup()` says it of the starting values; of the estimates nothing did. In the south Pacific albacore model an index's l50 was estimated at 178 cm on a grid to 129 cm. There the curve only rises or falls over all fish, so the data say little of the location. The names are in `summary(x)$off_grid`.
* **A wrong slot is answered with the slots that the form has.** `slot = "peak"` on a logistic curve listed `unused_3` to `unused_6`, names of empty places in the 0.2.0 engine. When forms are mixed the message also gives the versions that have the slot: `version = "b"`.
* **The start of a double normal with the largest count in the first length bin** lay on the edge of the grid, where its ascending limb is undefined, and `opal_setup()` refused opal's own start. It now lies half a bin above. No other start changes.

No fit changes, except that models that stopped at setup for the last reason now run.

## How it was checked

`test-selectivity-messages.R` (30 checks), 3 deliberate mistakes, all noticed. Whole suite at 3301e9dc: 222 files, 56,318 checks, no failure; one error in `test-mcmc-processes-v7.R`, which needs the installed package and comes on every branch when the tests run from source. `R CMD check` without tests, vignettes and manual: 2 NOTEs that were there before (`.renvignore`, `head()` and `tail()`).

## NEWS

* `summary()` of a fit names estimated selectivity locations (such as `l50` or `peak`) that lie outside the bins of the model. A wrong `slot` in `parameter_values()` and `priors()` is answered with the slots that the form has and, where forms are mixed, the versions that have it. The default start of a double normal no longer stops `opal_setup()` when the largest count is in the first length bin (#390).
