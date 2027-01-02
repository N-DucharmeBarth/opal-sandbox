# Why opal's spawning biomass is above SS3's estimate for Opakapaka

With the SS3 runs of `ss3/` (branch `claude/opal-1b-orchestrator-2`). Spawning biomass is given as the mean over 1949 to 2023 of its ratio to `em`, and to the truth, `om`. Indices without error, as `em` had them; growth and bias ramp corrected.

## In short

* **The calculation of the stock is understood completely** (the likelihood is not covered). A small model with SS3's choices gives `em`'s numbers at age to 0.02% and its spawning biomass to the fourth digit. **At SS3's estimates opal's set-up is only 2.2% above `em`, with the rule of #417 2.9%.**
* **The rest comes from the estimation.** opal refitted with the rule of #417 is 1.135 times `em`. SS3's timing, sizes and bins bring that to 1.093; an index SD of 0.005 in place of 0.1 to 1.034. About 3% is left, not separated.
* **`em` is itself 7.5% below the truth.** With SS3's calculation, the rule of #417 and index SD 0.1, opal is at **1.01 times the truth**.

## 1. At SS3's estimates (`01-at-estimates.R`, `r-estimates.txt`)

"At SS3's estimates" means here with SS3's **numbers at age of 1949 and recruits of each year**, put in as they are. The stock-recruitment curve and the bias adjustment are therefore not part of these differences. With SS3's B0, steepness and deviations instead, opal is at 1.026 with `em`'s bias ramp, and at 1.090 with that of the example (the reviewer; the first confirmed in the corrected article).

| one change at a time, from opal's set-up | ratio to `em` |
| --- | --- |
| opal today: catch at the start, sizes of the start, 5 cm bins, average rule | 1.022 |
| rule of #417 | 1.029 |
| 1 cm bins | 1.021 |
| sizes of the middle of the year | 1.040 |
| catch in the middle, or continuous F | 0.972 |
| **all of them: SS3** | **1.000** |
| catch and sizes in the middle, rule of #417, 5 cm bins | 1.002 |

Catch timing and sizes work against each other: opal takes the catch before the year's mortality (more fish left), but from smaller fish. One of the two alone is worse than neither or both. Continuous F and one catch in the middle are the same to 0.1%.

SS3 takes selectivity at age and the weight of the catch at the sizes of the middle of the year, on 1 cm bins, and the mean weight of the selected fish, which is #417's rule.

**Added later, while writing the article:** the small model takes the spawning output of a fish at age from SS3's report. opal calculates its own, as mean maturity times mean weight at age, where SS3 averages their product over the lengths of an age. That lowers opal by 1.1 points, and bins of 5 cm raise it by 1.2, so they cancel: opal's own engine with its default inputs is at 1.028, with 1 cm bins and the product at length (`biology(spawning_potential = )`) at 1.027, and the small model with the same choices at 1.027. So "1.022" and "1.029" above are for SS3's spawning output per fish.

## 2. Refitted (`02-refit.R`, `r-coarse.txt`, `r-fine.txt`)

The best of several starts for each row: from the default start, several end in minima that are up to 175 units worse. With all switches off this is opal's own engine, to the last digit.

| | average: `em` / `om` | rule of #417: `em` / `om` | objective, average / #417 |
| --- | --- | --- | --- |
| opal today, 5 cm | 1.059 / 0.979 | 1.135 / 1.049 | 1,831.8 / 1,733.4 |
| catch in the middle | 1.133 / 1.047 | 1.214 / 1.122 | 1,831.7 / 1,733.3 |
| sizes in the middle | | 1.042 / 0.963 | / 1,732.7 |
| both | 1.066 / 0.986 | 1.114 / 1.030 | 1,842.7 / 1,732.6 |
| both, commercial index at 0.5 | 1.048 / 0.969 | 1.100 / 1.017 | 1,842.4 / 1,733.3 |
| the same, 1 cm bins | 0.995 / 0.920 | **1.093 / 1.011** | 1,833.8 / 1,736.8 |

* **The rule of #417 fits these data better by 86 to 110 units, in every set-up.** That is what one expects when SS3 made the data with that very rule. **It is no evidence that real data behave so,** and should not be quoted as such.
* **The data do not say when the catch is taken** (objectives within 1.5), though spawning biomass moves by 7 to 8%.
* The orchestrator's trial is confirmed: catch in the middle alone 1.13 and 1.21 (there 1.12 and 1.21). I did not repeat the four values at opal's own estimates; at SS3's estimates the effect is smaller, 0.95 on average.

## 3. Why `em` is lower (`03-why-em.R`, `r-why.txt`)

From the last row above (#417, all of SS3's calculation), one of `em`'s assumptions at a time:

| | ratio to `em` | to `om` |
| --- | --- | --- |
| index SD 0.1 | 1.093 | 1.011 |
| index SD 0.02 | 1.073 | 0.992 |
| index SD 0.005 (`em`: 0.0001) | 1.034 | 0.956 |
| `em`'s bias adjustment, SD 0.1 | 1.094 | 1.012 |

The scale is weakly determined: B0 can be held anywhere from 4,100 to 5,200 at a cost of 2 units or less, which moves spawning biomass from 1.05 to 1.13 times `em`. So differences of a few percent between two fits are within what these data leave open.

## What is not known

* **Settled later, for the article** (`prs/ss3-benchmark-article/notes.md`): the 3% are the index SE, which had not levelled off at 0.005. With SS3's 0.0001 and its timing the ratio is 1.009, and 1.006 with the 100 years of data. The next point is therefore answered: the years hardly matter.
* **`em` was fitted to 2048**, not to 2023: 25 more years of catch and survey (index and lengths). opal has the first 75 years. This, the last step of the index SD, the constant added to compositions (0.0001) and the penalty on the initial catch are not separated; they make up the 3% that is left.
* `em`'s bias adjustment (1942.7, 1948.3, 2046.5, 2048; 0.998) is not that of opal's example (1931, 1974, 2021.9, 2022.4; 0.869). It hardly matters for a fit (B0 +2.6%, spawning biomass +0.1%), but it does where opal is run at SS3's estimates, as in `dev/vignettes/opakapaka.qmd`: there opal's curve was above `em` mostly for this reason (1.090, and 1.026 with `em`'s ramp, which the article uses now).
* **Starts matter with the rule of #417 here:** from the example's own start it ends at 1,907.7, 174 units above the best. The example itself (legacy preset, average rule) is not affected.
* One data set. The refits move the removals with a change of the engine's tables that is not in opal (`engine.R`); two catches a year stand for SS3's continuous F.
