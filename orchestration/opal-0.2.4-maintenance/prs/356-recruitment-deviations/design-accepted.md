# PR A: accepted design (orchestrator, 2026-12-22)

**#358 parts below are ON HOLD (2026-12-22): the user decides whether the default changes at all. #356 stands.**

* **#358 default.** Absent `init_bias_adj_a` means 1 in `get_initial_numbers()` and `opal_model()`. The staged workflow (build, rebuild, report, fit, sample, profile) uses 0 instead when the map fixes every initial deviation. Reason: the issue says no stored fit is affected, but the stored `io_yft_age_sf_fit.rds` (and models from `io_yft_data`) has `init_rdev_a` fixed at 0 and no vector; a plain default of 1 changes its objective and `opal_report()` stops. With some deviations estimated and some fixed, all get 1, as recruitment does.
* The choice follows the **model's own map**, not a temporary one (a phase, a profile, a multistart). A phase that holds the deviations must not switch the value.
* **Note in `opal_check()`:** a message of class `opal_init_bias_adj_default`; `passes` unchanged.
* **#356, partly mapped random `rdev_y`:** `simulate()` must not draw a new value for a deviation the map fixes, if this can be done without changing the objective or adding branches on parameters. If not, document it in the notes and the help page as a known limit.
