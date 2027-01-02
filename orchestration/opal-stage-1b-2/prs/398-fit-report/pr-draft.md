# Complete parameter table and a one-page report of a fit (#398)

## What this changes

`opal_fit_summary(fit)` puts on one page what to read first after a fit. 'Opakapaka on the new engine:

```
Fit of an opal model
1949 to 2023, annual steps; 3 fleets (fleet_1, fleet_2 and fleet_3)
127 parameters estimated, 24 fixed; engine event_walk, opal 0.2.9002
Fixed: steepness 0.760, natural mortality 0.135 per year, sigma_r 0.520

Convergence
Check: passed
Largest gradient 6.2e-12; Hessian positive definite; none at a bound

Parameters that need attention
None

Fit to the data
Near 1: as the likelihood expects. Above 1: fits worse. Below 1: closer, as
    when deviations follow the data or the SD given is too large.
index    observations  SD of residuals
index_1            75             0.21
index_2             7             0.16
compositions  fleet    samples  variance of mean size
length        fleet_1       75                   0.78
length        fleet_3        7                   0.35
See plot_cpue(), plot_mean_size() and plot_composition().

Objective
component            target    value  input n  effective n
index                index_1  -102.1
index                index_2    -9.6
length_composition   fleet_1  1643.9    115.4        115.4
length_composition   fleet_3   179.9     60.0         60.0
recruitment                     41.8
initial_recruitment             12.2
prior                           66.3
penalty                          0.0
Total 1832.4

Parameters
parameter             unit    start  estimate      se    lower          upper  note
B0                            8,103     4,499     304     1.00  3,584,912,846
index_1:catchability         0.0237      1.00  0.0119  0.00100           10.0
index_2:catchability        0.00196     0.996  0.0376  0.00100           10.0
Left out: 119 deviations and 5 estimates of selectivity.

Size of the stock
  Unfished spawning output (B0)                  4,499
  Spawning output, 2024                          3,067
  Spawning output / B0, 2024                     0.682
  Spawning output / that without fishing, 2024   0.705
```

* **Parameters that need attention:** at a bound, with a large gradient, in a combination that the data cannot estimate, without a standard error, very uncertain, or an estimated selectivity curve that leaves the length grid. Deviations and selectivity are looked at too, also when the table leaves them out.
* **Fit to the data:** one line for each index and fleet, near 1 when the data scatter as much as the likelihood says. Above 1 they fit worse. Below 1 they are closer, as the indices of Opakapaka are. These are plain residuals at the fit; the test is `opal_osa()`.
* **Fixed:** steepness, natural mortality and sigma_r where they are not estimated.
* The size of the stock comes last, after all that says whether to believe it. Fishing mortality is not there, because opal has no average F yet.
* Deviations and selectivity are in the table with `deviations = TRUE` and `selectivity = TRUE`. `se = FALSE` leaves out the standard errors, the slow part.
* It works for fits of both engines, also without a configuration.

<details><summary>Indian Ocean yellowfin tuna, 17 fleets and 310 parameters</summary>

```
Fit of an opal model
1952 to 2015, 4 steps a year; 17 fleets (fishing_gi_1, fishing_gi_4,
    fishing_hd_1, fishing_ll_1, fishing_ll_2, fishing_ll_3 and 11 more)
310 parameters estimated, 40 fixed; engine event_walk, opal 0.2.9002
Fixed: steepness 0.800, natural mortality 0.537 to 1.34 per year, sigma_r
    0.600

Convergence
Check: passed
Largest gradient 1.4e-11; Hessian positive definite; none at a bound

Parameters that need attention
None

Fit to the data
Near 1: as the likelihood expects. Above 1: fits worse. Below 1: closer, as
    when deviations follow the data or the SD given is too large.
index   observations  SD of residuals
llcpue           176             0.71
compositions  fleet            samples  variance of mean size
length        fishing_gi_1           7                   1.34
length        fishing_gi_4          52                   1.06
length        fishing_hd_1          47                   1.11
length        fishing_ll_1         151                   1.04
length        fishing_ll_2          81                   0.94
length        fishing_ll_3          14                   1.27
length        fishing_ll_4         169                   1.07
length        fishing_other_1       71                   1.08
length        fishing_other_4       18                   1.11
length        fishing_bb_1         116                   1.05
length        fishing_ps_1         100                   1.01
length        fishing_ps_2         135                   0.85
length        fishing_ps_4         135                   0.92
length        fishing_trol_1         1
length        fishing_trol_4        17                   1.19
See plot_cpue(), plot_mean_size() and plot_composition().

Objective
component            target               value  input n  effective n
index                llcpue (llcpue_s1)   -62.8
index                llcpue (llcpue_s2)   -59.2
index                llcpue (llcpue_s3)   -57.1
index                llcpue (llcpue_s4)   -61.1
length_composition   fishing_gi_1         150.4     13.2         13.2
length_composition   fishing_gi_4         444.3      4.5          4.5
length_composition   fishing_hd_1         487.3      6.4          6.4
length_composition   fishing_ll_1        1257.5      3.6          3.6
length_composition   fishing_ll_2         523.1      2.1          2.1
length_composition   fishing_ll_3          60.2      1.7          1.7
length_composition   fishing_ll_4        1918.7      6.1          6.1
length_composition   fishing_other_1      587.0      3.9          3.9
length_composition   fishing_other_4      118.8      2.9          2.9
length_composition   fishing_bb_1         936.3      5.2          5.2
length_composition   fishing_ps_1        1664.6     14.2         14.2
length_composition   fishing_ps_2        2345.4     13.1         13.1
length_composition   fishing_ps_4        2816.2     16.7         16.7
length_composition   fishing_trol_1         7.1      5.0          5.0
length_composition   fishing_trol_4       163.8      5.4          5.4
recruitment                               137.4
initial_recruitment                         0.0
prior                                     168.8
penalty                                     0.0
Total 13546.7

Parameters
parameter               unit      start   estimate       se  lower          upper  note
B0                            4,096,941  3,925,880  266,823   1.00  3,584,912,846
llcpue_s1:catchability           41,600     41,601      442   42.3        422,779
llcpue_s2:catchability           43,268     43,273      518   42.3        422,779
llcpue_s3:catchability           44,424     44,436      525   42.3        422,779
llcpue_s4:catchability           42,887     42,905      512   42.3        422,779
Left out: 256 deviations and 49 estimates of selectivity.

Size of the stock
  Unfished spawning output (B0)                  3,925,880
  Spawning output, 2016                          1,221,234
  Spawning output / B0, 2016                     0.311
  Spawning output / that without fishing, 2016   0.324
```

</details>

`opal_estimates()` is now the complete table of the parameters:

* new columns for the start (where the optimiser began), bounds, gradient and its check, the status, and the place in the engine's vector;
* `fixed = TRUE` adds the parameters that are not estimated, `deviations = FALSE` and `random = FALSE` leave rows out;
* it prints the columns to read and shortens long series. What is at a bound or has a large gradient is always shown or named.

**`get_par_table()` is removed.** `opal_estimates(fit)` replaces it; it takes the fit rather than the RTMB object, parameters, map and bounds.

### NEWS entry

Goes under `# opal 0.2.9002 (development version)`:

> - New `opal_fit_summary()`: one page on a fit, with its convergence, the parameters that need attention, the fit to each data set, the objective, the parameters and the size of the stock (#398).
> - `opal_estimates()` also gives start values, bounds, gradients and, with `fixed = TRUE`, the parameters that are not estimated. `deviations` and `random` choose rows, and it prints a short table (#398).
> - Breaking: `get_par_table()` is removed. Use `opal_estimates()` (#398).

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## What could go wrong

* `opal_estimates()` has the class `opal_estimates` and more columns. The first 20 columns are as before, and a selection of rows or columns is a plain data frame, but code that compares the whole table sees a difference.
* "Very uncertain" is a standard error above the estimate for a value that can only be positive, above 0.3 for a share between 0 and 1, and above a quarter of the length or age range for a place on it. Opakapaka and the refined yellowfin model have none; the default yellowfin model has five.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without tests and vignettes: no error or warning, 2 notes that this branch does not cause; tests run apart)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2Kekmvr2TxAtC1ESCk
