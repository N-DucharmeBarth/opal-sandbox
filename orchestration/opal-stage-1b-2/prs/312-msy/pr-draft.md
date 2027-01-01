# `opal_msy()` on the new engine (#312)

`opal_msy()` works on models set up with `engine = "event_walk"`. One model year of the engine is repeated for ever, with harvest rates in place of the catch. So seasons, the times of fishing, spawning and settlement, and partitions are those of the model.

* **A period decides** the mix of fleets, selectivity and biology (decided 2027-01-01): `period = c(2015, 2022)`, by default the last model year; `biology_period` if the biology should have its own. Harvest rates are averaged, each season over its own steps. A season without a step in the period is an error that names it. A fleet without catch in it has no part, and opal says so; it also says when selectivity or biology changes within the period.
* **Weights by hand** stay possible, as shares of the harvest rate of a year, taken in the seasons as in the period *(proposed)*.
* **New in the result:** `f_multiplier`, the factor on the harvest rates of the period that gives MSY; `fleets` with each fleet's harvest rate, share and part of the yield; the steps that were used. MSY is per year, also in a quarterly model (0.2.0: per step).
* **Parts of years:** with decimals each number stands for the step that holds it, both included. In a quarterly model `c(2015.5, 2018.25)` is 2015 step 3 to 2018 step 2. A table with `year` and `step_in_year` works too. The printed result names the steps that were used, and the units.
* Models whose youngest class spawns work; 0.2.0's engine refuses them. Continuous F is refused until the engine has it.
* **Two sexes:** the calculation has them and is tested on the engine. Users reach them when `opal_setup()` does, in stage 11a.

Based on part 2 of #311 (f75f24de).

## How it was checked

* **By hand:** yield, biomass, recruitment and the MSY of a model with three ages; averages over a period.
* **A long run of the engine** (400 years) at fixed rates settles at the same yield, biomass and numbers within 1e-7: annual, half-year, Opakapaka, partitions, selectivity and natural mortality that change over time. With two sexes it was run at the MSY rates.
* **Against 0.2.0:** where its rules hold 1e-10; IO yellowfin 167,008.7682 per quarter in both, for the fleets that fish in every quarter. Fleets that do not are taken only in the quarters in which they fish, which changes MSY there by 1.3%.
* Opakapaka 0.2 s, IO yellowfin 1 s, with a period of five years.
* 10 deliberate mistakes, 3 unnoticed at first, each with a test now. CHECKS

## NEWS

* `opal_msy()` works on models set up with `engine = "event_walk"`, also with seasons. `period` chooses the years over which the mix of fleets, selectivity and biology are averaged, by default the last one, and `f_multiplier` says how MSY compares with the harvest rates of that period. MSY is per year; that of the engine of opal 0.2.0 is per step, in a quarterly model about a fourth of it (#312).
