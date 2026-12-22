# Gemini review of PR 343 (#337 spec) at a23162f, condensed (user-run, 2026-12-18), with orchestrator triage

Gemini numerically verified every conversion, the default starts, prior identity and the delta-method SEs (its clean list). All findings below were verified in R unless marked plausible.

## Blocking
* **B1. No grid.** opal_config() or form() writing selectivity rows without compositions, length bins or biology has no mu or s (the selectivity_age case without n_age is the same). A 1-bin length grid gives s = NA.
  **Decision:** with no grid, a parametric selectivity row cannot be written in natural units. opal_config() and form() write no selectivity values and say so (a verb_form_values-style message naming what supplies the grid). Setup reports the missing grid. A parametric length selectivity requires length_bin_count >= 2.
* **B2. Fit outputs.** These are unspecified: an opal_obj keeps no dt, length_units or version names, and adding to obj$data would change the identity hash.
  **Decision:**
  * store display metadata under x$configuration (not hashed) when opal_obj(setup) runs;
  * the step (b) outputs take an optional cfg = NULL, falling back to engine labels for v6 objects;
  * a named helper opal_estimates(fit, cfg = NULL) returns slot names, natural values and delta SEs; summary.opal_obj() stays fast (no sdreport);
  * opal_compare() keeps its differences on the engine scale and relabels only;
  * opal_par_index() and opal_multistart() are unchanged.
  Specify the label format.
* **B3. Infinite bounds and the clamp.** The clamp rule must not turn infinite bounds finite: -Inf/+Inf map to 0/Inf on log rows and 0/1 on logit rows. Natural bounds of 0 and 1 are allowed on logit rows (unbounded); init and prior_par1 stay strictly in (0, 1). Update §5.9.
* **B4. Round-off at the default bounds.** The round trip at the default bounds (p = 7 gives 7 + 4.6e-14) breaks the adapter's default-bounds detection, and can put a converted init just outside the bounds.
  **Decision:**
  * default-bound detection with a tolerance (1e-12 on the engine scale);
  * a converted init that is within bounds in table units is clamped into the engine bounds;
  * update the stale "bit-for-bit" claims in §5.9, 5.12 and 8.5, saying selectivity round-trips to about 5e-14.
* **B5. Prior types on selectivity rows.**
  * beta on none-transform selectivity rows gives NaN;
  * student on a location slot conflicts with the adapter's one prior type per parameter.
  **Decision (lean):** in stage 1a, selectivity priors are normal (location), lognormal (log rows) and logitnormal (logit rows), all engine-normal. Beta and student on selectivity are reserved until stage 1b, which removes the adapter. Say so in R11 and setup_prior.

## Should-fix (all to do)
* **S1.** A vector `slot` aligns values with the slot order, not table order. Duplicates are rejected. Add slot = NULL to the §6.2 signatures.
* **S2.** The double normal gives NaN at peak == xmin, at peak2 == xmax, and at very wide widths (p >= ~38).
  **Decision:**
  * setup_selectivity_value errors at those singularities, with a remedy (move the peak off the grid edge);
  * the upper clamp on log rows is lowered to a value the engine evaluates (propose one, e.g. 30, and check it on io_yft and a mm grid).
* **S3.** Rewrite the lp_prior sentence: lp_prior is on the engine slots; it differs from the estimation-scale density by a constant, and from a natural-units density by the Jacobian too.
* **S4.** The clamp:
  * opal_from_legacy() clamps init, finite bounds and prior_par1;
  * init_from() clamps init only;
  * "the legacy record keeps the exact values" appears only in the opal_from_legacy() message.
* **S5.** Reject config_format < 2 unconditionally. Remedy text: rebuild with opal_config(), then init_from() a fit if needed.
* **S6.** Cross-references:
  * §5.9 transform row (logit for selectivity, fixed per form and slot);
  * setup_transform and setup_prior name the slot and version, and logitnormal requires prior_par1 in (0, 1);
  * the config_default_priors text;
  * drop the setup_units_converted claim.
* **S7.**
  * setup_selectivity_outside_grid: don't claim monotone for two-limb forms, and say whether the range is midpoints or edges;
  * setup_selectivity_implausible_width: only for estimated rows (fixed wide widths are intentional, as in wcpo_bet); add a Richards descending_offset guard;
  * setup_selectivity_value: omit an empty unit, and hint at 0 and 1 on logit slots (use 1e-4 or 0.999, or the logistic form).

## Nits (all to do)
* **N1.** print(cfg) stays compact; the slot readout goes in summary(cfg) (update §6.2), including how priors show. unused_k slots are hidden by default.
* **N2.**
  * Correct the 4e-4 figure: name its source and give values at the data-derived starts, e.g. fishing_ll_1 reads 0.369 at peak - width, because of the grid start.
  * Add "and the limb falls near 0 by the grid end".
  * Qualify start and end as the bins the limb covers.
* **N3.** Age selectivity keeps the slot names. summary and messages display A50 and A95 for selectivity_age.
* **N4.** Fix the stale "Open question" references (l.1560, §10 item 2).

## Design questions
* **DQ1.** Stage 5: how do time-varying deviations address a slot, and what does the deviation SD default to in cm? Add to §11 as an open question for stage 5.
* **DQ2.** Stage 11a: are partition offsets on log or logit slots multiplicative or on the estimation scale? Add to §11; lean towards offsets on the estimation scale (0 = none).
* **DQ3.** The double normal joiners are not unit-invariant (a 2e-3 curve difference between steps and years). Route to stage 1b's engine (gap-routing). Note it in the spec.
* **DQ4.** `slot` applies only to fixed-slot forms; knot and bin forms keep `index`. State it.
