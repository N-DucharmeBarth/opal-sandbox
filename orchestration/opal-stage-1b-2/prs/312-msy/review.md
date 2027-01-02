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

# Second look: 9df11db6 (one commit on 131116ed), 2027-01-02

**Points 1 to 5 are done and right. One proposal: the message about incomplete catch names too much; it should leave out fleets that hardly count.**

## The rule for a gap (`.opal_catch_gaps()`)

It finds what it was made for: my quarterly model with catch in the first quarter of its last year only, and the model whose years start in October. The advice (`period = 1705`) is right. But:

1. **Too much.** In both large bundled models the default call now says that the catch of the last year may be incomplete, because of fleets whose harvest rate does not matter:

   | model | named in the last year | its part of the year's harvest rate, two years before |
   | --- | --- | --- |
   | wcpo_bet | fleet_12 of 14, step 1 | 0.0005% |
   | io_yft | fleet_13, steps 2 and 3; fleet_12, step 3 | 0.008% at most |

   Over ten years they name three years each, all below 0.15%. The advice is then a list of stretches, such as `list(c(55, 58), c(60, 62))`, that leaves out good years of 14 or 16 fleets. A message that comes on every call of a complete data set is soon not read. In simulated data, a fleet that fishes in 90% of the steps at random is named in the last year in 31% of the sets and within five years in 81%.

   *Proposal:* name a gap only if the fleet took in that season, in the two years before, at least 2% of the harvest rate (or catch) of a year, all fleets together; better still, compare the sum over all gaps of a year with the limit. Nothing is then named in the last ten years of both models, and my incomplete year still is.

2. **Too little, seldom.** A last gap after a year with catch that follows another gap (1 1 1 0 1 0) is not named. And a season in which **no fleet at all** has catch at the end of the model, though all had before, is not named once it lasts three years. Where no fleet has catch in a step at the end, I would name it in any case. With several fleets the first hardly matters, because another fleet shows the gap. Small.

3. A fleet that stops in the last year gives two messages that say nearly the same (`msy_no_catch`, then `msy_incomplete`). One is enough.

## The other points

- Weights by hand: the printout says "Mix of fleets: by the weights given", each fleet has its rate at MSY and its factor (3.79 and 21.2 in my example, which agree with the rates printed), and `f_multiplier` in `draws` is `NA`. A fleet with weight 0 has factor 0.
- `u_max` too low: "this is not MSY: the yield still grows at the largest harvest rate allowed". Failed check: said.
- Numbers unchanged: 774.7 and, for 1702 to 1705, 709.237, as in my own calculation.
- The help names B0 of the first step for `depletion_msy`. Good until stage 8.
- Both unnoticed mistakes have a test now: a quarterly model in the long run, and events at other times in the last year. 3 new mistakes (gaps of three years named; no catch needed after a gap; the common factor given for each fleet), all noticed.
- Tests of both files: 179 checks, no failure. The whole suite was not repeated; the draft gives the numbers of the head before, so it has to run again.

# Last look: a077c4fd, 2027-01-02

**The rule for a gap is right now. Nothing left from my side.**

- Opakapaka, io_yft and wcpo_bet: no message for the last year, the last 5 or the last 10. With the last three steps emptied both quarterly models are named ("all fleets").
- My quarterly model with an incomplete last year, and the one whose years start in October: named once, with the right period. A fleet that stops in the last year gives one message, which also says that MSY is without it.
- MSY unchanged in my examples (774.7; 781.2 with weights; 709.237 for four years, as by my own calculation).
- `test-msy-v7.R`: 112 checks, no failure. The whole suite was not run here.
- 1 1 1 0 1 0 stays unnamed, as the worker says; that is acceptable.

# Look at 63fe41ad (after the other review), 2027-01-02

**Right. Nothing to fix; one small gap in the tests.**

- **The search for the maximum.** My earlier looks missed that the old grid was too coarse near 0: I had not tried steepness close to 0.2. Now 27 random models (steepness 0.2002 to 0.99; years, half-years, quarters; 6 to 60 age classes; random rates by fleet and season; `grid_size` 11 and 41): never below the best of 60 rates up to the end of the yield. I found the end by myself, from the growth of a very small stock. Just above it opal gives no yield, just below it gives one (to 1e-6 of the rate, as far as my own end is exact).
- **Biology as the plain average.** My own calculation, changed to this rule, agrees to 3e-8 in the 12 cases with two sexes, a selectivity and a biology that change within the period, with and without `biology_period`, by years and half-years. Without a change of biology within the period the numbers are those of before. With one they move by 2% to 4% (1,070.0 to 1,094.0; 928.3 to 961.0), as they should.
- Opakapaka (208.973 t for 2019 to 2023) and my examples are unchanged; so are the messages on incomplete catch.
- The help on periods now says that 2016.0 is 2016, and what to do instead. Right.
- Both test files: 242 checks, no failure. The whole suite was not run here.

**Mistakes on purpose, 6.** Three noticed: only the first top refined; several catches in a step not told apart; the points in front of the end taken away (this one broke the search altogether, so it says little). Three not noticed:
- the second grid near 0 left out, and the end not used beside a top: both change nothing beyond 1e-13 in 237 random models, so they are a safety margin;
- **`na.rm = TRUE` left out of the medians by fleet:** one draw without an MSY would then make the table of the fleets `NA`. A test with one such draw among several would hold it.
