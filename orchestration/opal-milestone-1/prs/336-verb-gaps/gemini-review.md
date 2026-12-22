# Gemini review of PR 341 (#336) at 2583552, condensed (user-run, 2026-12-18), with orchestrator triage

Gemini ran the verb-gaps, catalogue and io-yft tests (2418 passed). All findings were reproduced in R. Its clean checks: the article's 310 and 308 parameter counts and stored optima; weights() validation; vary() several targets; init_from() on all four bundled lists and on random-effect fits; weight compositions; revert checks.

## Blocking
* **B1.** Legacy-imported configurations (opal_from_legacy): `.opal_legacy_hash_values(cfg)` ignores the unused-dispersion state. So the recorded map overwrites the recomputed one, and the theta stays estimated while setup_dispersion_unused says it is fixed. **Fix:** include the unused-dispersion set (or the likelihood use flags) in the hash. Test with opal_from_legacy then use = FALSE.
* **B2.** init_from() checks the element count before the dimensions, so a transposed or reshaped par_sel with the same count (6x3, 9x2) silently scrambles selectivity. Higher-rank arrays are mis-formatted in the message. **Fix:** par_sel must be a matrix with dim (n_fishery, 6), or a vector of the right length if that is intended. Format all dims.
* **B3.** init_from() n == 1 handling:
  * it skips the shape check on the CONFIG-SPEC promise "a single value is recycled", but only index parameters recycle, so other elements write element 1 only (rdev_y = 5 gives c(5, 0, 0));
  * n == 1 with expected == 0 is silently accepted;
  * without biology() (no n_age), an unclassed if() error.
  **Fix:** recycle a single value to the full expected size for every element when expected >= 1; reject n == 1 when expected == 0; raise a classed opal_legacy_shape when the size is unknown. The test asserts all values.
* **B4.** Phase and random-hyperparameter validation in opal_setup() ignore the unused dispersion, so a schedule broken by use = FALSE passes setup and fails in opal_obj(). **Fix:** see "Centralise" below.

## Should-fix
* **S1.** weights() with target = NULL and a named vector:
  * it aborts with verb_no_rows when the (component, group) has no rows yet, unlike the per-target loop;
  * a new composition row takes "multinomial" while the others are Dirichlet-multinomial, so setup fails.
  **Fix:** defer the empty-targets check until the names are folded in. A new composition row takes the component's existing distribution (and its dispersion row), else the preset default. Document it.
* **S2.** Zero-length vectors for lambda, var_adjust or n_cap silently return cfg unchanged, or blame target (also in the backlog). **Fix:** reject them with a value error naming the argument.
* **S3.** Duplicated target is deduplicated before the positional-length check. **Fix:** reject duplicated target, as vary() does.
* **S4.** print.opal_setup() overcounts estimated parameters when dispersion is mapped off. **Fix:** see "Centralise".
* **S5.** initial_f exemption:
  * it uses `unique(catch$fleet)`, not positive in-calendar catch, so zero-value or out-of-calendar catch counts as fished;
  * the missing-row check is in the adapter, reports one fleet at a time, and vanishes in 1b;
  * initial_state() rejects initial_f = 0 although setup allows fixed 0.
  **Fix:**
  * "caught" means positive catch inside the calendar;
  * check for missing rows in opal_setup() (counts phase), collecting every missing fleet;
  * initial_state(initial_f = 0) is allowed and written fixed (unfished equilibrium).

## Centralise (fixes B4, S4, part of S5; Gemini DQ4)
One setup helper gives the effective estimate flag, `estimate & !unused dispersion`, with the shared-parameter rule (DQ1b): a shared (share label) dispersion parameter stays estimated while any fleet sharing it is in use. Use it in:
* the phase checks (.opal_setup_check_phases, .opal_setup_free_phases);
* the random-hyperparameter check;
* print.opal_setup();
* the defaults message;
* the adapter.
Required-row checks live in setup, not in the adapter, so stage 1b inherits them.

## Nits (all to do)
* **N1.** vary() on a population quantity with several targets gives by_mirror guidance. Check the kind first.
* **N2.** Document opal_legacy_shape (and recycling) in ?init_from. For rdev_y, "steps" when dt < 1 (update CONFIG-SPEC §9.6).
* **N3.** The adapter's distribution-mismatch error should name the fitted fleets.
* **N4.**
  * A test with two differing fitted fleets plus one disabled fleet, asserting the disabled one is not named.
  * The article should use the single vary(c("fishing_trol_2", "fishing_trol_4"), by = by_mirror("fishing_trol_1")) call, since this PR adds it.

## Design questions
* **DQ1a.** A mapped-off theta keeps a constant prior term (+1.61), like fixed slots; point estimates are unaffected. **Accept.** Document it in the setup_dispersion_unused text or CONFIG-SPEC.
* **DQ2.** The unused-dispersion rule is keyed by target only. Partitions key by (target, group). **Key by (target, group) now** (cheap, forward-compatible).
* **DQ3.** The hard-coded c("length", "weight") prefixes should become a registry of component to data-specific parameters, for future components. **Stage 1b** (gap-routing).
