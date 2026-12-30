# Rename `rdev_y` to `rdev_est` on the new engine: notes for the brief

Decided by the project lead on 2026-12-30: after #301 B3, before part C; imports translate; `"rdev_y"` in a call on the new engine stops and names `rdev_est`; today's engine keeps `rdev_y` until #309.

Tried in a copy by the reviewer of B3 (`../301-names/review-design-and-break.md`, "The rename"), at 8bee2ff3:

1. First: `.opal_parameter_spec` has one column of engine names for both engines. It needs one per engine, or today's engine loses the deviations and stored fits and `opal_from_legacy()` stop.
2. Then five lines: `R/config-parameters.R:36`, `R/engine-objective.R:175` and `:177`, `R/engine-walk.R:145`, `R/bias-adjustment.R:733`; the old name in B3's table of old names.
3. Breaks without a word otherwise: message `opal_setup_bias_adjustment` (`.opal_bias_blocks`, `R/bias-adjustment.R:14`); `R/lambdas.R:154-158` is made the same way.
4. `phases = list(rdev_y = )` says "unknown parameters": must name `rdev_est`. A stored `opt` does not attach to a new object: translate the names there.
5. Test: a fit stored before the rename (estimates, start values, comparison), and the messages of 3 on both engines.
* The table `.opal_former_names` of B3 (tried with `c(rdev_est = "rdev_y")`: stored fits keep labels and values) can serve points 3 and 4 too.
