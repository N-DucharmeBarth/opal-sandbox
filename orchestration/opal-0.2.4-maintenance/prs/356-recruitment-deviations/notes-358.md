# #358: findings about the dropped default change

The default stays 0 in 0.2.x (user decision, `design-accepted.md`). The change to 1 is kept on the fork branch `tmp-358-default` (3a7c6ec, on b69f483b, with an earlier copy of the #356 commit). It is not in the PR. Its touched test files pass. The full suite was not completed on it.

## What a plain default of 1 does

* `io_yft_parameters` has `init_rdev_a` (28 values at 0), fixed by `io_yft_map`, and `io_yft_data` has no vector. sigma_R is 0.6, so every initial number is multiplied by exp(-0.18) = 0.835.
* Objective at the start values: 14920.5694 with 0, 14921.7122 with 1. Initial spawning biomass / B0: 1.000 with 0, 0.835 with 1.
* The issue says no stored fit is affected. That is wrong for `inst/extdata/io_yft_age_sf_fit.rds`: it has the same layout (deviations fixed at 0, no vector), so its rebuilt objective would differ from the stored one, and the rebuild check stops on a difference.
* Not affected: the opakapaka quickstart and its stored fit supply the vector (0 to 0.38). `opal_baseline`, `wcpo_bet`, `assessment_example.rds` and `opal-obj-v1.rds` have no `init_rdev_a`.
* Opakapaka with the vector removed, all 44 deviations estimated and penalised, fitted: objective 1832.463 (0) and 1832.765 (1); B0 4469.5 and 4615.8 (+3.3%); terminal depletion 0.686 and 0.663.

## The version on `tmp-358-default`

* 1 when any initial deviation is estimated, 0 when the model's own map fixes them all. `opal_model()` cannot see the map, so `.opal_runtime_data()` fills in the vector. The stored yellowfin fit then rebuilds to its stored objective (15601.98715).
* Models built directly with `MakeADFun(cmb(opal_model, data))` still get 1, so a direct yellowfin build would change.
* Phases: `.opal_phase_runtime()` already passes the model's map, not the phase's. A phase that holds every deviation gives the same phase objectives and optimum as a supplied vector of 1. With the phase's map instead, the test fails.
* Profile: a profile whose own map fixes the last estimated level of `init_rdev_a` did switch from 1 to 0. `opal_profile()` was changed to resolve the value from the profiled model's map.
* Multistart, `opal_mcmc()` joint sampling and projections of the posterior give the same results as a supplied vector of 1.

## For #361

* The rule by mode has the same three places to watch: the phase map, the profile map and direct builds.
* `shared/ss3-to-opal/ss3-convert.R` supplies the vector only when `cfg$recdev$initial` is true. `ss3-validate.R:475` assumes 0 when it is absent. Both agree with a default of 0.
* `shared/mfcl-to-opal` always supplies zeros.
