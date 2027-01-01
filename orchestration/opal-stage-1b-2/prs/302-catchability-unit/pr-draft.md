# New setting `catchability_unit`: catchability relative to the stock itself (#302)

## What this changes

opal 0.2.0 divides the predictions of an index by their mean before it multiplies them by the catchability q. Such a "centred" q says how the index compares with its own mean prediction, not with the stock. The new setting `catchability_unit` offers both:

* `"centred"`: the rule of 0.2.0. **Both presets have it for now, so this pull request changes no result, with one exception:** `form()` on a catchability that `vary()` has split by blocks or seasons gives other starts, and with the default prior other fits (see "Numerical impact").
* `"uncentred"`: the usual catchability. The predicted index is q times the vulnerable stock, in biomass for an index in weight, else in numbers. New engine only: `cfg <- setting(cfg, "catchability_unit", "uncentred")`, then `opal_setup(cfg, engine = "event_walk")`.

With one estimated q for each index, the two give the same penalised fit apart from the prior on q and bounds that are reached. **They are different models**

* **with random effects** (Laplace), because the mean of the predictions depends on the effects that are integrated out. On Opakapaka B0 differs by 0.05% and the last depletion by 0.1 standard errors; on North Pacific swordfish by 1.3% and 0.6. In simulations of a small model the centred unit had the smaller errors of B0 (RMSE of log B0 0.304 against 0.313 with a long index, 0.327 against 0.461 with a short one), nearly those of a fit that integrates q too; a few data sets make much of the last difference, but the medians say the same. Integrating q is possible (`random` in its rows) and gives one fit in both units when q has no prior. Decided on 2026-12-31, to come in an issue of its own: opal will integrate an uncentred q by default in models with random effects, with a setting to switch it off. MCMC without a prior on q gives one posterior in both;
* when q is fixed, or shared by several indices: only the uncentred one then ties an index to the size of the stock.

**Hyperstability** (decided on 2026-12-31). Under `"uncentred"` the exponent acts on the stock relative to the unfished one, so q is the index per tonne (or per 1000 fish) when the stock is unfished. Before, q took up the exponent, and its prior and bounds pulled an estimated one. The condition of the decision, that the estimated results do not change, holds: with one estimated q for each index and no prior on it, stock, exponent and predictions are the same as centred and as relative to the average stock.

| Exponent estimated for every index | Largest difference in stock, exponent and predictions | Objective |
| --- | --- | --- |
| `io_yft` (4 indices), from the model's own start | 1e-14 | 4e-12 |
| Opakapaka (2), North Pacific swordfish (7), from the same estimates | 1e-14 | 1e-12 |
| Small model, also with blocks of selectivity (test) | 1e-6 | 1e-9 |

With an exponent of 1 the objective and gradient are the same to the last bit (test).

Where the choice does matter: a fixed q, or one shared by several indices, with an exponent other than 1.

**Start values.** The uncentred q starts at the level of its index over the unfished vulnerable stock at the starting values, calculated by the new engine, with bounds of 0.001 to 1000 times that (the centred one has 10: too near for a stock that is down to a few percent of its unfished size, whose q is that much above the start). It is a number in `cfg$parameters`, like the start of B0. If B0, growth or selectivity is changed later, it stays; `opal_setup()` says when it is far off and gives the call that calculates it again. On the bundled models the fitted q is 1.3 to 4.4 times this start. The issue asked for a factor of 3; `wcpo_bet` misses it, because its stock is far below the unfished one, for which the start stands.

**Changing the unit.** `setting()` converts the rows: start, bounds and the centre of the prior, in both directions, with a message that shows old and new values. A value that you or a fit gave is converted so that the predictions at the starting values stay the same. A fixed q is refused, because the size of the stock at the starting values would decide it. A shared q is converted at the mean of its indices, and the message says that the model changes; one for an index in weight and one in numbers is an error. Default bounds and a default prior become those of the new unit.

**Prior.** The default prior on the uncentred q is lognormal with an SD of 5 (1.5 for the centred one), because it is also a prior on the size of the stock and every index adds one.

**Older configurations.** The tables are now in format 3. `opal_setup()` reads a configuration of format 2 as `"centred"`, with a message; its model does not change.

**Other functions.** `form()` starts the q of a block or season from its own years, no longer from the whole series, in both units and for both engines. `opal_catchability()` now works on fits of the new engine and gives both values of q in either unit. `init_from()` converts q between units, also that of a parameter list and of a 0.2.0 fit with hyperstability. `opal_estimates()` gives the uncentred q a unit ("per t", "per 1000s"). `opal_compare()` names the unit as a difference between models and does not compare the two q.

### What could go wrong

* **The unit edited in `cfg$settings` by hand.** The rows are then not converted, and a centred q is read as an uncentred one. `opal_setup()` says so, because the start is then far from the level of the index. It does not for a fixed q.
* **A start that is out of date.** After a change of B0 by a factor of 10 or more `opal_setup()` gives a message. Below that the start is only a little worse.
* **The prior on q with data that say little about stock size.** See the numbers below: SD 5 stays harmless there, SD 1.5 would not have been.
* **A search that ends at a worse optimum.** The model is the same in both units, not every search. With an exponent of 1 the four bundled models reach the same optimum from the default start, also with `opal_multistart()` (not run for `opal_baseline`). A swordfish model with many optima ends at a worse one uncentred in 47 of 62 starts; the start of q is not the cause. With estimated exponents Opakapaka and swordfish end at different optima in the two units (objective 1774.4 centred and 1719.4 uncentred; 2442.3 and 2458.5): several starts are needed in either unit.
* **A fixed uncentred q decides the size of the stock.** That is its purpose, but it is new for users of 0.2.0.

### Proposed, for the project lead

1. **A configuration of format 2 always becomes `"centred"`.** This differs from the text of the issue and of ENGINE-SPEC R41, which would have converted those of the default preset to `"uncentred"` at their starting values, and so have moved their results through the prior.
2. The start uses the unfished stock, and is a number in the table (ENGINE-SPEC R38, CONFIG-SPEC 5.12); the upper bound is 1000 times the start.
3. The default preset gets `"uncentred"` together with the new engine as the default engine, as `length_grid_tails`. It is one word (`.opal_preset_catchability_unit`).
4. A fixed q is refused, and a shared one converted with a message.

This pull request changes no vignette. The later change of default moves the article `io-yft-new-interface`, which also explains the centred q in its text.

Decided on 2026-12-31: the default prior on the uncentred q keeps its SD of 5, and hyperstability is relative to the unfished stock.

### NEWS entry

```
- New setting `catchability_unit`. `"centred"`, the present default, is the
  catchability of opal 0.2.0, relative to the mean prediction of the index.
  `"uncentred"` is the usual one: the index over the vulnerable stock. It needs
  the new engine: `opal_setup(cfg, engine = "event_walk")`. `setting()` converts
  the start, bounds and prior. `opal_catchability()` works on fits of the new
  engine. Configurations written before are read as `"centred"`, with a
  message, and give the same model. With random effects the two units are
  different models and give other estimates. With `"uncentred"`, `index_hyperstability`
  is relative to the unfished stock, so with an exponent other than 1 the
  catchability is not that of a model with the stock to a power, as in opal 0.2.0
  or Stock Synthesis (#302).
- `form(cfg, "catchability", index, "estimated")` after `vary()` by blocks or
  seasons starts each catchability from the values of its own years or seasons,
  no longer from those of the whole index. The default prior is centred on the
  start, so such a model can give other estimates, on both engines (#302).
```

## Numerical impact

- [ ] No change to model output
- [x] Changes model output (described above), in one case only:

`form()` on catchability after `vary()` by blocks or seasons. Each block now starts from the level of its own years, and the default prior is centred on that start. Before, one prior pulled all blocks to the level of the whole index, which can fit none of them. Small model, default prior, a block from 2004 on, both engines:

| Index | Starts before | Starts now | B0 before | B0 now |
| --- | --- | --- | --- | --- |
| 1.3, 1.1, 0.9, 0.3, 0.35 | 0.670, 0.670 | 1.088, 0.324 | 561.9 | 558.4 |
| 100, 90, 80, 0.1, 0.12 | 6.13, 6.13 | 89.6, 0.110 | 488.6 | 767.7 |

`vary()` alone, `opal_config()`, imports and stored configurations give what they gave. Everything else is unchanged:

On Opakapaka, `io_yft`, `opal_baseline` and `wcpo_bet`, on both engines and under both presets, the objective, its gradient, all results and all messages are identical to the base to the last bit.

The default prior was tried on five models with 1 to 7 indices (penalised fits, no MCMC). With an SD of 5 it moves B0 by at most 0.36% (0.04 standard errors), also when the starting B0 is three times too high; with 1.5 by up to 4%. With the data of a swordfish model at 3% of their weight and such a start, SD 5 moves B0 by 1.7%, while SD 1.5 takes it to three times the estimate.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes and manual, tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (no output changed; one test of the format number is now 3)
- [x] Backward compatibility considered, and any breaking change documented (format 2 is read, with a message)
- [x] Roxygen documentation regenerated if signatures changed (no signature changed; help of `setting()`, `opal_config()`, `opal_config_parameters`, `form()`, `opal_catchability()`, `opal_estimates()` and `init_from()`)

## Tests

Whole suite with `NOT_CRAN=true`: 55,511 checks in 216 files, 0 failures, 44 skipped (`test-mcmc-processes-v7.R` with this version installed, which it needs). Extended tests of the 12 files concerned: 5,402 checks, 0 failures, 9 skipped (they need opal 0.2.1's own library, which is not installed here).

`test-catchability-unit.R` compares starts, conversions, objectives and `opal_catchability()` with a small model worked out by hand in plain R. The advice in the messages is taken from their text and run. Of 104 mistakes made on purpose all are noticed; four were not at first, and the tests were extended for them.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2H9fW7NCa9JeDH1MGu
