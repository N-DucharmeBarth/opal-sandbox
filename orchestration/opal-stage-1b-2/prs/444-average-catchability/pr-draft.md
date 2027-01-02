# With random effects opal averages over uncentred catchability (#444)

## What this changes

A model with random effects, such as random recruitment deviations, is fitted by averaging over the values that these can have. Until now catchability q stayed outside that average, and then the two units of q (`catchability_unit`, #302) gave different estimates. The new setting `average_catchability` averages over q too:

| `average_catchability` | `"uncentred"` q | `"centred"` q |
| --- | --- | --- |
| `"auto"`, in both presets | averaged over | as before |
| `"yes"` | averaged over | averaged over |
| `"no"` | as before | as before |

By decision of 2026-12-31: on by default for an uncentred q, with a setting to switch it off; both units stay options. **Centred models and all models without random effects do not change**, and the centred unit is still the default of both presets. So only a model with `catchability_unit = "uncentred"` and random effects changes, and that unit is not in any release yet.

Without a prior on q, averaging gives one fit in both units. On Opakapaka (2 indices, random recruitment, new engine):

| | B0 | SE of B0 | Time of the fit | One gradient | Memory |
| --- | --- | --- | --- | --- | --- |
| centred, as before | 4756.77 | 324.44 | 60 s | 0.50 s | 711 MB |
| uncentred, `"no"` | 4754.44 | 324.23 | 46 s | 0.50 s | 710 MB |
| uncentred, averaged | 4756.89 | 324.45 | 48 s | 0.51 s | 732 MB |
| centred, averaged | 4756.89 | 324.45 | 44 s | 0.44 s | 735 MB |

Simulations with a small model of 25 years (200 seeds, 180 usable data sets each; errors of log B0 over the data sets in which every form has an estimate; time is the median of one fit):

| Data | Form | RMSE | Median absolute error | No estimate | Time |
| --- | --- | --- | --- | --- | --- |
| index of all years (179) | centred | 0.317 | 0.118 | 1 | 0.36 s |
| | uncentred, `"no"` | 0.326 | 0.118 | 1 | 0.41 s |
| | averaged | 0.316 | 0.118 | 1 | 0.36 s |
| index of the last 15 years (148) | centred | 0.360 | 0.080 | 24 | 0.33 s |
| | uncentred, `"no"` | 0.518 | 0.115 | 31 | 0.37 s |
| | averaged | 0.360 | 0.079 | 24 | 0.32 s |
| two indices, years 1-12 and 13-25 (178) | centred | 0.384 | 0.116 | 2 | 0.35 s |
| | uncentred, `"no"` | 0.426 | 0.126 | 2 | 0.36 s |
| | averaged | 0.383 | 0.116 | 2 | 0.29 s |
| all years, `sigma_r` estimated (174) | centred | 0.328 | 0.126 | 2 | 0.36 s |
| | uncentred, `"no"` | 0.319 | 0.118 | 6 | 0.40 s |
| | averaged | 0.328 | 0.126 | 2 | 0.34 s |

Averaging over a centred q gives the B0 of "averaged" to 2e-5 in every data set. **With `sigma_r` estimated too, averaging is not better:** the errors of `"no"` are slightly smaller there, though it more often has no estimate at all.

**What happens in a model that averages**

* q is still estimated and shown with its standard error (`opal_estimates()`, `opal_catchability()`), and a prior on it counts.
* A fixed q stays fixed. A q of several indices, or with a `share` label, is averaged over once; each block or season has its own.
* Bounds on q have no effect in the fit. The default ones are left out silently; for bounds of the user `opal_setup()` says so and gives two ways out, a prior (with the call for each q, also where the default prior is too wide to hold it) or `"no"`.
* A q that no observation and no prior says anything about is held at its start, with a message. A phase that only this q had goes.
* With phases, q is an ordinary parameter in the phases before the last, and the last phase starts from there.
* `opal_profile()` over q stops and says how to get one. `opal_compare()` says that the objectives with and without averaging do not compare, and names the setting among the rules that differ.
* `opal_mcmc()` samples q with everything else, as before and within its bounds: the posterior does not depend on the setting. If the fitted q is on or outside its bounds, the chains start just inside, with a message. Only `opal_mcmc(laplace = TRUE)` averages, as the fit does.
* `simulate()` keeps q. One that the user made random is drawn from its prior, before the deviations (#361).
* `opal_data_weights()` takes the terms at the fitted value of an averaged q, as of other random effects (#312). All of this also holds with another likelihood for each fleet (#300).
* `opal_osa()` (#312) treats an averaged q like a random one. In the exact residuals the first observation of a q without a prior of the user has none ("informs catchability"); the others agree with those of a q that is not averaged.
* `random = TRUE` on all rows of q still works and wins over the setting: q is then a random effect like the recruitment deviations. The help says when to use which.

### What could go wrong

* **A model that relied on bounds of q in the fit.** They have no effect there when opal averages. Only bounds that are not the default ones are reported. opal knows the default ones as at a change of the unit: by their ratio, and by the start, the prior or the rule that gave the start. After `init_from()` without a prior on q it can take default bounds for yours, so the message says that those need nothing.
* **Objectives of fits with and without averaging** differ by more than the fit. `opal_compare()` warns; a comparison by hand does not.
* **Fit and joint MCMC can disagree on q**, when the bounds leave out the fitted value: the posterior is cut there and the fit is not. `opal_mcmc()` says so.
* **Only q left to estimate outside the random effects:** `opal_fit()` stops and names `"no"`.

### Also fixed: phased refits from a given start

`opal_fit(fit, start = )` and `opal_multistart()` on a fitted object with phases held the random effects at the values of the old fit in the phases before the last, not at the starting values of the object, as a fit without phases does. So the same start gave another path from a fitted object than from a new one. This is older than this branch: in models with centred catchability, and no averaging, the recruitment deviations were held at those of the old fit too. It is fixed for the new engine, with and without averaging; the 0.2.0 engine stays as it is, and a refit without `start` still goes on from the fit.

### Also fixed: a shared catchability in `init_from()`

Where the fit and `cfg` have different units of catchability, `init_from()` converted each version with its own centre. Versions with one `share` label in `cfg` so got different starts for one value (found in the review of #449). They now get one: the mean of the converted values over their observations, on the log scale, as a change of the unit gives it. This also holds where the fit had a value for each index, and for a bare parameter list. The message says so.

### Proposed, for the project lead

1. The name and the values of the setting.
2. A stored configuration without the setting does not average. One in the older format 2 gets `"auto"`, which does nothing in its unit.
3. `random = TRUE` in the table wins over the setting.
4. Bounds are not used in any phase of the fit, but they are in joint sampling. An uninformed q is held.
5. `simulate()` keeps an averaged q, also when it has a prior.

This pull request changes no vignette.

### NEWS entry

```
- New setting `average_catchability`. In a model with random effects opal now
  averages over an uncentred catchability (`catchability_unit = "uncentred"`)
  together with the random effects, so that without a prior on catchability
  B0 and its standard error are the same in both units. Bounds on catchability
  have no effect on the fit then, but still hold in `opal_mcmc()`.
  `setting(cfg, "average_catchability", "no")` switches it off, and `"yes"` also
  averages over a centred catchability. Centred models and models without random
  effects do not change (#444).
- New engine: a refit in phases from a given start (`opal_fit(fit, start = )`,
  `opal_multistart()`) holds the random effects at the starting values of the
  object in the phases before the last, not at those of the earlier fit (#444).
- `init_from()` between the units of catchability gives versions that share one
  value in the configuration one start: the mean of the converted values over
  their observations, on the log scale (#444).
```

## Numerical impact

- [ ] No change to model output
- [x] Changes model output (described above): models with random effects and `catchability_unit = "uncentred"`, and the path of phased refits from a given start on the new engine

On Opakapaka, `io_yft`, `opal_baseline` and `wcpo_bet`, on both engines and under both presets, the objective, its gradient, all results and all messages are identical to the base to the last bit. So are the objective and gradient of Opakapaka with random recruitment and centred q, and without random effects and uncentred q.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes and manual, tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (stored configurations do not average)
- [x] Roxygen documentation regenerated if signatures changed (no signature changed; help of `opal_config()`, `setting()`, `opal_fit()`, `opal_mcmc()`, `opal_phases()` and `opal_rtmb()`)

## Tests

Whole suite with `NOT_CRAN=true`: 59,837 checks in 243 files, 0 failures, 45 skipped (`test-mcmc-processes-v7.R` with this version installed, which it needs). Extended tests of 12 files: 5,390 checks, 0 failures, 9 skipped (they need opal 0.2.1's own library, which is not installed here).

`test-average-catchability.R` and the same with `-phases`, `-uses` and `-fleets` are new. The first compares the fit with the same integral of a small model written by hand in plain R, and the two units with each other. The advice in the messages is taken from their text and run. `test-catchability-unit.R` has a new test of `init_from()` with a shared value, in both directions, and `test-osa-v7.R` one of the residuals with and without averaging. Of 94 mistakes made on purpose all are noticed; four were not at first, and the tests were extended for them. They were made while the branch was written and merged with #361, and not again on the final head.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2H9fW7NCa9JeDH1MGu
