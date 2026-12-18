# Verb gaps and setup defects from the IO yellowfin review (#336)

Closes #336.

## What this does

Two verb gaps and four setup defects found by rewriting the IO yellowfin article the way a new user would (#248).

* `weights()`: `lambda`, `var_adjust` and `n_cap` take one value per target: one value, a vector the length of `target`, or a vector named by fleet (named values apply to those fleets only). The configuration is `identical()` to the per-target loop. Unknown names and wrong lengths stop with a message listing the targets or both sizes.
* `vary()`: `by_mirror()` takes several targets (`identical()` to repeated calls).
* `init_from()` stops with one `legacy_shape` error that lists every mismatched element, naming both sizes of each, when the parameter list does not match the configuration (before, 20 rows of `par_sel` against 17 fleets wrote scrambled selectivity values silently).
* A fleet with `use = FALSE` no longer has to match the fitted fleets' `add_to_comp`, `n_cap` and `tails`. `opal_setup()` already compared only fitted rows; the adapter did not, and named a fitted fleet.
* The dispersion row (`length_comp_theta`, `weight_comp_theta`) of a fleet whose compositions are all `use = FALSE` is not estimated: `opal_setup()` maps it off and says so (`setup_dispersion_unused`). The `parameters` table is unchanged, so `use = TRUE` needs no restore (DESIGN principle 1).
* `initial_state(initial_f = )` sets up: a fleet with no positive catch in the model years needs no `initial_f` row (the adapter fills the engine's fixed default); a fleet with catch and no row is still reported.

* One setup helper, `.opal_setup_effective_estimate()`, gives the estimate flag that the phase checks, the random-hyperparameter check, `print()`, the defaults message and the adapter use; a dispersion row left out by `use = FALSE` is keyed by (target, group), and a `share` label stays estimated while any row of it is. Legacy-imported configurations follow it too (their value hash includes the set). A fleet's missing `initial_f` row is checked in `opal_setup()` (every fleet with positive catch in the calendar, all listed); `initial_state(initial_f = 0)` is allowed.
* `init_from()` checks dimensions (a reshaped `par_sel` is refused), recycles a single value to the whole element, and gives a classed error for an element of unknown or zero size.
* `weights()` with named values needs no existing rows; a new composition row takes the component's distribution and dispersion row; empty vectors and a duplicated `target` are errors.
* The IO yellowfin article (`vignettes/io-yft-new-interface.qmd`) now sets the per-fleet variance adjustments with one vector `weights()` call instead of a loop, and mirrors the two troll fisheries with one `vary()` call; its refined section goes from 53 to 52 code lines. The article had no workaround for the four defects, and the cached fit is unchanged (the refined model still has 310 free parameters).

CONFIG-SPEC: `weights()` and `vary()` rows, `setup_dispersion_unused` (9.4) and `legacy_shape` (error table).

## Tests

`tests/testthat/test-verb-gaps.R`: small fixtures, 5.4 s after package load. Each defect test fails on `dev` 64258db. The initial-F test builds the objective and checks `fn` and `gr` are finite at the start on a model with an index fleet. Reviewer's run: full suite FAIL 0, PASS 12511; R CMD check with tests, 2 pre-existing NOTEs (hidden `.renvignore`; unimported `head`/`tail`).

## NEWS

```
* `weights()` takes one value per target for `lambda`, `var_adjust` and `n_cap`: a vector the length of `target`, or named by fleet (without `target`, several values must be named). `vary(by_mirror())` takes several targets (#336).
* `init_from()` stops with a `legacy_shape` error that lists every mismatched element, naming both sizes of each, when a parameter list does not match the configuration, and a single value is now recycled to the whole element (before, `rdev_y = 5` wrote the first step only); before, mismatched `par_sel` values were written silently (#336).
* `opal_setup()` compares `add_to_comp`, `n_cap` and `tails` only across fleets with `use = TRUE`, and does not estimate the dispersion parameter of a fleet whose compositions are all `use = FALSE` (message `setup_dispersion_unused`). `initial_state(initial_f = )` no longer needs a row for a fleet with no positive catch in the model years, and accepts `initial_f = 0` (#336).
```

Not in this PR: named selectivity slots and natural units (#337).

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
