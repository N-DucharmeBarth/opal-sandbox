Closes #379.

## What changes

opal now says when it changes a model, or leaves part of one behind. A model that is set up correctly gives the same results.

| # | Before | Now |
| --- | --- | --- |
| 1 | `init_from()` dropped the fit's values that the configuration has no rows for | a message (`init_from_no_rows`) names them, with the `initial_state()` or `weights()` call that adds their rows and changes nothing else, or the rows to add |
| 2 | deviations fixed at 0 kept a bias adjustment of 1 | `initial_state()`, `recruitment()` and `parameter_values()` write 0; `parameter_values(estimate = TRUE)` gives a freed one 1 again (`verb_bias_adjustment`); `opal_setup()` says when fixed zeros keep an adjustment and how large the effect is (`setup_bias_adjustment_fixed`), and changes nothing |
| 3 | `parameter_values(init = )` left a default prior on the old start | the default prior moves with the new start (`verb_prior_moved`, with the `priors()` call that restores it); any other prior stays |
| 4 | the bundled baseline map and bounds were silently not used for another parameter layout | a message (`obj_bundled_map_unused`) names the differences and the number of selectivity values estimated |
| 5 | the article called a bias adjustment of all ones "no adjustment" | it is the full adjustment |

The CONFIG-SPEC sentences the milestone audit found outdated are corrected too.

### Choices to check

* **Freeing a deviation** sets an adjustment of 0 back to 1; any other value (a ramp) is kept. Fixing at 0 writes 0, so a ramp value does not survive fixing and freeing.
* **A fit's value and its adjustment belong together.** When `init_from()` puts a value other than 0 into a fixed deviation whose adjustment is 0, it takes the adjustment from the fit (its vector, else 1 for recruitment and 0 for initial ages).
* **Priors do not move with `init_from()`**, so the rebuilt model has the fit's objective.
* **Limit:** no column records who wrote a prior. A default prior is recognised by what it says (type, centre on the old start, SD, weight 1), so a prior set with `priors()` that is identical to it moves too.

### What prints something new

* The `parameter_values()` example: the catchability prior moves, and fixing and freeing recruitment deviations changes their adjustment.
* `dev/vignettes/io-yft-matches-0.2.0.qmd` raises `init_from_no_rows` for the composition dispersion of a multinomial fit given as a parameter list; the article hides messages.
* The rendered output of the two articles that use these verbs differs from `dev` only in the corrected sentence.

No results change for imported 0.2.0 models or the bundled models: neither `opal_from_legacy()` nor `opal_setup()` writes an adjustment or a prior.

## Tests

* New tests in `tests/testthat/test-silent-changes.R`.
* One existing assertion changed, as point 2 asks: `test-opal-verbs.R`, "initial_state(deviations = ) and timing(index, steps = ) equal the direct edit (S4)" expected an adjustment of 1 on deviations fixed at 0, and now expects 0.
* The commands printed by the `init_bias_adj_default` message used `initial_state(deviations = TRUE)` to get rows at 1; they now set 1 themselves (its test is unchanged).

## NEWS

```
## Changes

- opal says when it changes a model (#379). `init_from()` names the values of a
  fit that the configuration has no rows for, and takes the fit's bias
  adjustment with a value it puts into a fixed deviation. `initial_state()`,
  `recruitment()` and `parameter_values()` give deviations fixed at 0 a bias
  adjustment of 0 (before: 1, which lowered initial numbers or recruitment by
  `exp(-sigma_R^2 / 2)`), and `opal_setup()` says when such deviations keep
  one. A default prior now moves with a new `init` given to
  `parameter_values()`. `opal_obj()` with `model = "baseline"` says when the
  bundled map and bounds do not fit the parameters. Configurations built with
  `initial_state(deviations = )` or with fixed recruitment deviations give
  other numbers than before; imported 0.2.0 models do not.
```

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2FMdn9rHPAjquNFFUo
