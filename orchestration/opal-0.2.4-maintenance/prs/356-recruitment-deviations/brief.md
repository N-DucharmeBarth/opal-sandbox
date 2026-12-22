# PR A: #356 and #358 (`356-recruitment-deviations`)

Issue texts: `orchestration/opal-milestone-1/posting-2026-12-20/issue-D35-simulate-random-effects.md`, `issue-D6-init-bias-adj-default.md`. One commit per issue (they are cherry-picked to 0.2.4 on main).

## #356
Move the two recruitment priors in `opal_model()` ahead of `get_initial_numbers()` and `do_dynamics()`, as the issue shows, with the comment on why. Tests: `opal_rtmb(x)$simulate()` runs for opakapaka with `rdev_y` random; the simulated `cpue_log_obs` depend on the simulated `rdev_y`; also `init_rdev_a` random (the issue did not check it), and fixed-effect simulation and objective unchanged. Try it on a fitted random-effect object, on io_yft, and with some deviations mapped off. The optional self-test: add it only if it runs in well under a minute.

## #358
* The default of an absent `init_bias_adj_a` becomes 1, the same as `bias_adj_y`. Look at every place that supplies or assumes the default (exported `get_initial_numbers()`, `opal_from_legacy()`, setup, projections, the sandbox converter `shared/ss3-to-opal/`), and at a data list whose `init_rdev_a` is present but mapped off at 0: say in the notes what changes for it, and give the numbers.
* `opal_check()` says when initial deviations are estimated and `init_bias_adj_a` is absent. Small, one place; it does not change `passes`.
* This changes the objective of such a model under contract v6, including a stored fit without the vector. Confirm that no bundled or extdata fit is affected, and state it in NEWS with how to keep the old value (`init_bias_adj_a = rep(0, n_age)`).
* The warning for bias adjustment below 1 is #359, not here.
