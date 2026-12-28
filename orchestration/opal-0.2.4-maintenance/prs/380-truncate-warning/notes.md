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

## Port to `main`: `local-380`, ba06fa53 (one commit on f06ac44b, not pushed)

* Direct route only: `.opal_truncate_warning()` without fleet names; the text is dev's for a direct call. `.opal_warn()` is on this branch (`R/conditions.R`). The two "To adapt" points above are settled.
* Help: figures and "when to use which" in the Details of `prep_lf_data()`; `prep_wf_data()` links there. The sentences of c22a6dd3 are merged into it.
* Tests: `test-truncate-tails.R` (4 tests, 29 expectations), `test-spec-380-truncate-tails.R` (the 9 direct-call tests, 64 expectations), the changed test in `test-composition-schemes-prep.R`.
* `release/news-draft.md`: entry, class in the table, "Documentation" entry removed (the new entry says it).
* Without the change 10 of the 13 new tests fail. The other 3 (specification tests that only expect silence: `"accumulate"` or nothing outside; fisheries not kept; bins of their own) cannot fail that way. The first fails when the check on `tails` is removed, the third when every sample is treated as pooled; the second rests on the existing `*_keep_fisheries` filter and no mutation was tried for it.
* `identical()` to f06ac44b: 228 cases (226 data lists: bundled data, prepared again with 3 likelihoods and both tails and a size range inside the grid, 200 random small ones; and objective, gradient and report of opakapaka with both tails).
* 22 test files that prepare compositions, extended tests on: 2,733 passed, 0 failed, 0 skipped, 30 warnings (`test-prep-wf.R` 27, `test-likelihoods-schemes.R` 3, none of them the new one).
* `roxygenise()`: no change. R CMD check without tests: 0 errors, 0 warnings, 2 NOTEs (hidden files; `head`/`tail`), no other undefined function.

## Review fixes: `tmp-380-fixes`, d1969e0b (one commit on 032bb70a, pushed)

| Finding | What was done |
| --- | --- |
| V1 | from `opal_setup()` the second way out names `cfg$data$compositions` and `cfg$data <- opal_data(cfg$data)`; CONFIG-SPEC and tests (a sample, and all samples of a fleet, lose all their fish) |
| V2 | no `var_adjust` in the product; without `row_fi` the order by fishery, as in the import; tested |
| V3 | `weights()`: "For samples on the model's bins", and the range does not apply to samples on bins of their own |
| V4 | both tests added; each fails with the reviewer's mutation |

* **The printed `opal_data()` call is harmless, so it is always printed.** Any valid configuration has `identical(opal_data(cfg$data), cfg$data)` (the check in `.opal_config_check()`). Run on 8 configurations: with every sample keeping some fish (a small one, `opakapaka`) it changes nothing; with samples emptied (one sample, a fleet, every sample; `opal_baseline` lengths and lengths + weights, `io_yft`) the setup stops without the call, and with it gives no warning and a finite objective.
* Tests at d1969e0b, the 6 files that use `truncate`: 723 passed, 0 failed, 0 skipped, 0 warnings. `roxygenise()`: no change. Not run again: full suite, R CMD check, numerical comparison (only texts and the check changed).
* **Port:** not changed, still ba06fa53. V3 is said there: `prep_lf_data()` "Compositions on bins of their own are not pooled, so they are not concerned"; `prep_wf_data()` speaks of native (model grid) pooling only and links to it. V1 is not on `main`. V2 is not either (imports).
