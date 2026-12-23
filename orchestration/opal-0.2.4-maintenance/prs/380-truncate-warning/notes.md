# 380-truncate-warning

* Base upstream/dev 8e71f5f1. Head: bc3ee6be02ecd46ae0fc4183e1888ecc98fc2735 (pushed).

## What changed
* `R/composition-schemes.R`: `.opal_truncate_warning()` (check and text), called from `.opal_prepare_compositions()`; `.opal_truncate_warning_stored()` for an unchanged import.
* `R/opal-legacy.R`: `.opal_prepare_quietly()` also sets the option `opal.setup_fleets` (fleet names, NA = not fitted) for its one call; `.opal_adapter()` checks the stored fields of an unchanged import.
* Help, vignette, CONFIG-SPEC 5.10 and 9.4, catalogue test, new `test-truncate-tails.R`.

## Imports: the brief was wrong
* A prepared list does not hold pooled counts only. `lf_obs_in` / `wf_obs_in` are the proportions by bin before pooling (since v0.1.2), and `opal_from_legacy()` reads that field. The tables of an import hold count = obs_in * n * var_adjust on the whole grid, with `tails`, `min_size` and `max_size`.
* So an import is checked, unchanged (stored fields) or edited (prepared again); both give the same text and shares.
* Limit: n is after the cap, so capped samples count with their capped size in the share.
* A list given straight to `opal_obj()` is not checked (not asked for); it could be, from the same fields.

## Decisions
* Denominator: all counts of the fleet's used samples, also samples on bins of their own.
* Only the ends with fish outside are named (`min_size`, `max_size` or both).
* The printed `weights()` call covers the whole component (one `tails` per component); the comment "for all fleets" is added when several fleets are fitted.
* Samples a Dirichlet-multinomial leaves out (size rounds to 0) still count in the share. A fleet with `lambda = 0` counts as fitted, as in #369.

## Port to main (0.2.3)
* Applies: `.opal_truncate_warning()` with its call in `.opal_prepare_compositions()`, direct route only (`native_i`, `flat_order`, `_fishery`, `_minbin` are all there); help of the two preparation functions; the vignette; the direct-call tests; the changed test in `test-composition-schemes-prep.R`.
* Does not apply: fleet names and the option, the `weights()` text, `.opal_truncate_warning_stored()`, `R/opal-legacy.R`, `R/opal-verbs.R`, `R/config-likelihood.R`, CONFIG-SPEC, catalogue test, the opal_setup and import tests.
* `R/conditions.R` is not on main: `.opal_warn()` needs a replacement there (a classed or a plain warning).
* The help of the preparation functions links to `weights.opal_config`, which main lacks: put the figures in their Details instead.

## Verification
See pr-draft.md. Without the change: 21 failures and 1 error, in each of the 7 tests of test-truncate-tails.R.
