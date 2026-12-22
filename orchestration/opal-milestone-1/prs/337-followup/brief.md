# #337 follow-up: selectivity outputs from the fit's metadata, and article order (brief, 2026-12-18)

Base: upstream dev 12864ad3 (#337 step b as PR 345 and #342 as PR 344 have merged). Fork branch `337-followup`; sandbox branch `claude/opal-milestone-1-337-followup`. Same worker as #337 step (b).

## Scope
1. The items PR 345 deferred until #342's metadata existed (its pr-draft "Deferred to a follow-up" section and CONFIG-SPEC 5.12a "Fit outputs"):
   * `opal_estimates(fit, cfg = NULL)`: forms, grids and versions from the fit's record on opal_obj (#342's `configuration$setup`), `cfg` optional; a supplied `cfg` still checked against the fit (opal_estimates_config);
   * `summary.opal_obj()` labels selectivity by slot name in natural units for configured models;
   * `opal_compare()` relabels selectivity rows by slot name;
   * anything else that section lists.
   The plot record stays small: if forms or grids need storing, add the minimum scalars and short vectors, and measure opal_obj() mem_alloc against dev (the CI memory gate is +10%).
2. **Diagnostics-forward article order (user, 2026-12-18):** reorder `vignettes/io-yft-ss3-comparison.qmd` so data, fits and diagnostics come before stock status; management quantities follow (the comparison with SS3 still shows them). Check the section order of the other user articles (quickstart, io-yft-new-interface, fit review, phased estimation) and fix any that put stock status first. Text moves only, no new analysis; render each changed article.
3. Update CONFIG-SPEC 5.12a "Fit outputs" to say what now holds.

## Rules
* Send a short design message first (where forms and grids come from; what the record gains, if anything; the article changes), then wait for my answer.
* Tests that fail on dev for each change; full suite; R CMD check; render the changed articles; NEWS in pr-draft.md only.
* Push the PR branch only until the pre-PR review; fixes after any review go to tmp-* fork branches.
* Report to the orchestrator (session_01DnfY2KFsN352tQp3kpf3R6); never quote external text.
