# Warn when tails = "truncate" meets fish outside the size range

Part of #380

With `tails = "truncate"` and a size range (`min_size` / `max_size`, or `lf_minbin` / `lf_maxbin`, `wf_*`), the data add the fish outside the range to the end bins, but the prediction leaves them out. The end bins then compare different things. In a simulation from Opakapaka (100 data sets, `sigma_R` fixed at the truth) with 5, 15 and 30% of the fish outside, B0 was 86%, 11% and 606% too high; with `"accumulate"` 1 to 2%. This PR warns where it happens.

#380 stays open for the new engine, where `"truncate"` drops fish on both sides (#300).

## Changes

- A warning (`opal_setup_truncate_tails`), one per composition component and call, when `tails` is `"truncate"` and a fitted fleet has fish outside its size range that are pooled into the end bins. It names the fleets with the share of their fish outside, and gives two ways out: `"accumulate"`, or leaving those fish out of the data.
- The share is the counts outside divided by all counts of the fleet's used samples, as given (before the cap, `var_adjust` and `add_to_comp`). Samples on bins of their own are not pooled: they count in the total, not as outside.
- It comes from `opal_setup()`, which names fleets and prints a `weights()` call that runs as printed, and from direct `prep_lf_data()` / `prep_wf_data()` calls, which name fisheries by number and give their own argument.
- An import by `opal_from_legacy()` is checked too, edited or not: a prepared data list keeps the proportions by bin from before the pooling (`lf_obs_in`, `wf_obs_in`). Sizes capped before the import stay capped, so the share then weights the samples by their capped sizes.
- Not checked: a prepared data list given straight to `opal_obj()`. The help says so.
- Help: when to use which, with the figures above, in `weights()`; short notes in `prep_lf_data()`, `prep_wf_data()` and the likelihood table's page; the advice in `vignettes/assessment-tools.qmd`; CONFIG-SPEC sections 5.10 and 9.4.

## Numerical impact

None. Engine inputs, objective, gradient and report are identical to `dev` (see Verification).

## Verification

R 4.6.2, on `dev` 8e71f5f1.

- `identical()` to `dev` for engine inputs, objective, gradient and report: a small model with `"truncate"` and fish outside (multinomial, Dirichlet, Dirichlet-multinomial); `opal_baseline` with `"truncate"` and fish outside in lengths and weights (direct, imported, imported and edited); and the bundled `opal_baseline`, `opakapaka`, `wcpo_bet` and `io_yft`, direct and through `opal_setup()`. `wcpo_bet` is not finite at its bundled start on either side, so it was compared at a higher B0.
- New tests in `test-truncate-tails.R`: 53 passed. Every one fails without the change. They run both ways out and check that the warning is gone.
- `test-composition-schemes-prep.R`: the one existing test that uses `"truncate"` with fish outside now also expects the warning.
- With `NOT_CRAN=true` and the extended tests, the 43 test files that prepare compositions or use `"truncate"`: 10,520 passed, 0 failed, 0 skipped.
- R CMD check without tests, manual and vignettes: 0 errors, 0 warnings, 2 NOTEs, neither from this change.

## NEWS

- `opal_setup()`, `prep_lf_data()` and `prep_wf_data()` now warn when `tails = "truncate"` is used with fish outside the size range (`min_size` / `max_size`, `lf_minbin` / `lf_maxbin`, `wf_minbin` / `wf_maxbin`). The data add these fish to the end bins and the prediction does not, which can bias the fit strongly. The warning names the fleets, their share of fish outside, and the ways out. No result changes (#380).

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2JqmnMX5ckE6WEs1Fo
