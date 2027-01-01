# #311 (with #389, #398): tables and plots on the new engine: design

2027-01-01. Reads with ENGINE-SPEC R25, R44, R45, R61 and DESIGN 5.7, 7. *(proposed)* marks what the
project lead has not decided; part 1 goes on with the recommendation unless it says otherwise.

## 1. The fit to the data: two tables (part 1)

`get_composition_fit(x)` and `get_index_fit(x)` *(names proposed)* give a data frame from one numeric pass
(R25), at the fit or, without one, at the starting values, as `opal_report()` does. Observed and expected are the numbers that the
likelihood compares: they come from the functions of the objective (`.opal_composition_expected()`,
`.opal_index_expected()`), not from a copy of them.

| Columns | Compositions: one row per sample and bin | Indices: one row per observation |
|---|---|---|
| when | `year` (model year), `step`, `t` (time of the observation in the table `timing`) | the same |
| who (R61) | `partition`, `sex`, `area`, `morph`: what the sample covers | `"all"`, NA |
| what | `type`, `fleet`, `sample` (number, in order of time), `bin_lower`, `bin_upper`, `units` | `index`, `fleet`, `row` (of `x$config$data$indices`) |
| fit | `observed`, `expected`: proportions, each sample sums to 1 | `observed`, `expected`: on the scale of the data; expected is the median |
| uncertainty | `sd`: of an observed proportion, by the likelihood of the sample | `sd_log` (data), `sd_log_total` (with the estimated extra SD) |
| weight | `n` (after `n_cap` and `var_adjust`), `theta`, `distribution`, `lambda` | `lambda` |

* **SD of a proportion**, p expected: multinomial `p(1-p)/n`; Dirichlet-multinomial
  `p(1-p)/n x (n+theta)/(1+theta)`; Dirichlet `p(1-p)/(n theta + 1)` (variances). `lambda` is not in any SD.
* **Weight 0** stays in the table with `lambda` 0, so that data left out of the fit can be compared with it.
  Rows with `use = FALSE`, or outside the model years, are not in the engine and not in the table.
* **The constant `add_to_comp`** is in `observed` and `expected` as it is in the likelihood.
* **End bins** that hold the fish outside the size range reach to the end of the sample's own bins, as in
  0.2.0's plot.
* **Averaged catchability (#444)** needs no other column: `expected` follows `.opal_index_expected()`.
* A 0.2.0 object is refused with a message. Draws (`source = "mcmc"`) come with part 2 for all tables.

## 2. What each plot shows

| Plot | Reads (new engine) | Shows | Against 0.2.0 |
|---|---|---|---|
| `plot_composition()` | `get_composition_fit()` | a panel per sample, or per fleet with the samples summed (`by`); `years` | same, and both new arguments on both engines |
| `plot_cpue()` | `get_index_fit()` | a panel per index and season; observed, 1 SD of the log with the extra SD, expected | points at the time of the observation, not the start of the step |
| `plot_biomass_spawning()` | `outputs` of the fit, else `get_ssb()` | line with a 95% interval where there are valid standard errors; quantiles from draws | interval is new |
| `plot_recruitment()` | `get_recruitment()` | recruits when they enter, with R0 | first point is the initial state, as today |
| `plot_catch()` | `get_catch()` | observed and taken, by fleet and unit | difference is the catch not taken (R53) |
| `plot_hrate()` | `get_f()` | harvest rate at age, all fleets | after the cap |
| `plot_initial_numbers()`, `plot_natural_mortality()` | `get_numbers()`, the biology of the pass | by age in years | by partition |

Part 1 moves the first two, the rest is part 2. Drawing code is shared: each engine gives the same frame, and one
function draws it. Models of both engines can be in one `plot_cpue()` if both have a configuration.

* **Partitions:** a sample that covers one sex says so in its strip and has its own panel. Stock plots (part 2)
  get a colour per partition when asked `by_partition`.
* **Steps:** `step`, `t` and a season in the strip, as today. `by = "year"` only for the stock tables (R44).
* **`min_age` 0:** no ages in part 1. In part 2 ages are in years from the engine's `first_age`; classes group
  to years of age by R44.

## 3. Decisions for the project lead

1. **Names.** (a) `get_composition_fit()` and `get_index_fit()`, beside `get_ssb()` and the others; (b) one
   function with `type =`, whose columns then depend on the argument; (c) methods of `fitted()`, which R users
   expect to return a vector. *Recommended: (a).*
2. **First look at compositions.** (a) One panel per sample, as today: 169 panels for a quarterly
   fleet, unreadable; (b) samples of a fleet summed, `by = "sample"` for each. Summing hides a misfit that changes
   over time, so the help says to look at both. *Recommended: (b).* Until there is an answer the default stays (a), with a message
   above 40 panels that names `by = "fleet"` and `years`.
3. **Scale of `plot_cpue()`.** (a) One y scale for all, as today: a small index is a flat line; (b) each panel
   its own; (c) own scales when there are several indices, one scale for the seasons of one index. `scales =` sets it in
   every case. *Recommended and built: (c), on both engines.*

Summed samples are weighted by `n`, the weight that they have in the fit. Only samples with the same bins are summed;
a fleet with two sets of bins has two panels.

## 4. Tests

By hand on a model of 3 ages and 5 steps: expected proportions, index, SDs for each distribution. Against 0.2.0's
report on the bundled models at the same parameters (`lf_pred`, `wf_pred`, `cpue_pred`, `cpue_sigma`), legacy preset, 1e-10
relative. The table gives the objective back: the sum of the densities of its rows is the stored term. Cases: one observation, missing
years, weight 0, no compositions, samples by sex, two samples in a step, pooled and truncated tails, other units of bins.
Plots through their data, and looked at with 1, 3 and 25 fleets, narrow and wide.
