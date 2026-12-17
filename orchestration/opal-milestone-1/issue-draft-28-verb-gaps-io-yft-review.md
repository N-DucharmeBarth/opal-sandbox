Verb gaps and setup defects found by the IO yellowfin interface review

Part of milestone "Configuration contract and stage 1a". This should land before #320 (case-study replication): every case study would hit these again.

## Problem

A usability review of the IO yellowfin article from #248 rewrote its model the way a new user would, with no exact-replication constraint. It came to 38 lines of configuration against the article's 84. It builds, fits in one `opal_fit()` call and passes `opal_check()`, and lands close to the 0.2.0 fit C2 (depletion 0.301 against 0.307).

What is still awkward in it is real interface: three verbs lack an option every case study needs, and four setup defects, all reproduced on `dev` (5911102). The full review, with evidence, is in the sandbox under `orchestration/opal-milestone-1/prs/248-io-yft-vignette/usability-review.md`.

## Gaps

1. **`weights()` takes one value per target** for `lambda`, `var_adjust` and `n_cap`: a vector the length of `target`, or named by fleet. Today a vector is rejected, so per-fleet variance adjustments need a loop. Every case study carries per-fleet variance adjustments: epo-bet, npo-swo and npo-bsh from SS3, and swpo-alb's `lf_var_adjust`.
   `weights(cfg, "length_composition", var_adjust = c(fishing_gi_1 = 0.38, fishing_gi_4 = 1.11))`
2. **`vary()` takes several targets for `by_mirror()`**, as `form()`, `weights()`, `priors()` and `parameter_values()` already do. Today a vector is rejected.
   `vary(cfg, "selectivity_length", c("fishing_trol_2", "fishing_trol_4"), by = by_mirror("fishing_trol_1"))`
3. **Named selectivity slots**, accepted wherever `index` is: `slot = "peak"`, `"plateau_width"`, `"ascending_width"`, `"descending_width"`, and the logistic equivalents. The names come from the form registry and resolve to `index`; the table does not change.
   `parameter_values(cfg, "selectivity", version = "fishing_other_4", slot = "descending_width", estimate = FALSE)`
   Storing selectivity values in length units is a separate, larger contract change; it is left to stage 1b.

## Defects

4. **`init_from()` does not check the shape of a 0.2.0 parameter list.** Given 20 rows of `par_sel` for 17 configured fleets, it writes scrambled selectivity values (about 90 rows differ) without a message. Fix: stop with a message naming both sizes when an element's dimensions do not match the configuration.
5. **A fleet with `use = FALSE` must still match the fitted fleets' `add_to_comp`, `n_cap` and `tails`.** The error names a fitted fleet, not the disabled one. Fix: compare only rows with `use = TRUE` (in `opal_setup()` and the adapter).
6. **`weights(use = FALSE)` under the Dirichlet-multinomial default leaves the disabled fleet's `length_comp_theta` estimated.** The parameter has a zero likelihood gradient and is held only by its prior. Fix: the verb fixes the fleet's dispersion row and restores it on `use = TRUE`. That is a table change, so it conforms to DESIGN principle 1.
7. **`initial_state(initial_f = )` writes rows for the fisheries only.** `opal_setup()` then stops on the index fleet's missing `initial_f` row. Fix: either write a row for every fleet, or don't require one for a fleet without catch.

## Acceptance

* Gaps 1-3: each verb accepts the new form, gives an `identical()` configuration to the equivalent loop or index call, has a documented example, and errors helpfully on unknown fleets or slot names.
* Defects 4-7: each has a regression test that fails on current `dev` and passes with the fix. Defect 4's test uses a fixture whose index series is split into mirrored fisheries.
* NEWS entries.

Not in scope (stage 1b): age-specific growth K through `biology()`, the bias-adjustment ramp from calendar break points, selectivity values in length units, a row-display helper, and `initial_state()`'s `initial_bias_adjustment` rows and dropped initial F.
