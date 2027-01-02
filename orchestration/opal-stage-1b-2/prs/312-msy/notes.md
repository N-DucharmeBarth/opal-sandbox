# `opal_msy()` on the new engine: notes

Branch `tmp-312-msy`, on #311's part 2 (f75f24de). Done: the part that does not depend on the three open questions (fleet mix, scope, year of the biology), `R/engine-equilibrium.R`. `opal_msy()` itself still refuses objects of the new engine.

* **What it does.** The last model year is repeated for ever: its events in the order of the walk, with harvest rates in place of the catch and recruitment without deviations. So pulses, seasons, spawning and settlement at their times, and partitions are in the equilibrium as they are in the engine. Yield is in weight, also for fleets with catch in numbers.
* **How.** Without recruitment a year is linear in the numbers, so the numbers for one recruit are exact, plus group included. Then the recruitment that maintains itself: from the curve for one settlement a year, by Newton's method from above for several.
* **Checked.** Yield, biomass and MSY of a model with three ages by hand; without fishing B0 comes back (1e-12); a long run of the engine's own walk (400 years) settles at the same yield, biomass and numbers within 1e-7: annual, Opakapaka, half years, several partitions, curves that change over time; 0.2.0's equilibrium where its rules hold (1e-10). IO yellowfin: 0.2.0's `opal_msy()` gives 167,008.7682 a quarter for the fleets that fish in every quarter, and so does this.
* **Differs from 0.2.0** where fleets do not fish in every quarter: 0.2.0 takes them in all quarters, this only in those with catch (1.3% in the MSY of IO yellowfin).
* **0.2.0 refuses** models whose youngest class spawns (Opakapaka, WCPO bigeye). This does not need to.
* **Time:** Opakapaka 0.07 s, IO yellowfin 0.3 s, WCPO bigeye 0.5 s for a maximum; a thousand draws in minutes.
* Deliberate mistakes: 5, one unnoticed (yield of a fleet with catch in numbers), which has a test now.
* Partitions are refused by `opal_setup()` until stage 11a; the calculation has them already.

## After the review (2027-01-02)

* A gap in the catch: one or two years in a row without catch in a season, after both years before (or the only one) with catch, and at the end of the model or before both years after (or the only one) with catch. At first it named fleets 12 and 13 of IO yellowfin in the last two years, with less than 0.01% of the harvest rate; now a year's gaps need 2% of a year's harvest rate together (the reviewer's proposal). Of all years only 28 and 29 of IO yellowfin are left, none of Opakapaka and WCPO bigeye. Not named: a second gap soon after a first (1 1 1 0 1 0).
* With `fleet_weights`, `f_multiplier` in `draws` is `NA`: the factor on the sum of the harvest rates, which it was, looked like one for every fleet.
* The printed result also says when MSY lies at `u_max` (it is then not MSY) and when the fit or the MCMC failed its check.
* Open, for stage 8: the unfished stock that `depletion_msy` should use where biology changes.
