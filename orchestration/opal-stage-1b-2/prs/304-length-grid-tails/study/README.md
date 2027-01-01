# What `length_grid_tails` changes (#304)

`"renormalise"` (0.2.0's rule): the length distribution of each age is cut at the ends of the length
grid and rescaled to 1. `"accumulate"` (the rule of SS3): fish beyond an end count in its last bin.

All fits: new engine, default preset's rules, the two values alike in everything else, five Newton steps,
each started from the model's own start and from the other value's result; the better of the two is used.
Percentages are accumulate against renormalise. SB: spawning biomass.

| Model (length bins) | Beyond the grid, largest over ages: below / above | Objective | B0 | SB, last year | SB, largest over years | SB/unfished, last year | Largest move, in SE |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Opakapaka (5-90 cm) | 0 / 0.004% | -0.08 | -0.001% | -0.001% | 0.001% | 0.723, 0.723 | 0.0001 |
| `io_yft` (10-205) | 0 / 0.001% | -0.02 | 0.000% | -0.001% | 0.001% | 0.351, 0.351 | 0.00005 |
| `opal_baseline` (10-200) | 0.001% / 0.24% | +0.07 | +0.04% | -0.01% | 0.04% | 0.225, 0.225 | 0.004 |
| `wcpo_bet` (10-200) | 0.001% / 0.24% | +0.004 | +0.07% | +0.04% | 0.08% | 0.211, 0.211 | 0.008 |
| npo-swo O2b (10-265) | 0 / 5.1% | -1.9 | +0.10% | +0.37% | 0.50% | 0.330, 0.331 | 0.02 |
| Opakapaka, grid ends at 70 cm | mean of the oldest age 67 cm | **-57** | **-11%** | **-15%** | 17% | 0.764, 0.727 | 1.7 |
| `io_yft`, grid ends at 150 cm | mean of the oldest age 144 cm | **-140** | **-15%** | **-24%** | 25% | 0.490, 0.420 | 2.5 |
| Opakapaka, grid starts at 30 cm | mean of the first two ages 19, 30 cm | +1.1 | 0.00% | -0.15% | 0.16% | 0.718, 0.717 | 1.2 |
| `io_yft`, grid starts at 35 cm | mean of the first two ages 22, 35 cm | -0.4 | -0.23% | -0.46% | 0.54% | 0.337, 0.336 | 0.4 |

All 18 fits of this table pass the fit check (largest gradient 1e-8). For the first five models the
change is almost all in the length compositions (`results/objective-terms.csv`).

**A grid that is too short, against the same model with the whole grid** (`results/cut-grid-against-whole.csv`).
Counts beyond the short grid were put in its last bin, as a user would do.

| Grid | B0: renormalise / accumulate | SB, last year: renormalise / accumulate | SB/unfished (whole grid): renormalise / accumulate |
| --- | --- | --- | --- |
| Opakapaka ends at 70 cm | +9.7% / -2.5% | +15% / -2.3% | (0.723) 0.764 / 0.727 |
| `io_yft` ends at 150 cm | +35% / +15% | +76% / +33% | (0.351) 0.490 / 0.420 |
| Opakapaka starts at 30 cm | +1.5% / +1.5% | -2.0% / -2.1% | (0.723) 0.718 / 0.717 |
| `io_yft` starts at 35 cm | -1.9% / -2.2% | -5.9% / -6.4% | (0.351) 0.337 / 0.336 |

Neither value replaces a grid that is long enough. `"accumulate"` removes 57% and 84% of the error in SB at
the upper end and is no better at the lower one: small fish weigh little, and with either value they get
the weight and selectivity of the first bin or more.

## Against SS3

* **The matrix of length at age.** SS3's printed matrix of `npo-swo` 07 (474 values, up to 6.1% in the
  last bin) and of `npo-bsh` 02e (927 values) agree with a calculation by plain loops with SS3's rule
  in all six printed digits, if that uses ADMB's approximation of the normal curve. `"accumulate"` has the
  exact curve and differs by at most 6e-7; `"renormalise"` by up to 0.037 and 0.0068.
  (`results/ss3-key.csv`.)
* **Biomass of npo-swo** (`results/ss3-biomass.csv`): unfished -2.6% (renormalise) and -2.5% (accumulate)
  against SS3, last year +3.4% and +3.8%, mean over the years 9.9% and 10.2%. The setting does not
  explain opal's difference from SS3; these fits estimate selectivity in opal's own form.

## What to know of the numbers

* **npo-swo has two minima**, 17 units apart, with either value. From the model's own start
  `"accumulate"` ends in the worse one and `"renormalise"` in the better one. Compared like that, SB of the
  1970s-1990s differs by up to 24%; it is the minimum, not the setting. Started from the other's result
  each reaches the other minimum, and at the same one the differences are those of the table.
* **epo-bet gives no answer by its fits**, though it is the model with most fish beyond its grid (20-200 cm:
  21% of age class 1 below, 17% of the oldest above). No fit passes the check with either value, with the
  default or the legacy preset, or with the runaway selectivity parameters held (`epo_bet_fixed`): the
  objective is flat in some parameters and has many minima (6766 to 6880), so differences between fits are
  those of the minimum. *With the same parameters* the setting changes the objective by +5.1, nearly all
  length compositions, and SB by at most 0.007% (`results/same-parameters.csv`; for the other whole-grid
  models at most 0.5%).
* Not fitted: `npo-bsh` and `swpo-alb` (their fixed selectivity at age is #308). Beyond their grids:
  0.1% / 1.1% and 0 / 0.007%. The first age class of `npo-bsh` has a mean length of -4 cm: all of it is
  below the grid, and `"renormalise"` divides by 0 + 1e-12 there.
* `wcpo_bet` is fitted as bundled, without length compositions.
* Time of a gradient, both in turns on a quiet machine: Opakapaka 0.60 and 0.53 ms, `io_yft` 10.9 and 9.4,
  npo-swo 1.3 and 1.3 (renormalise, accumulate). `"accumulate"` costs nothing.

## Recommendation: `"accumulate"` in the default preset, `"renormalise"` in the legacy one

The project lead decided so on 2026-12-30, with the change of the default engine.

1. No fish is lost or moved to other lengths: a fish longer than the grid is counted as long, not spread
   over the lengths of its age that the grid has.
2. It is SS3's rule, so a converted model has the same matrix, and the setting drops out of comparisons.
3. With a grid that is long enough it changes nothing that matters (at most 0.5% of SB, 0.02 SE).
4. With one that ends too low it does less harm, and nothing jumps when an age leaves the grid.

Against it: results of 0.2.0 are no longer reproduced by the default preset (the legacy preset does that);
every fish beyond the end has the weight, maturity and selectivity of the last bin's middle, so an end bin
that holds many fish needs a longer grid (the message `setup_bins_grid_short` says so).

**When to switch.** The 0.2.0 engine cannot run `"accumulate"`; `opal_setup()` says so and `opal_obj()`
stops. With the default preset on `"accumulate"`, every such configuration therefore needs
`engine = "event_walk"`. The value should change in the pull request that makes the new engine the
default one, or after it.

## Files

`common.R`, `cases.R` (models, cut grids); `01-beyond.R`; `02-fit.R` with `run-all.sh`; `03-ss3-key.R`;
`04-compare.R`; `05-ss3-biomass.R`; `06-same-parameters.R`; `07-timing.R`. Tables in `results/`, the fits in
`results/fits/`; `run-all.sh` makes them again in about 15 minutes. opal: branch of
#304 (`d4d95d04`) merged locally with `301-fits` (`9992dbe1`).
