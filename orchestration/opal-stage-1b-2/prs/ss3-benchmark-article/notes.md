# Notes: the article on SS3

Branch `tmp-ss3-benchmark-article` e491d66c (first version 8fc0dd78) on `tmp-433-on-chain` 622a6870. Rendered: `opal-ss3-benchmark.html`.

* **New since the study:** opal multiplies mean maturity by mean weight at age; SS3 averages their product over the lengths of an age. A user can give the product (`spawning_potential`), and the article does. With the default inputs wide bins hide it. Whether opal should average the product by itself, as #417 does for the catch, is a question for the design.
* **Not as in the brief:** "one alone is worse than neither" holds for the sizes (4.5%) but not for the catch (2.1% below, against 2.7% above). The rest after both is 0.03% on average and 0.1% at most, not 0.2%.
* The model of the article has one minimum: eight of eight starts reach it. My warning on starts was of the example's own set-up with 5 cm bins.

## After Fable's review

All points taken, with the orchestrator's rulings, and the project lead's further runs.

* **The open 4 points are closed.** Spawning biomass over SS3's, mean 1949 to 2023, every fit with a positive Hessian and a last Newton step below 1e-9:

| SD of the indices | 0.1 | 0.03 | 0.01 | 0.005 | 0.002 | 0.001 | 0.0005 | 0.0002 | 0.0001 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| middle of the year, 75 years | 1.111 | 1.095 | 1.074 | 1.048 | 1.014 | 0.998 | 0.997 | 1.002 | **1.009** |
| middle of the year, 100 years | 1.104 | 1.090 | 1.070 | 1.044 | 1.010 | 0.995 | 0.994 | 0.998 | **1.006** |
| opal today, 75 years | 1.148 | 1.133 | 1.120 | 1.116 | 1.133 | 1.182 | 1.228 | 1.281 | **1.309** |
| opal today, 100 years | 1.141 | 1.128 | 1.117 | 1.119 | 1.149 | 1.194 | 1.241 | 1.152 | **0.924** |

* **No numerical trouble at 0.0001:** the gradient is below 1e-5, and six of six starts end at the same point. With the middle of the year the ratio moves by less than 2 points from 0.002 down.
* **So no shares and no ranges.** The review's order (index error first) was at 0.005, where today's timing still seemed to come closer; at SS3's 0.0001 it goes far away. Only the two together give SS3's estimate.
* **One correction to the review:** its "SS3 ramp" (0.38 to 0.87) is the one that opal's example carries, from an older run. That of `em` is 0.998 from 1949 on (Report.sso, column biasadjuster), and the page uses it. The ratio is 1.148 with it, for 1.141 with no adjustment; B0 is 5,006 t.
* The data do not cover the whole difference: B0 from 4,400 to 5,700 t is within 2 units and moves spawning biomass only from 1.11 to 1.19 times SS3's.
* The code of the page was copied out of the HTML and run in an empty session: 1.027 and 1.148, as on the page. The r4ss names were checked with `SS_output()` on this run.
* **Version:** no stop, by ruling; a line at the top when opal is newer than the title. The stop on the numbers stays. Head d6768016.

## After the second look (head 6bad581c)

A to D taken. Checked before writing them in (`study/strain.R`, which needs the SS3 files and the stored grid of this session):

* Today's opal at SE 0.0001, from the default start: fails `opal_check()` with a largest gradient of 112, at the same minimum (objective 1942.31, ratio 1.309). From the stored estimates it passes, and the page starts there.
* The length compositions pay: their part of the objective is 734 worse at 0.0001 than at 0.1 with today's timing (1,723 to 2,457), and 83 worse with the middle of the year (1,723 to 1,806).
* The checklist says "well below 0.01" and not the proposed "below about 0.002": at 0.002 the time of the catch already makes 12 points.
* About 1,580 words, with table cells and headings.
