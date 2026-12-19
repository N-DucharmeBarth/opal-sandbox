# Setup and start messages: non-finite start diagnosis, composition-sample check, message fixes, years/step_in_year (#347)

Closes #347.

Milestone 1 handover review, findings 4, 9, 10 and 15. No change to any objective or to the engine.

## What changes

1. **A start that is not finite names its cause** (`R/opal-object.R`). When the fixed-effects start check fails, `opal_fit()`, `opal_report()`, `opal_diagnose()`, `opal_build()` and `opal_rtmb()` stop with the old first line and then name the non-finite likelihood and penalty terms, the first step and fleet whose harvest rate exceeds 1 (the catch exceeds the vulnerable biomass) and the `B0` start with its origin. The report is evaluated only after the check has failed, so the success path is unchanged; if the report itself cannot be evaluated, the old message stands. The random-effects explanation is untouched. New class `start_not_finite` (catalogue 9.6).
2. **Several composition samples of a fleet in one step** are the setup error `setup_composition_samples`, naming fleet, type, step, year and months, and how to combine them (summing counts changes the weighting; the message says so). 0.2.0's aggregation is unchanged.
3. **Message fixes.** `setup_composition_n` tests the effective n (after `n_cap` and `var_adjust`); the Dirichlet-multinomial integerisation message is issued only for that distribution; `opal_estimates()` and the plots no longer repeat `setup_selectivity_implausible_width` (setup issues it once per setup).
4. **`years =` and `step_in_year =`** in `parameter_values()` and `priors()` for step-indexed rows (the deviations of a quantity and `recruitment_bias_adjustment`). `index` stays the model step (documented); `years` alone matches every step of the year; both with `index`, a year or step outside the model, or a parameter not indexed by step are `verb_value` errors that give the valid range. CONFIG-SPEC states that a recruitment deviation is indexed by the step whose end spawns it (`rdev_y[step]`).
5. **Seasons within a step** stay refused: the `opal_from_legacy()` message says they are out of scope for stage 1a.

CONFIG-SPEC: catalogue rows `setup_composition_samples`, `start_not_finite`; `setup_composition_n` and the width message reworded; the two verbs' signatures; the step index paragraph in 5.9.

## Documentation

Documents #352: `lf_addtocomp` and `wf_addtocomp` are added to the predicted catch in number units before normalising, not to proportions, so the floor depends on the catch units (roxygen of `get_length_like()` and `get_weight_like()`, CONFIG-SPEC `add_to_comp`). No code or objective change; the fix is stage 1b.

## Tests

`tests/testthat/test-setup-start-messages.R` (each block fails on `dev`). Existing tests changed: `test-opal-setup.R` (the baseline's own `var_adjust` of 10000-40000 now gives a small effective n, so the test resets it to 1 to see the message), `test-selectivity-units.R` (the estimates table issues no width message), `test-random-effect-validation.R` and `test-runtime-cache.R` (mocks of `.opal_runtime_start_check()` take `...`; the fixed-effects message is matched by its first line).

## NEWS

Under the development version, "New features":

- A non-finite start of a fixed-effects fit now says why: the likelihood and penalty terms that are not finite, the first fleet and step whose catch exceeds the vulnerable biomass, and the `B0` start with its origin (#347).
- `opal_setup()` stops with `setup_composition_samples`, naming the fleet and step, when a fleet has several composition samples in one step (#347).
- `parameter_values()` and `priors()` take `years =` and `step_in_year =` for step-indexed parameters; `index` is the model step (#347).

Under "Bug fixes":

- `setup_composition_n` no longer warns when `n_cap` or `var_adjust` already bring the effective sample size down; the Dirichlet-multinomial integerisation message is no longer printed for multinomial models; `opal_estimates()` and plots no longer repeat the selectivity width message of `opal_setup()` (#347).

## Verification

See `notes.md`. Performance: no change in `opal_setup()` time on io_yft beyond noise (the new check takes 13 ms of about 2.8 s).

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2FfgyXEBoaCxgjjhvx
