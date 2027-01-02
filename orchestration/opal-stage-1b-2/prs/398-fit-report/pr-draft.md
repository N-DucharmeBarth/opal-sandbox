# Complete parameter table and a one-page report of a fit (#398)

## What this changes

`opal_fit_summary(fit)` puts on one page what to read first after a fit. 'Opakapaka on the new engine:

```
Fit of an opal model
1949 to 2023, annual steps; 3 fleets (fleet_1, fleet_2 and fleet_3)
127 parameters estimated, 24 fixed; engine event_walk, opal 0.2.9002

Convergence
Check: passed
Largest gradient 6.2e-12; Hessian positive definite; none at a bound

Parameters that need attention
None

Objective
component            target    value  share  input n  effective n
index                index_1  -102.1  -5.6%
index                index_2    -9.6  -0.5%
length_composition   fleet_1  1643.9  89.7%    115.4        115.4
length_composition   fleet_3   179.9   9.8%     60.0         60.0
recruitment                     41.8   2.3%
initial_recruitment             12.2   0.7%
prior                           66.3   3.6%
penalty                          0.0   0.0%
Total 1832.4

Parameters
parameter                 unit    start  estimate      se     lower          upper  note
B0                                8,103     4,499     304      1.00  3,584,912,846
index_1:catchability             0.0237      1.00  0.0119   0.00100           10.0
index_2:catchability            0.00196     0.996  0.0376   0.00100           10.0
fleet_1:l50               cm       36.1      37.3   0.173      -129            224
fleet_1:l95_minus_l50     cm       3.96      2.86   0.399    0.0230         27,689
fleet_3:peak              cm       20.6      19.0   0.538      -129            224
fleet_3:descending_width  cm       6.60      6.95    1.48     0.635            696
fleet_3:end                       0.179     0.139  0.0358  0.000911          0.999
Left out: 119 deviations.

Size of the stock
  Unfished spawning output (B0)                  4,499
  Spawning output, 2024                          3,067
  Spawning output / B0, 2024                     0.682
  Spawning output / that without fishing, 2024   0.705
```

* **Parameters that need attention:** at a bound, with a large gradient, without a standard error, very uncertain, or an estimated selectivity curve that leaves the length grid. Deviations are looked at too, also when the table leaves them out.
* The size of the stock comes last, after all that says whether to believe it. Fishing mortality is not there, because opal has no average F yet.
* `se = FALSE` leaves out the standard errors, the slow part. Why they are missing is on the page.
* It works for fits of both engines, also without a configuration.

`opal_estimates()` is now the complete table of the parameters:

* new columns for the start, bounds, gradient and its check, the status, and the place in the engine's vector;
* `fixed = TRUE` adds the parameters that are not estimated, `deviations = FALSE` and `random = FALSE` leave rows out;
* it prints the columns to read and shortens long series. What is at a bound or has a large gradient is always shown or named.

**`get_par_table()` is removed.** `opal_estimates(fit)` replaces it; it takes the fit rather than the RTMB object, parameters, map and bounds.

### NEWS entry

Goes under `# opal 0.2.9002 (development version)`:

> - New `opal_fit_summary()`: one page on a fit, with its convergence, the parameters that need attention, the objective, the parameters and the size of the stock (#398).
> - `opal_estimates()` also gives start values, bounds, gradients and, with `fixed = TRUE`, the parameters that are not estimated. `deviations` and `random` choose rows, and it prints a short table (#398).
> - Breaking: `get_par_table()` is removed. Use `opal_estimates()` (#398).

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## What could go wrong

* `opal_estimates()` has the class `opal_estimates` and more columns. The first 20 columns are as before, and a selection of rows or columns is a plain data frame, but code that compares the whole table sees a difference.
* "Very uncertain" is a standard error above the estimate itself, for values that can only be positive and are no share between 0 and 1. That limit is a choice.

## Checklist

- [ ] `devtools::check()` passes locally
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2Kekmvr2TxAtC1ESCk
