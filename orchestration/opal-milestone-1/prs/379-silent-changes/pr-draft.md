# Say when opal changes a model (#379)

Closes #379.

## What changes

opal now says when it changes a model, or leaves part of one behind. A model that is set up correctly gives the same results.

| # | Before | Now |
| --- | --- | --- |
| 1 | `init_from()` dropped the fit's values that the configuration has no rows for | a message (`init_from_no_rows`) names them, with the `initial_state()` or `weights()` call that adds their rows and changes nothing else, or the rows to add. From a bare parameter list, composition dispersion is named without a call: a list does not say whether the model was Dirichlet(-multinomial). Only fleets whose compositions are used are named, and no call is printed that would leave a component with two distributions |
| 2 | deviations fixed at 0 kept a bias adjustment of 1 | `initial_state()`, `recruitment()` and `parameter_values()` write 0; one that is freed again, or then given another value, gets 1 back (`verb_bias_adjustment`); a configuration without recruitment adjustment rows gets them when deviations are fixed at 0; `init_from()` says when deviations that are 0 in the fitted object and held at 0 in `cfg` keep another adjustment than the fit's, and changes nothing (`init_from_bias_kept`); `opal_setup()` says when fixed zeros keep an adjustment and how large the effect is (`setup_bias_adjustment_fixed`), and changes nothing |
| 3 | `parameter_values(init = )` left a default prior on the old start | the default prior moves with the new start (`verb_prior_moved`, with the `priors()` call that restores it); any other prior stays |
| 4 | the bundled baseline map and bounds were silently not used for another parameter layout | a message (`obj_bundled_map_unused`) names the differences and the number of selectivity values estimated |
| 5 | the article called a bias adjustment of all ones "no adjustment" | it is the full adjustment |

The CONFIG-SPEC sentences the milestone audit found outdated are corrected too.

### Choices to check

* **Freeing a deviation**, or giving a value to one fixed at 0, turns an adjustment of 0 into 1; any other value (a ramp) is kept. Fixing at 0 writes 0, so a ramp value does not survive fixing and freeing.
* **A fit's value and its adjustment belong together.** From a fitted `opal_obj`, every fixed deviation that is not 0 after `init_from()`, or changed in it, takes the fit's adjustment, whatever the configuration had; one that was 0 and stays 0 keeps its own, so a configuration given its own fit does not change. A bare parameter list has no adjustment: a fixed deviation going from 0 to a value gets 1 where it had 0, one going to 0 gets 0, all others stay.
* **Added rows.** Fixing recruitment deviations at 0 in a configuration without adjustment rows adds them, all 1, and sets 0 for the deviations named by the call only; `opal_setup()` reports the others. Initial ages get none (absent is 0).
* **Not taken from the fit:** the adjustment of estimated deviations (#373). `?init_from` says how to set it.
* **Priors do not move with `init_from()`**: they add no difference from the fit's objective only if the configuration has the fit's priors.
* **Limit:** no column records who wrote a prior. A default prior is recognised by what it says (type, centre on the old start, SD, weight 1), so a prior set with `priors()` that is identical to it moves too.

### What prints something new

* The `parameter_values()` example: the catchability prior moves, and fixing and freeing recruitment deviations changes their adjustment.
* `dev/vignettes/io-yft-matches-0.2.0.qmd` raises `init_from_no_rows` for the composition dispersion of a multinomial fit given as a parameter list (now worded as above, without a call); the article hides messages.
* The rendered output of the two articles that use these verbs differs from `dev` only in the corrected sentence.

No results change for imported 0.2.0 models or the bundled models: neither `opal_from_legacy()` nor `opal_setup()` writes an adjustment or a prior.

## Tests

* New tests in `tests/testthat/test-silent-changes*.R` and `test-spec-379-*.R`; each file runs in under 60 s. Some of them build the bundled WCPO bigeye model (`skip_on_cran()`, one or two builds a file); the other layouts test the message function directly. `_test-times.csv` is to be refreshed from the CI artifact.
* One existing assertion changed, as point 2 asks: `test-opal-verbs.R`, "initial_state(deviations = ) and timing(index, steps = ) equal the direct edit (S4)" expected an adjustment of 1 on deviations fixed at 0, and now expects 0.
* The commands printed by the `init_bias_adj_default` message used `initial_state(deviations = TRUE)` to get rows at 1; they now set 1 themselves (its test is unchanged).

## NEWS

```
## Changes

- opal says when it changes a model (#379). `init_from()` names the values of a
  fit that the configuration has no rows for, and gives the fixed deviations it
  fills the bias adjustment of a fitted object, or says where the
  configuration keeps another one on deviations of 0. `initial_state()`,
  `recruitment()` and `parameter_values()` give deviations fixed at 0 a bias
  adjustment of 0 (before: 1, which lowered initial numbers or recruitment by
  `exp(-sigma_R^2 / 2)`), and `opal_setup()` says when such deviations keep
  one. A deviation fixed at 0 that is then given a value gets 1 again, and a
  configuration without recruitment adjustment rows gets them when deviations
  are fixed at 0. A default prior now moves with a new `init` given to
  `parameter_values()`. `opal_obj()` with `model = "baseline"` says when the
  bundled map and bounds do not fit the parameters. Configurations built with
  `initial_state(deviations = )` or with fixed recruitment deviations give
  other numbers than before; imported 0.2.0 models do not.
```

## Numerical impact

- [ ] No change to model output
- [x] Changes model output: configurations with initial or recruitment deviations fixed at 0 by a verb (adjustment 0 instead of 1), and those where a new `init` moves a default prior. Bundled models, imported 0.2.0 models and stored fits give the same numbers.

## Checklist

- [x] `devtools::check()` passes locally (as `R CMD check`: 0 errors, 0 warnings, 2 older NOTEs)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (one assertion, above)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2FMdn9rHPAjquNFFUo
