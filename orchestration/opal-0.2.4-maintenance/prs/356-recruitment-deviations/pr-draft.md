# Simulate models with random recruitment deviations; opal_check() note on init_bias_adj_a

Closes #356
Closes #358

## Changes

**`simulate()` with random recruitment deviations (#356).** `opal_rtmb(x)$simulate()` failed for every model with `rdev_y` or `init_rdev_a` random. RTMB fills a simulated random effect in the `dnorm()` that takes it, and the dynamics used the deviations before that. `opal_model()` now evaluates the two recruitment priors before the initial state and the dynamics.

RTMB's `simulate()` does not look at the map, so it would also draw new values for random deviations that the map fixes. These now keep their values. `get_recruitment_prior()` has a new optional argument `fixed` for this. It is used only inside `simulate()`, so the tape does not change. `opal_rtmb()` and `rebuild_opal_object()` (legacy fits) both pass the fixed deviations.

Limits, all documented in `?opal_build`:

* Lambdas are not applied in `simulate()`. With `lambdas$rec` other than 1 the objective implies an SD of `sigma_r / sqrt(lambda)`, but the draws use `sigma_r`: at a lambda of 0.25, half the implied SD (0.52 drawn, 1.04 implied, for opakapaka). The same goes for `lambdas$init_rec` and for the observation lambdas. Penalties do not affect the draws either.
* A prior in `data$priors` on a random deviation block makes `simulate()` fail.
* Random deviations that share a map level are drawn separately.
* A model built directly with `RTMB::MakeADFun()` does not pass the fixed deviations, so they are redrawn there.

**Absent `init_bias_adj_a` (#358).** The default stays 0, which differs from the issue's proposal of 1. A default of 1 would change models with initial deviations fixed at 0 and no vector, such as the bundled yellowfin model and its stored fit `io_yft_age_sf_fit.rds`. Instead, `opal_check()` says, in a message of class `opal_init_bias_adj_default`, when initial deviations are estimated and the vector is absent. The message also gives the configuration's name, `initial_bias_adjustment`. Zero is about right for a penalised fit. Random-effect and MCMC fits need 1. The result of the check does not change. The rule by estimation mode is #361.

## Numerical impact

None. The objective is a sum, and only the order of its terms' evaluation changes. The opakapaka objective and gradient, its random-effect objective, the io_yft objective, and fixed-effect simulations with the same seed are identical to `dev`. The model contract stays v6.

## Verification

* New tests: `simulate()` with `rdev_y`, `init_rdev_a` and both random; the simulated CPUE and numbers follow the simulated deviations; deviations fixed by the map are kept, also in a rebuilt legacy fit; the `opal_check()` message. They fail without the changes. Independent tests written from the issues are included as well (`test-spec-356-*.R`, `test-spec-358-*.R`).
* At ed97863a, before the review fixes: full test suite 13738 passed, 0 failed, 20 skipped, 45 warnings. `R CMD check --no-manual --ignore-vignettes` with tests: 0 errors, 0 warnings, and the 2 NOTEs of `dev`.
* At 10fbe6a4, with the review fixes: the four touched test files pass (86 expectations), as do `test-opal-fit.R` and `test-assessment-tools.R`. The check without tests gives 0 errors, 0 warnings and the same 2 NOTEs. The full suite was not run again. The head, bc545787, differs from it by one documentation sentence.

## NEWS

Not edited here. Proposed entries for 0.2.4, under "Bug fixes":

- `simulate()` on the objects from `opal_rtmb()` and `rebuild_opal_object()` works for models with random recruitment or initial deviations (#356). It failed with "number of items to replace is not a multiple of replacement length" or "incompatible types". The simulated observations use the simulated deviations, and random deviations that the map fixes keep their values. Lambdas and penalties are not applied to the draws; see "Simulation" in `?opal_build` for this and other limits. Objectives and fixed-effect simulations are unchanged.
- `opal_check()` says when initial deviations are estimated and the data have no `init_bias_adj_a` (#358). The default of 0 then applies, whereas an absent `bias_adj_y` means 1. Zero is about right for a penalised fit; random-effect and MCMC fits need `init_bias_adj_a = rep(1, n_age)`. The default, the objective and the check's result are unchanged.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2JqmnMX5ckE6WEs1Fo
