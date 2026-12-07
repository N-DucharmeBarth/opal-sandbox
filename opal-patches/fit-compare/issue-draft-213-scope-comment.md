Design decisions for this issue, agreed before implementation:

* `what = "phases"` (one row per fit and phase) is used on its own; combining it with `"fit"` or `"diagnostics"` errors and points to two calls.
* `"fit"` columns: `max_gradient` comes from the stored `opal_check()` result and falls back to the optimisation record when the fit was not checked; `positive_hessian` and `check_passed` are `NA` without a check. `"diagnostics"` adds `max_gradient_opt` (the optimisation record's final-point value). `opal_multistart()`'s table is unchanged (it keeps `NA` for unchecked fits).
* `parameters = TRUE` names the largest difference in `opt$par` order (for example `par_sel[2]`), as elsewhere in opal.
* **Added to the scope:** an exported utility converting between `opt$par`-order names and the parameter's array notation, both ways (for example `par_sel[2]` and `par_sel[1, 2]`; a map level shared by several elements lists them all). This is the index confusion in #199.
* `fn_evals` / `gr_evals` sum `nlminb()` evaluations over every pass of every phase (Newton polish excluded).
* `opal_phase_records()` on an unphased fit gives one row for the whole fit.
* `print()` shows a header line and 6 significant digits; the data keep full precision; the `par` / `active` list-columns are hidden from the print only.
* `delta` is relative to the lowest objective among the fits; `reference` applies to parameter differences only.
* No `summarise =` argument in this issue.

---
_Drafted with [Claude Code](https://claude.ai/code)_
