# `opal_msy()` on the new engine (#312)

## What this changes

Part of #312.

`opal_msy()` works on models set up with `engine = "event_walk"`. One model year of the engine is repeated for ever, with harvest rates in place of the catch. So seasons, the times of fishing, spawning and settlement, and partitions are those of the model.

* **A period decides** the mix of fleets, selectivity and biology (decided 2027-01-01): `period = c(2015, 2022)`, by default the last model year; `biology_period` if the biology should have its own. Harvest rates are averaged, each season over its own steps; so is a changing selectivity, with the harvest rates as weights, while biology is the plain average, the same for all fleets. A season without a step in the period is an error that names it. A fleet without catch in it has no part, and opal says so; it also says when selectivity or biology changes within the period.
* **Weights by hand** stay possible, as shares of the harvest rate of a year, taken in the seasons as in the period *(proposed)*. Each fleet then has its own factor, and the printed result says that the mix is by the weights.
* **Incomplete catch** *(proposed)*. When a fleet has no catch in a season of the period for one or two years, although it had before (and has after), opal says that the catch of that year may be incomplete, names fleet, year and steps, and gives a period without the gap. The default, the last model year, often ends in such a gap: in a model whose last year has catch in the first quarter only, MSY came out 9% higher. Fleets that stopped longer ago or fish every other year are not named, nor gaps of fleets that had together less than 2% of a year's harvest rate: in the bundled models such small fleets come and go. Steps at the end without catch of any fleet are always named, unless their season was closed before.
* **New in the result:** `f_multiplier`, the factor on the harvest rates of the period that gives MSY; `fleets` with each fleet's harvest rate in the period and at MSY, the factor between them, its share and part of the yield; the steps that were used. MSY is per year, also in a quarterly model (0.2.0: per step).
* **Parts of years:** with decimals each number stands for the step that holds it, both included. In a quarterly model `c(2015.5, 2018.25)` is 2015 step 3 to 2018 step 2. A table with `year` and `step_in_year` works too, and is the way to single quarters: for R `2016.0` is `2016`, the whole year. The printed result names the steps that were used, and the units.
* Models whose youngest class spawns work; 0.2.0's engine refuses them. Continuous F is refused until the engine has it.
* **The largest yield is searched with care:** every top of the yield curve is refined, and a stock that lasts only at very low harvest rates (steepness close to 0.2) is found. Without a harvest rate whose yield lasts, MSY is 0 and the rates are `NA`.
* **Two sexes:** the calculation has them and is tested on the engine. Users reach them when `opal_setup()` does, in stage 11a.

Contains the pull requests before it: part 2 of #311 with the residuals, the trend of recruitment, #398, and `plot_prior_posterior()` (8226eb37).

### NEWS entry

Goes under `# opal 0.2.9002 (development version)`:

> - `opal_msy()` works on models set up with `engine = "event_walk"`, also with seasons. `period` chooses the years over which the mix of fleets, selectivity and biology are averaged, by default the last one, and `f_multiplier` says how MSY compares with the harvest rates of that period. MSY is per year; that of the engine of opal 0.2.0 is per step, in a quarterly model about a fourth of it (#312).

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

No fit changes, and `opal_msy()` of the 0.2.0 engine gives the same numbers. MSY of the new engine is per year and not per step, so in a quarterly model it is about four times the number of the old one.

## How it was checked

* **By hand:** yield, biomass, recruitment and the MSY of a model with three ages; averages over a period.
* **A long run of the engine** (400 years) at fixed rates settles at the same yield, biomass and numbers within 1e-7: annual, half-year, Opakapaka, partitions, selectivity and natural mortality that change over time. With two sexes it was run at the MSY rates.
* **Against 0.2.0:** where its rules hold 1e-10; IO yellowfin 167,008.7682 per quarter in both, for the fleets that fish in every quarter. Fleets that do not are taken only in the quarters in which they fish, which changes MSY there by 1.3%.
* 0.12 s for Opakapaka and 0.64 s for IO yellowfin for the fit or for each draw, so 11 minutes for 1,000 draws of IO yellowfin.
* The reviewer repeated the calculation with a program of their own, also for two sexes, quarters and a period with changing curves: the same within 3e-8. A long run with a constant catch of 0.99 MSY lasts; with 1.01 MSY the stock falls.
* The message on incomplete catch does not come for the last year of Opakapaka, IO yellowfin and WCPO bigeye; with their last three quarters emptied it names them.
* 18 deliberate mistakes by me and 15 by the reviewer; 5 unnoticed at first, each with a test now.
* Whole suite at 9be779aa: 249 files, 60,391 checks, no failure; one error in `test-mcmc-processes-v7.R`, which needs the installed package and comes on every branch when the tests run from source (on the installed package its 48 checks pass). `R CMD check` without tests, vignettes and manual: 2 NOTEs that were there before.

## What could go wrong

* A script that multiplies MSY by the steps of a year has to stop doing so on the new engine. The result and the help name the unit.
* The default period is the last model year alone. A year with unusual catches gives an unusual mix of fleets; give a longer `period` then. opal cannot tell a gap in the data from a fishery that has just stopped.
* `depletion_msy` is relative to the model's B0, with the biology of its first step. Where biology changes over time (stage 8) this is not the unfished stock of the period. The help says so.

No vignette changes.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without tests, vignettes and manual, the tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2GkGazF6ojDRRQzUqS
