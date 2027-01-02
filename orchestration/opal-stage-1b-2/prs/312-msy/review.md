# Review: `opal_msy()` on the new engine (#312)

Head 131116ed, base f75f24de, 2027-01-02. The thorough one.

**The numbers are right in everything that I compared. Nothing blocks. Two points to fix, both about what opal says: an incomplete last year, and weights given by hand.**

## Should fix

1. **The default takes the last model year also when its catch is incomplete, and says nothing.** A quarterly model of six years whose last year has catch in its first quarter only (data up to March):

   | period | MSY | share of fleet a | factor on the harvest rates |
   | --- | --- | --- | --- |
   | default (1706) | 774.7 | 0.32 | 40.9 |
   | 1705, complete | 709.3 | 0.65 | 7.7 |

   MSY is 9% higher, for a fishery that fishes in one quarter of the year only. `msy_no_catch` speaks only of fleets without any catch in the period. Assessments often end like this; with a model year that starts in October and catch by calendar year it comes by itself. A message is enough: the seasons of the period in which a fleet takes nothing although it does in other years, and which period to give. `c(1705.25, 1706)` takes the last four quarters with catch and gives 709.5.

2. **With `fleet_weights` the printout says something wrong, and not that weights were used.** `opal_msy(x, c(a = 1, b = 3), period = c(1704, 1708))` prints

   ```
   Harvest rates at MSY are 13.25 times those of the period
    fleet harvest_rate share yield
        a      0.00446  0.25   222
        b      0.00176  0.75   560
   ```

   At MSY a's rate is 4.6 times that of the period and b's 35 times; 13.25 is the factor on the sum of the two. The help says the same of `f_multiplier` ("the factor on the harvest rates of `period` that gives MSY"). Print "Fleet mix: weights given by hand" and "the sum of the harvest rates"; a column with each fleet's harvest rate at MSY would make it plain in both cases.

## Small

3. `u_max = 0.01` prints "Not resolved in 1 of 1" and still "Harvest rates at MSY are ...". The reason is known (`at_upper_bound`): "the yield still grows at the largest rate allowed (`u_max`)".
4. After a fit that failed its check the printout does not say so, although `validation` is in the result.
5. Tests: no equilibrium of a model with more than two seasons (I checked quarterly models, they are right); a mistake in the matching of spawning and season passes, because with two seasons the order is the same backwards.

## Question for the design

6. **Which unfished stock?** `depletion_msy` ("of the unfished one") divides by the model's B0, which has the biology of the first step. Where the biology changes over time this is not the unfished stock of the period: with natural mortality 1.5 times as high and other growth in the last years, B0 is 4,000 and the unfished stock in the period's biology 2,232. `b_msy` is 1,138: 0.28 of the first, 0.51 of the second. Nobody reaches this before versions of biology come (stage 8), but help and printout should then say which one, or give both.

## Checked and right

- **My own calculation.** A loop in R of its own, year after year, over the seasons with my own averages and maximum; it takes from opal only the curves, the harvest rates and the stock-recruit curve. MSY and spawning output agree to 3e-8, the factor to 1e-7, in:
  - annual, half-year and quarterly models with one and two fleets, a fleet that fishes in one quarter only, catch in numbers, steepness 0.999, the legacy preset;
  - periods of one year, five years, and two stretches;
  - **two sexes** with their own natural mortality and growth, annual and by half-years, with a **selectivity that changes within the period**, with biology that changes too, and with a period of its own for the biology (12 cases);
  - Opakapaka, 2019 to 2023, as in the help: 208.973 t.
- **A long run of the whole engine with catches**, not with rates: 300 years of constant catch, five models. The engine's last year has the spawning output that my calculation gives at the harvest rates of that year, and its catch. Two sexes by half-years, 250 years: opal's equilibrium at the rates of the last year has the engine's spawning output (2,969.976 and 3,009.854), catch (777) and numbers at age (5e-9).
- **MSY is the limit in the engine too.** 400 years of 0.99 MSY end at 432 t of spawning output (`b_msy` 382 t); 1.01 MSY brings the stock down to 25 t, and the catch can no longer be taken.
- **Periods:** both ends with decimals, model years that start in October (annual and quarterly), overlapping stretches, a table of steps; outside the model, without one of the seasons, or text: refused with a clear message. The steps printed are those used.
- Draws: median and interval are printed. Deviations declared random: runs.
- Tests of both new files: 143 checks, no failure.

A remark for whoever repeats this: a model whose deviations are all fixed at 0 settles lower than the equilibrium, because on this base the bias adjustment still takes exp(-sigma_r^2 / 2) from its recruitment. That belongs to #361 and is not a fault of `opal_msy()`.

## Mistakes on purpose

12, each in a copy; 10 noticed: average over the years with catch only; biology averaged without weights; yield in numbers; plus group not closed; only a coarse search; period of the biology ignored; terminal from the first year; rate of a year not averaged over its steps; limit not reported; `b_msy` of another season. Not noticed: the matching of point 5; and taking the times of events from the first year of the period instead of the last, which changes nothing until times can differ between years (stage 6).

## Not checked

The whole suite, the package check and the comparison with 0.2.0 on IO yellowfin were not repeated. No real posterior, draws were made up. Catch within a step, several settlements a year other than one in each step, and recruitment by group are refused by `opal_setup()` today and were not looked at.
