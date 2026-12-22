You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one pull request branch. Report only; do not change the branch.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-337 && cd opal-review-337
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork 337-selectivity-impl
  git diff origin/dev...fork/337-selectivity-impl     # issue #337 step (b), PR 345
  git checkout fork/337-selectivity-impl
Read the diff in full: R/opal-selectivity-units.R (the conversions), R/opal-forms.R (slot registry), R/opal-setup.R, R/opal-legacy.R (adapter, opal_from_legacy() import), R/config-*.R and the verbs (parameter_values(), priors() with `slot =`), R/opal-estimates.R, dev/CONFIG-SPEC.md sections 5.9, 5.12a and 9, the tests, and vignettes/io-yft-new-interface.qmd. If R is available, run devtools::test() with NOT_CRAN=true and OPAL_SOURCE_ROOT set to the checkout, and reproduce any claim you make. Render the article if you can.

What the PR does (issue #337, spec CONFIG-SPEC 5.12a, merged earlier):
* Selectivity parameters are written by slot name and in natural units (cm or years for locations and widths, probabilities for logit slots); opal converts them to the engine's real-line values in opal_setup().
* Configurations are config_format 2; format 1 is rejected with a rebuild message.
* Priors on selectivity act on the estimation scale with no Jacobian: the centre is given in natural units, the spread on the estimation scale; normal, lognormal and logitnormal only.
* Engine values beyond what a natural unit can express are clamped (log rows -700..30, logit rows -700..15) with a message; infinite bounds stay infinite; default bounds use a 1e-12 tolerance.
* New setup checks: value, plateau, outside_grid, grid, implausible_width (estimated rows only), no_grid.
* init_from() and opal_from_legacy() convert engine values to natural units; the legacy record keeps exact values when it applies.
* opal_estimates(fit, cfg) labels selectivity estimates by slot name in natural units (cfg is explicit until the plot metadata PR merges).
* Objective identity with dev: bit for bit where the legacy record applies, otherwise within 1e-13 relative.

Intended design decisions (made by the project lead; do not report them as bugs, but do report code that does not implement them): the list above, plus:
* sharing a label across selectivity rows of different slot kinds or grids is a setup_share_conflict error;
* opal_from_legacy() refuses a len_mid that is not the uniform settings grid;
* opal_estimates() errors (opal_estimates_config) on a configuration that is not the fit's;
* the opal_obj metadata, opal_compare() relabelling and summary.opal_obj() slot names wait for the plot metadata PR.

Already found and fixed by two earlier review rounds (do not repeat): share labels across slot kinds; duplicate opal_estimates() rows; opal_estimates() accepting another configuration (now also checks age classes); legacy len_mid off the settings grid; logit bounds outside [0, 1] silently infinite; clamped sentinels with off-centre priors; tolerance and surviving mutants in the tests; a 91 s identity test (io_yft and opal_baseline moved to the extended tier); setup_selectivity_no_grid issued once per version instead of once per quantity; the estimates width guard for fixed slots; thirteen nits; four CONFIG-SPEC section 9 rows.

The branch head is 54a3d39 (PR 345).

Review areas (examples, not a checklist):
1. Bugs: every form and slot on non-uniform length grids, ages with dt < 1, year_start_month other than 1, mirrored and mapped-off rows, phases, shared rows of the same kind, priors on every slot type, random effects, objects read from disk, opal_from_fit(), init_from() of fits made before this PR, the sandbox-style legacy lists.
2. Numbers: do natural values printed by print/summary/opal_estimates and the article match the engine values? Round trips natural -> engine -> natural.
3. Consistency: roxygen, CONFIG-SPEC rows and messages against the code; NEWS text.
4. Tests: each test fails with its code change reverted; no slow tests in the default tier.
5. Forward compatibility (design questions, never blocking): time-varying selectivity through versions, partitions, stage 1b's engine.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions. Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
