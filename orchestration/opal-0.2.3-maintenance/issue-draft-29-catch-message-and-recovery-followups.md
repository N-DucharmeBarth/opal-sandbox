Follow-ups from the 0.2.3 release review: non-finite catch message, duplicate makeadfun_args abbreviations, recovery advice outside opal_read()

Milestone "Configuration contract and stage 1a" (milestone 1), folded into the cleanup PR: points 2 and 3 touch the same code (`.opal_read_check_args()`) as the cleanup backlog item on the recovery hint's own copy of the model aliases (from #321's review), and point 1's message change lands on dev anyway.

Found by the independent (Gemini) review of the 0.2.3 release (PR text in opal-sandbox `orchestration/opal-0.2.3-maintenance/release/`). None blocks 0.2.3; the NEWS text was corrected there.

## Problems

1. **Wrong reason for `-Inf` catch.** The `non-finite` message of `.opal_catch_observation_warning()` and the `opal_data_catch_invalid` error (`R/opal-validation.R`) say "The model cannot be evaluated with this value". That holds for NA and NaN (error at taping) and `+Inf` (non-finite objective), but not for `-Inf`: the model evaluates it as no catch for the whole fleet (sum is `-Inf`, so the composition switch in `R/model.R` treats the fleet as having no catch). `-Inf` is the only non-finite value a stored 0.2.x object can hold and still build, so it is the main way users see the biology-check message.
2. **Duplicate abbreviations in `makeadfun_args`.** For an unbuilt object saved before 0.2.1 with `makeadfun_args = list(p = NULL, prof = "log_B0")` (or `list(r = TRUE, ri = FALSE, intern = TRUE)`), `.opal_makeadfun_resolve_names()` resolves both to the same formal and `.opal_read_check_args()` (`R/opal-io.R`) prints `names(args) <- c("profile", "profile"); args[["profile"]] <- NULL`, which drops the wrong entry; the printed snippet then fails.
3. **Recovery advice outside `opal_read()`.** `opal_from_fit()` (its own example uses `read_opal_fit(..., rebuild = FALSE)` then `opal_from_fit()`) and `opal_save()` of an in-memory legacy `opal_fit` bypass `.opal_read_check_args()` and give the generic "Rebuild the object without it." advice.
4. **Validation boundary (decided below).** `.opal_validate_catch_observations()` runs in `opal_obj()` and `opal_update(data = )` only. A stored object with `-Inf` catch reads and accepts `opal_update(priors = , lambdas = )`, but `opal_profile(prior_mapped_only = TRUE)` passes `data =` and so errors per point, while `prior_mapped_only = FALSE` fits each point and marks `passes = FALSE`. 
5. **`max_relative_catch_error` and `negative-changes-fleet` cells.** These cells are excluded from the metric (target `NA`), although the engine removes zero catch there too. `passes` is already FALSE through `catch_observations_valid`; see the rule below.

## Proposed

* (1) Word the message per value: NA/NaN/`+Inf` "cannot be evaluated"; `-Inf` "is treated as no catch for the whole fleet, which changes the model". Same text on dev and any later maintenance branch.
* (2) Drop entries by index, then rename the rest; test both reproductions by running the printed snippet.
* (3) Run the same check with the recovery advice in `opal_from_fit()` (and so in `opal_save()` of a legacy fit).
* (4) Check catch wherever the model is evaluated with the stored data: add the check to `opal_profile()` (every path, not only `prior_mapped_only = TRUE`) and `opal_read(rebuild = TRUE)`, so a stored object with `-Inf` catch fails the same way on every path.
* (5) Compare `negative-changes-fleet` cells with 0 in `max_relative_catch_error`, as for warning-only cells: the engine treats them as zero catch. `passes` is already FALSE through `catch_observations_valid`, so only the metric becomes more honest.
* A bundled-model test with no invalid catch (opakapaka or io_yft) beside the `-1` one, on any branch where `opal_baseline` still holds the `-1`.
