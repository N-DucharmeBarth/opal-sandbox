Verb gaps and setup defects from the IO yellowfin review (#336)

Closes #336.

## What this does

Two verb gaps and four setup defects found by rewriting the IO yellowfin article the way a new user would (#248).

* `weights()`: `lambda`, `var_adjust` and `n_cap` take one value per target: one value, a vector the length of `target`, or a vector named by fleet (named values apply to those fleets only). The configuration is `identical()` to the per-target loop. Unknown names and wrong lengths stop with a message listing the targets or both sizes.
* `vary()`: `by_mirror()` takes several targets (`identical()` to repeated calls).
* `init_from()` stops with a `legacy_shape` error naming both sizes when an element of the parameter list does not match the configuration (before, 20 rows of `par_sel` against 17 fleets wrote scrambled selectivity values silently).
* A fleet with `use = FALSE` no longer has to match the fitted fleets' `add_to_comp`, `n_cap` and `tails`. `opal_setup()` already compared only fitted rows; the adapter did not, and named a fitted fleet.
* The dispersion row (`length_comp_theta`, `weight_comp_theta`) of a fleet whose compositions are all `use = FALSE` is not estimated: `opal_setup()` maps it off and says so (`setup_dispersion_unused`). The `parameters` table is unchanged, so `use = TRUE` needs no restore (DESIGN principle 1).
* `initial_state(initial_f = )` sets up: a fleet with no catch rows needs no `initial_f` row (the adapter fills the engine's fixed default); a fleet with catch and no row is still reported.

CONFIG-SPEC: `weights()` and `vary()` rows, `setup_dispersion_unused` (9.4) and `legacy_shape` (error table).

## Tests

`tests/testthat/test-verb-gaps.R`: small fixtures, about 11 s including package load. Each defect test fails on `dev` 2aecdde. The initial-F test builds the objective and checks `fn` and `gr` are finite at the start on a model with an index fleet.

## NEWS

```
* `weights()` takes one value per target for `lambda`, `var_adjust` and `n_cap`: a vector the length of `target`, or named by fleet (without `target`, several values must be named). `vary(by_mirror())` takes several targets (#336).
* `init_from()` stops with a `legacy_shape` error, naming both sizes, when an element of a parameter list does not match the configuration; before, mismatched `par_sel` values were written silently (#336).
* `opal_setup()` compares `add_to_comp`, `n_cap` and `tails` only across fleets with `use = TRUE`, and does not estimate the dispersion parameter of a fleet whose compositions are all `use = FALSE` (message `setup_dispersion_unused`). `initial_state(initial_f = )` no longer needs a row for a fleet with no catch rows (#336).
```

Not in this PR: the IO yellowfin article update (PR 332) and #337.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
