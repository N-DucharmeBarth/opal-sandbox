Setup and start messages that replication will meet (before #320)

Part of milestone "Configuration contract and stage 1a". From the milestone 1 handover review, part 1 (findings 4, 9, 10 and 15): building NPO swordfish and SWPO albacore from scratch through the stage 1a interface. These are the frictions that #320 (replication of the case studies) will meet daily, so they come first. All size S.

## Changes

1. **A start that is not finite names its cause** (finding 4). Today `opal_fit()`, `opal_report()` and `opal_diagnose()` stop with one line when the objective at the start is not finite; the fixed-effects path gives no component. `opal_diagnose()`, and the error of `opal_fit()`, evaluate the report at the start and name:
   * the likelihood and penalty terms that are not finite;
   * the first step and fleet whose catch exceeds the vulnerable biomass;
   * the `B0` start and where it came from (data-derived default or user).
   Nothing changes in the engine (keeping numbers positive under infeasible catch is 1b work).
2. **Several composition samples of one fleet in one step** (finding 9) stop `opal_setup()` with an engine message that names no fleet or step. Add a setup check that names the fleet, the step, the number of samples and how to combine them (classed, in the message catalogue).
3. **Two setup messages are wrong for the model** (finding 15):
   * `setup_composition_n` warns about large input sample sizes and recommends `n_cap`/`var_adjust` even when `var_adjust` is set: test the effective n after `n_cap` and `var_adjust`;
   * the Dirichlet-multinomial integerisation message is printed for multinomial models: issue it only for the Dirichlet-multinomial;
   * value messages (e.g. the selectivity width message) are repeated by every `opal_setup()`, `opal_estimates()` and plot call: issue them once per setup.
4. **Step-indexed rows by year** (finding 10, verb part only): `parameter_values()` and `priors()` take `years =` (and `steps =`) for step-indexed parameters, so `parameter_values(..., years = 2021)` works where today `index = 2021` matches nothing. CONFIG-SPEC states which step a recruitment deviation is indexed by. (Whether that should change is a 1b question.)

## Out of scope

Seasons within a step (0.2.0's `n_season > 1`): out of scope for stage 1a and #320 (decided 2026-12-18); `opal_from_legacy()` keeps refusing them, with a message that says so.

## Acceptance

* A test for each change that fails on `dev`.
* Messages added to CONFIG-SPEC's message catalogue (section 9).
* No change to any objective; CI timing and memory gates pass.
