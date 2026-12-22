# PR 313 (#243) Copilot re-review 6363901733 on 7de060e: 16 inline comments (paraphrased)

Max effort, about 26 min, 2400.3 AI credits (user's task log). CI on 7de060e green.

| # | id | file:line | point |
|---|---|---|---|
| R1 | 4939970585 | R/opal-setup.R:312 | Catch, index and composition fractions such as NA, -0.2 or 1.5 reach the stage checks and are called valid future-stage timing. Validate fractions in [0, 1); an interval end must be finite, above its start and at most 1, before classifying engine support. |
| R2 | 4939970640 | R/opal-setup.R:425 | Deleting all index likelihood rows passes; the adapter sets cpue_switch = 0 and silently drops every index. Require a likelihood row for each observed index and composition fleet (use = FALSE for deliberate exclusions). |
| R3 | 4939970681 | R/opal-setup.R:529 | Deleting every recruitment_deviation row leaves nothing to check; inputs lack rdev_y and model construction fails. Require the full deviation series for the supported per-step map, including fixed-zero rows when deviations are off. |
| R4 | 4939970725 | R/opal-setup.R:585 | A second row of a scalar (B0 or growth_L1 with index = 2) passes; the adapter reads index 1 only and drops the value, flag and prior. Check scalar cardinality and require index 1. |
| R5 | 4939970771 | R/opal-setup.R:647 | A matched timing row with step = NA silently drops an in-calendar observation or sample; an in-range step on an out-of-calendar observation pulls it into the fit. Validate missing steps and calendar consistency for every matched observation time. |
| R6 | 4939970802 | R/opal-setup.R:684 | Removing the fecundity version, map and rows passes, but opal_model() needs fecundity even with spawning potential. Add fecundity to the required biology quantities. |
| R7 | 4939970833 | R/opal-setup.R:818 | Zero terminal natural mortality passes, but the plus group divides by 1 - exp(-M): non-finite abundance. Require positive M at the terminal age (after resolving age or length basis). |
| R8 | 4939970865 | R/opal-setup.R:851 | Equal growth reference ages pass but VB and Richards divide by zero; Richards with growth_richards_b = 0 passes then opal_obj() rejects it. Validate distinct reference ages and a nonzero Richards exponent per version. |
| R9 | 4939970901 | R/opal-setup.R:866 | The same share label on age selectivity for one fleet and length selectivity for another passes, but the adapter merges both into one par_sel map level and ties them silently. Namespace labels by quantity and parameter, or report the limitation. |
| R10 | 4939970927 | R/opal-setup.R:1046 | With a weight grid every weight sample skips the mapping check, even with length-weight available; samples with no overlap with the converted length grid reach preparation and can get unrelated tail mass. Keep the overlap check on this path. |
| R11 | 4939970960 | R/opal-setup.R:1185 | A phases table holding every estimated element in phase 1 and freeing them in phase 2 passes, but opal_obj(setup) rejects the empty first phase. Report phases with no free parameter as setup_phases. |
| R12 | 4939971012 | R/opal-setup.R:688 | The unconditional length-weight requirement rejects biology(length_weight = NULL, weight = ...), which the engine supports. Let a weight version satisfy it when no weight compositions need the mapping. |
| R13 | 4939971046 | R/opal-setup.R:759 | Fixed initial_f = 0 (unfished equilibrium) is rejected by the log-zero whitelist, including on legacy import. Allow 0 for initial_f; keep the finite-start check for estimated rows. (G1 regression.) |
| R14 | 4939971083 | R/opal-setup.R:966 | An unused composition row with var_adjust = NA still reaches preparation, which validates before filtering fleets: unclassed error. Validate var_adjust and add_to_comp on every composition row. |
| R15 | 4939971121 | R/opal-setup.R:975 | Missing tails bypasses option validation and reaches match.arg() as an unclassed error. Reject missing tails as setup_option. |
| R16 | 4939971174 | tests/testthat/test-opal-setup-fuzz.R:328 | The documented OPAL_FUZZ_N and OPAL_FUZZ_SEED overrides make the assertions fail whatever the result: pinned cases are appended only for the default count and seed. Apply the same condition to the expected count and ids. |
