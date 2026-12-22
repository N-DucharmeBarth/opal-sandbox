# Gemini round 3 on PR 341 (#336), condensed (user-run, 2026-12-18), with orchestrator triage

Gemini reviewed tmp-336-round2-fixes, apparently at c146487, before 7c45d59 landed. Its clean list: the article's 310 parameters and stored optimum; the objective identity with mapped-off dispersion; the weights() vector forms; vary() with several targets; init_from() shapes, recycling and random effects; weight compositions; the effective-estimate wiring; test speed.

## Blocking
* **B1.** The catalogue test fails because setup_dispersion_unused is asserted through a helper. **Already fixed in 7c45d59** (expect_s3_class at test-verb-gaps.R:170). Gemini's checkout predates it. No action.
* **B2.** opal_from_legacy() with a fleet already disabled (removal_switch_f) and an unmapped log_lf_tau: the hash includes the unused flag at import, so the adapter reuses the recorded map (NULL), and the theta stays estimated while the message says it is fixed. **Fix:** in .opal_adapter(), use the cached values only when no dispersion is unused, `!any(.opal_setup_unused_dispersion(cfg)) && identical(hash...)`, and drop `unused` from the hash. Test with Gemini's reproduction.
* **B3.** .opal_setup_fished_fleets() compares calendar catch$year with model years, so with year_start_month != 1 it misclassifies catch in both directions. **Fix:** place positive catch rows on calendar steps as .opal_catch_steps() does (.opal_row_timing(split = TRUE)), and keep steps 1..n. Test both directions.

## Should-fix
* **S1.** The first row of a composition component with no siblings takes "multinomial" even under the default preset. Its dispersion handling depends on order: weights(var_adjust = c(ll, ps)) and c(ps, ll) give different parameter tables. **Fix:** a new composition row with no sibling takes the preset's default distribution (dirichlet_multinomial under "default"). Always reconcile the dispersion rows for any new composition row. Test that the two orders give identical results.
* **S2.** The setup_dispersion_unused message claims a constant prior term even when there is none (prior "none", prior_lambda 0, the prior likelihood row off, or a legacy import without a prior). **Fix:** include the clause only when a prior on those rows is active and prior_mapped_only is FALSE. Add a positive test as well.

## Nits (all to do)
* **N1.** The c(NA = ...) suggestion: fall back to a known target name.
* **N2.** vec(): validate directly, without the misleading "one per matched row: k".
* **N3.** init_from():
  * reject duplicated or empty list names;
  * a targeted legacy_argument message for an old opal_fit object (point to opal_read() or fit$parameters);
  * reject dims on 1-D parameters.
* **N4.** Align CONFIG-SPEC and ?init_from with the dimensionless par_sel rule and the "cannot be placed" message. In noun(), note the seasonal or block index split.
* **N5.** Fix the test comment at l.137; reuse the setup result at l.437-439.

## Design questions
* **DQ1a.** setup_dispersion_unused names the group when group != "all", and doesn't say "the fleet" when only one group is off. **Do now** (cheap).
* **DQ1b.** Row inheritance across groups after 1b: already routed (11a, round-2 DQ2).
* **DQ2.** A component-to-parameters registry: already routed (1b).
* **DQ3.** Decouple init_from() from the adapter's stage gates, and handle unfished fleets in stage 9: route to 1b and stage 9.
