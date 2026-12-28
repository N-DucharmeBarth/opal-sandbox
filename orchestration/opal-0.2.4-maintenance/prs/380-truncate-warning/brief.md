# #380, current engine: warn when `tails = "truncate"` meets fish outside the size range

User decision of 2026-12-23 (issue #380, "Current engine"). #380 stays open for the new engine: the PR closes nothing.

## The problem

With `tails = "truncate"` and `min_size` / `max_size` (`lf_minbin` / `lf_maxbin`, `wf_*`), the data add the fish outside the range to the end bins, but the prediction drops the fish outside. The end bins then compare different things. In a simulation from Opakapaka (100 data sets, `sigma_R` fixed at the truth) with 5, 15 and 30% of the fish outside, B0 was 86%, 11% and 606% too high; with `"accumulate"` 1 to 2%. With no fish outside the range, `"truncate"` is right.

## What to build

A **warning** (id `setup_truncate_tails`, so class `opal_setup_truncate_tails`). No result changes: data list, objective, gradient and report stay the same.

* **When:** `tails` is `"truncate"`, and a fitted fleet has samples whose counts lie outside its size range and are pooled into the end bins.
* **Silent:** for `"accumulate"`; when no fish lie outside; for fleets that are not fitted (`use = FALSE`, not in `lf_keep_fisheries` / `wf_keep_fisheries`) and samples that are not used (model years); where nothing is pooled (samples on bins of their own); for components without samples.
* **Where from:** `opal_setup()`, and direct `prep_lf_data()` / `prep_wf_data()` calls. Once per component and call, not twice when `opal_setup()` calls the preparation itself.
* **Share:** for each named fleet, the counts outside the range divided by all counts of its used samples, as given (before the cap, `var_adjust` and `add_to_comp`), in percent. A share that would print as 0% prints as "<0.1%".
* **Text**, in this order: what happens in one or two sentences; the fleets with their shares; the ways out, each on its own line:
  * `"accumulate"` (the default): from `opal_setup()` as a `weights()` call that runs as printed; from a direct call as `lf_tails = "accumulate"` / `wf_tails = "accumulate"`;
  * or leave those fish out of the data (their counts removed, so that the sample size is that of the fish inside).
  `opal_setup()` names fleets by name; a direct call names fisheries by number.
* **What cannot be checked:** a data list that is already prepared, and an import from one, holds pooled counts. No guess and no message there; the help says so. Find out what `opal_from_legacy()` does with `tails` and the size range, and what is then true for an edited import.

## Help and text: when to use which

* `"accumulate"`: the end bins are minus and plus groups in data and prediction. For most models; the default.
* `"truncate"`: only when no fish outside the range are in the data, for example fish that were not sampled reliably below a minimum landing size and were left out.
* Give the figures above once, in `weights()`; the preparation functions say it shortly and link there.
* `vignettes/assessment-tools.qmd`, about line 179: its advice ("Use "truncate" when sampling excluded fish outside the observed range") must say that such fish must not be in the data.
* CONFIG-SPEC: a row in section 9, and the `tails` row in section 5.10 if it needs a word. DESIGN is not touched.

## Tests

One for each case above, for lengths and weights where the code differs. Follow both printed ways out and check that the warning is gone. Tests that use `"truncate"` today and now warn expect the warning; no assertion becomes weaker.
