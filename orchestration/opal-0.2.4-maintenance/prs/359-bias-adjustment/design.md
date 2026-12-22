# PR C design: #359 (0.2.x part) and #368

Base `upstream/dev` b69f483b. No objective, gradient or stored value changes unless `opal_bias_adjust()` is called.

## Exports (new file `R/bias-adjustment.R`)

```r
methot_taylor_ramp(fit)
opal_bias_adjust(fit, form = c("values", "ramp"), max_refits = 5L, tolerance = 1e-3, ...)
```

`fit` is a fitted `opal_obj`. `...` goes to `opal_fit()` for the refit (`control`, `n_passes`, `newton_steps`, `check`, `check_args`, `verbose`). `start` is not allowed.

### `methot_taylor_ramp()` returns a list
| element | content |
| --- | --- |
| `b_y` | length `length(rdev_y)` (steps): `clip(1 - se_y^2 / sigma_r^2, 0, 1)`; 0 for a deviation the map fixes |
| `se_y` | SE of each recruitment deviation from the inverse Hessian; `NA` for a fixed one |
| `b_a`, `se_a` | the same for `init_rdev_a`; `NULL` without that parameter |
| `sigma_r` | the fit's sigma_R (fitted value if estimated) |
| `ramp` | `list(bias_years = <4 numbers, in model steps>, max_bias_adj = <1 number>)`, the arguments of `get_bias_adj_vector()` |
| `ramp_y` | the ramp at each step; 0 for a fixed deviation |
| `rmse` | root mean square of `ramp_y - b_y` over the estimated steps |

* SE: diagonal of the inverse of `obj$he()` at the optimum, without the parameters strictly active at a bound (`opal_check()`'s rule, shared code). `.opal_hessian_pd()` decides positive definiteness. A deviation at a bound has SE `NA` and b = 0, listed in `at_bound` (per block), with a `note`.
* The fit's KKT gradient must pass `opal_check()`'s tolerance, else `bias_adjust_not_converged` (both exports).
* Ramp: least squares on the estimated steps. Breakpoints ordered, in model steps (they may lie outside 1..n). `max_bias_adj` in [0, 1]. Deterministic multistart, no random numbers.
* Map levels shared by several steps get the SE of the shared parameter in the same formula. The help page says the formula is then not exact (the prior counts every copy).

### `opal_bias_adjust()`
1. Compute as above.
2. Set `data$bias_adj_y` to `b_y` (`"values"`, default) or `ramp_y` (`"ramp"`).
3. If any initial deviation is estimated, set `data$init_bias_adj_a` to `b_a` (both forms; the ramp is over steps and is not extrapolated to the initial ages). Otherwise leave it as it is.
4. Refit from the last optimum, with the same parameters, map, bounds and control, until `max_change <= tolerance` or `max_refits` is reached. `max_refits = 1` is the single refit. Short of the tolerance with `max_refits > 1` is a message (`opal_bias_adjust_tolerance`). The default of `max_refits` (1 or 5) is the user's to decide.

Returns a new fitted `opal_obj`. Old posterior draws and derived results are dropped. The calendar/fleet record of a configured object is kept. `parameters`, `map`, `bounds` and their origins are unchanged.

Provenance: `x$fit$diagnostics$bias_adjustment` = `list(form, sigma_r, bias_adj_y, init_bias_adj_a, se_y, se_a, ramp, rmse, previous = list(bias_adj_y, init_bias_adj_a), first = list(par, objective, B0), at_bound, n_refits, max_change, tolerance_met)`. `max_change` is the largest difference between the values the same `form` takes from the last refit and those it used, over steps and adjusted initial ages (NA if that refit has no valid SEs).

## Conditions
| class (`opal_<id>`) | kind | raised in | when |
| --- | --- | --- | --- |
| `bias_adjust_argument` | error | both exports | not a fitted `opal_obj`; `start` in `...` |
| `bias_adjust_random` | error | both exports | the fit has estimated random effects (any) |
| `bias_adjust_no_deviations` | error | both exports | no estimated recruitment or initial deviation |
| `bias_adjust_not_converged` | error | both exports | KKT gradient above the tolerance |
| `bias_adjust_tolerance` | message | `opal_bias_adjust()` | not settled after `max_refits > 1` |
| `bias_adjust_hessian` | error | both exports | Hessian not positive definite |
| `fn_option` | error | `opal_bias_adjust()` | unknown `form` |
| `setup_bias_adjustment` | message | `opal_setup()`, diagnostics phase, once | an estimated, penalised (not random) deviation has b = 1: B0 overstated; names `opal_bias_adjust()` |
| `bias_adjust_below_one` | warning | start of `opal_fit()`, `opal_multistart()`, `opal_mcmc()`, once per call | an estimated deviation that is integrated (in `random`) or sampled (any estimated one, in `opal_mcmc()`) has b < 1; says how to set it |
| `composition_no_catch` | warning | `opal_setup()` diagnostics phase; start of `opal_fit()`/`opal_multistart()` from a data list | see #368 below |

### `bias_adjust_below_one`
* b of an absent `bias_adj_y` is 1; of an absent `init_bias_adj_a` it is 0, so estimated or sampled initial deviations without the vector warn (user decision).
* Fixed (mapped) deviations do not count.
* If it covers initial deviations, the `opal_init_bias_adj_default` message of `opal_check()` (PR A) is muffled in that `opal_fit()`/`opal_mcmc()` call. It works whether PR A is merged or not.
* `opal_mcmc()` samples from `x$data`, so a ramp set for a penalised fit is reused (confirmed). It warns.
* `opal_multistart()` warns once and muffles the per-start copies (not listed in `table$warning`). `opal_fit()` from a data list, configured or not, warns alike.

### #368: `composition_no_catch`
* A sample is counted if the engine uses it: `lf_switch`/`wf_switch` > 0, the fleet not removed, n > 0 (integer n > 0 for Dirichlet-multinomial), composition lambda > 0.
* "No catch" is the engine's rule: the fleet's total `catch_obs_ysf` is > 0 (else the engine predicts from numbers and selectivity: no warning), and no cell `catch_obs_ysf[step, , fleet]` is > 0, or the step is before `first_yr_catch`.
* One warning for length and weight together: fleets, number of samples of how many, first steps. From `opal_setup()`: fleet ids and `step n (model year y, step k of m)`. From a data list: `fleet i`, `step n`.
* From a data list means `x$configuration$setup` is NULL (not built by `opal_obj(opal_setup())`, or `data` replaced since). The legacy `opal_fit(data, obj, opt)` constructor does not fit, so no warning. `opal_mcmc()` does not warn.
* New check goes in the diagnostics phase of `opal_setup()`, away from PR #354's list entry.

## Cases
| case | behaviour |
| --- | --- |
| fixed deviations | b = 0; left out of the ramp fit; not counted by the warning or message; all fixed (and no initial ones) is `bias_adjust_no_deviations` |
| multistart | warnings once per call; `opal_bias_adjust()` takes `multistart$fit` like any fit |
| phases | the refit starts at the first optimum and is not phased; `x$phases` is kept on the object |
| fit from a data list | works the same; calendar-free step numbers |
| configured fit | works the same; `opal_setup()` gives the penalised message |
| sigma_R estimated in the penalised fit | used as fitted; the help page says it is unreliable there |

## Edits outside the new file
`R/opal-setup.R` (two list entries), `R/opal-fit.R` (one call), `R/opal-mcmc.R` (one call), `R/opal-multistart.R` (one call and a muffle), `dev/CONFIG-SPEC.md` (rows), `_pkgdown.yml`.

## Open questions
Ruled in `design-accepted.md`. Open: the default of `max_refits` (user).
