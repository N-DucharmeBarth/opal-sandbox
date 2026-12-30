# #348: fit outputs by name and in table units (brief, 2026-12-22)

Base: `upstream/dev` at b2fa93c0 or later (372, 374, 375 and 376 are in; #369 and #297 are open and touch nearby files: rebase when they merge). Fork branch `348-fit-outputs-by-name`; notes, `pr-draft.md` and `test-reconciliation.md` in this folder on sandbox branch `claude/opal-milestone-1-348`.

## Read first
`CLAUDE.md`; `opal-patches/ORCHESTRATION.md` ("Current rules" and the worker prompt); the issue (`../../issue-draft-32-fit-outputs-by-name.md`) and its comment (`../../posting-2026-12-22/comment-348.md`); opal's `dev/DESIGN.md` sections 2 and 5-7; `dev/CONFIG-SPEC.md` section 5.12a.

## Scope
1. **Names in diagnostics** for models built from a configuration: bounds and `opal_check()`, OSA tables and plots, `plot_composition()`, `opal_catchability()`. Legacy objects keep their output.
2. **`opal_estimates()` for every estimated row of `parameters`**, in table units, with delta-method SE, origin and at-bound flag.
3. **Names of age-based selectivity** (user, 2026-12-22): `a50` and `a95_minus_a50`, lowercase, in `summary(cfg)`, `opal_estimates()`, `summary(fit)`, `opal_compare()`, messages, derived quantities and help. Input accepts them for `selectivity_age` and still accepts `l50` and `l95_minus_l50`.

Names and tables only: no objective, gradient, stored value or contract changes. CONFIG-SPEC 5.12a is updated in this PR.

## Look out for
* **Where it meets merged work**: 372 changed `opal-residuals.R`, `opal-lifecycle.R` and the OSA include flag; 374 changed `opal-lifecycle.R` and the bias adjustment table; 376 changed CONFIG-SPEC. Start from the merged code, not from the issue's description of it.
* **Entry paths**: new configuration, `opal_from_legacy()`, `opal_read()` of a stored fit, `opal_from_fit()`, `init_from()`; the bundled models.
* **SE in table units**: state for each transformed row that it is a delta-method SE. A shared or mirrored row appears once per estimate or says that it is shared; a fixed row is not shown as estimated. A bias-adjusted deviation is reported as the deviation, not as recruitment.
* **Random effects**: deviations integrated out are predictions, not estimates. Say in the design message how the table labels them and which SE they get.
* **Repeated names**: several fleets, seasons, sexes or selectivity versions must give labels that are unique, and selection by name (`fishery = "F1"`) must stop on an unknown name.
* **Calendar years** with sub-annual steps: show year and season, not only the year.
* **Memory**: the fit record stays small (CI limit +10%). Compute labels on demand where possible.
* The new engine (#296, #297) will read the same tables: no label may depend on an engine position.

## Procedure
* Sonnet worker and a separate Sonnet test author, who writes tests from the issue, the comment and CONFIG-SPEC only.
* One early design message to the orchestrator: columns of the wider `opal_estimates()`, label format, treatment of random effects. Go on with the stated defaults unless told otherwise.
* Tests that fail on `dev` for each change, on io_yft (configured) and one legacy model.
* Before "ready": full suite, `R CMD check`, memory benchmark cases, extended tests for what changed; re-render the user articles that print these outputs and look at them.
* Then one Opus review (v2 prompt), then Gemini by the user (`gemini-review-prompt.md` here); the same reviewer checks the fixes to both.
* NEWS entry in `pr-draft.md` only. Credit borrowed work. "Closes #348".

#320 starts when this PR is merged.
