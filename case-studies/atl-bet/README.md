# Case study: Atlantic bigeye tuna

**This is not the ICCAT assessment.** It rebuilds, from published reports and
ICCAT's public data, the Stock Synthesis (SS3) reference case of Atlantic bigeye
tuna (*Thunnus obesus*) of the July 2025 assessment meeting, in order to test
opal. Its model runs are preliminary explorations and must not be used for
management advice. The advice is ICCAT's, in the reports cited below.

Status: data extracted, checked against the reports and independently reviewed
(`orchestration/iccat-case-studies/prs/atl-bet-data/review.md`; what we did with
each finding is in `response.md` next to it). SS3 rebuild in progress.

## Sources

| Short name | Source |
|---|---|
| DP | *Report of the 2025 bigeye tuna data preparatory meeting*, SCRS/2025/005 |
| SA | *Report of the 2025 bigeye tuna stock assessment meeting* (July 2025) |
| P151 | Urtizberea A., Lauretta M., Ortiz M., Kimoto A. et al. (2025), *Preliminary 2025 Stock Synthesis assessment model for bigeye tuna in the Atlantic Ocean*, Col. Vol. Sci. Pap. ICCAT 82(5), SCRS/2025/151. Its run "09_Francis" is the reference case of SA (SA p. 4) |
| P085 | Ortiz M., Kimoto A. (2025), *Review and preliminary analyses of size samples of Atlantic bigeye tuna*, Col. Vol. Sci. Pap. ICCAT 82(5), SCRS/2025/085. How the length samples were screened, and the fish measured by fishery and year |
| SA21 | *Report of the 2021 bigeye stock assessment meeting*, SCRS/2021/011, Col. Vol. Sci. Pap. ICCAT 78(2): 335-485. The 2025 model starts from its model |
| CATDIS | ICCAT Secretariat, catch by 5x5 degrees and quarter, `cdis5024-BET.csv` (file date 2026-01-29), downloaded 2026-12-25 |
| T2SZ | ICCAT Secretariat, Task 2 size samples, `t2sz_BET1950-2024.csv` (file date 2026-03-17), downloaded 2026-12-25 |

The PDFs and the raw ICCAT files are not committed; `scripts/00-download-iccat.r`
downloads the data files and checks that they are the same versions.

## Contents

| Path | What it is |
|---|---|
| `scripts/00-download-iccat.r` | Downloads CATDIS and T2SZ to a folder outside the repository |
| `scripts/01-extract-data.r` | Makes the tables below and checks them against the reports |
| `model-files/reference/iccat/catch-by-fleet.csv` | Catch (t) by year, quarter and fleet |
| `model-files/reference/iccat/length-comps.csv` | Fish measured by fleet, year, quarter and 4 cm bin: `n` as the authors have them, `n_corrected` corrected (A1 and "Data that ICCAT's file holds twice") |
| `model-files/reference/iccat/length-comp-weights.csv` | Francis weights (A6) |
| `model-files/reference/iccat/length-comps-check.csv` | Pooled lengths against P151 Figure 9 |
| `model-files/reference/reports/` | Tables copied from the reports (file names give the table) and figures digitised (`*-digitised.csv`) |

## Decisions

* 2026-12-25 (user): Atlantic bigeye goes through the same steps as South
  Atlantic albacore: data audit, independent review, SS3 rebuild with the lengths
  as published, comparison with the printed results; both before the bridges to
  opal.
* 2026-12-25 (user): the product is a **report-style vignette**; what opal lacks is
  a section of it, not a list of issues.

## How well the data are recovered

| Data | Check | Result |
|---|---|---|
| Catch by gear | SA Table 2, 1950-2023 | CATDIS is within 25 t in all years except purse seine in 2018 (77 t) and 2022, which ICCAT revised after the meeting: Senegal's purse seine rose by 4,382 t and its baitboat by 1,114 t, which we undo (A3) |
| Catch by fleet and quarter, 2017-2019 | SA21 Table 20, 59,919 t | (the assumed catch of 2020, spread with the shares of 2017-2019) longline fleets differ by 323 of 26,769 t in total, all fleets by 3,413 t (the surface catches were revised since 2021) |
| Catch by fleet | P151 Figure 2, measured by the reviewer | total within the reading error (about 50 t) in the ten years checked; fleet boundaries of 1990-2023 within 5-182 t on average |
| Fish measured by fleet and year | P085 Table 2 | for fleets 1-12, 188 of 416 fleet-years are exactly the sum of some of our quarters |
| Length samples used | P151 Figure 11, one dot per sample | fleet 2: the same 8 quarters; fleet 3: 44 samples, 48 dots, the same within the reading error of a quarter |
| Lengths by year | P151 Figure 1, digitised | three fleet-years of the figure are missing in our table: fleet 17 in 2023 (T2SZ has total length only), fleet 19 in 1973 (weights only), fleet 22 in 1980 (nothing) |
| Pooled lengths by fleet | P151 Figure 9, digitised | largest difference in a proportion 0.001-0.009 for 19 of 20 fleets, 0.011 for fleet 5 (beyond the 1.5 cm reading error of the figure); fleet 22 by eye |
| Indices | copied from P151 Tables 3-4 | joint longline 65 years, buoy 56 quarters |

## Printed settings of the reference case

SS3 3.30.23; one area, one sex, 1950-2023, four seasons, annual ages 0-10+;
recruits settle in January, April, July and October (P151, Table 5). 22 fleets (SA
Table 4). M: Lorenzen, 0.32 averaged over ages 4-10. Growth: Richards, L-infinity
178.6 cm, K 0.42, Richards coefficient 0.00034, 57.6 cm at the lower reference age,
CV of length at age 0.1 (young) and 0.067 (old). Weight 2.396e-5 L^2.9774 (DP p. 11).
Maturity 0, 0.5 and 1 at successive ages (A5). Beverton-Holt, steepness 0.8,
sigma_R 0.4; recruitment deviations 1974-2022 with a bias-adjustment ramp. Joint
longline index of 1959-2023 on fleet 11, in numbers (DP Table 6), with a step in
catchability in 1979 (x 1.73) and lambda 10; echosounder-buoy index (juveniles) with the selectivity of fleet 4;
the index of purse seine sets on floating objects is only in a sensitivity run.
Lengths in 4 cm bins, 20-220 cm; input N is ln(n), then Francis weights.
Selectivity at length: cubic splines (fleets 1-6, 17, 22), double normal (7-13, 16,
18-20), logistic (14, 15), fleet 21 like 18. Time blocks 2008-2023 (fleet 3) and
2009-2023 (fleet 6), random walk 2013-2023 in two parameters of fleet 8.

## Targets

P151 Tables 1 and 5: total negative log-likelihood 4,225.4; 171 parameters; ln R0
10.73 (SE 0.018). P151 Table 6: virgin SSB 1.31 million t (SE 25,900), virgin
recruitment 45.7 million, SSB, recruitment and the exploitation rate relative to
MSY by year. P151 Table 1 also has the likelihoods of runs with other M,
steepness and indices. **No status relative to MSY is printed for the
reference case alone:** SSB2023/SSBMSY 1.23, F2023/FMSY 0.59 and MSY 86,030 t (SA)
are medians of the 18-model uncertainty grid, which is out of scope here.

**P151 Table 6 has misplaced rows.** Read as printed, the exploitation rate does
not follow the catch. In our reading:

* F relative to MSY: rows 1950-2011 are right; rows 2012-2021 hold 2014-2023; the
  values of 2012-2013 are lost. P151 Figure 12 shows the series as we read it, with
  about 0.84 and 0.78 for the lost years.
* Recruitment: rows 1950-2011 start with SS3's "virgin" and "initial" values, so row
  y holds year y - 2 (the deviations start in row 1976, but in 1974 in the model);
  rows 2012-2023 are right; 2010-2011 are lost.
* SSB: all rows are right (start of the year).

The recruitment and SSB readings are confirmed by the deviations of P151 Figure 13
(digitised, `recdevs-scrs151-fig13-digitised.csv`): with them the printed
recruitment, SSB, R0 and deviations fit the Beverton-Holt curve within 0.3%
every year. What is left over is the bias adjustment of recruitment, which is not
printed: 0.93 in 1974, 0.987 (rounded) from 1978 to 2021 and 0.915 in 2022.

`results-scrs151-table6.csv` keeps the values as printed; the comparison uses the
rows as read here.

## Assumptions

| # | Not printed, or in conflict | What we use | Reason | Weight |
|---|---|---|---|---|
| A1 | How ICCAT's size classes map to 4 cm bins | the class label as the length, whatever limit it names (`n`); `n_corrected` has them corrected | reproduces P151 Figure 9: for Japan's longline fleets the largest difference in a proportion is 0.001-0.004, against 0.003-0.008 corrected. Matters for Japan (2 and 5 cm classes labelled by the upper limit) and part of the other longline | medium |
| A2 | Limits of the areas north, tropics, south | read from SA21 Figure 3, applied to the centre of the 5x5 square | reproduces the longline catch shares of SA21 Table 20. Baitboats south of 10N are all in fleet 6 (DP Table 8 puts those of the southern area in fleet 9): Table 20 and P151 Figure 1 need it | low |
| A3 | Total catch by year: P151 Table 6 differs from SA Table 2 by -686 to +2,368 t in ten years | SA Table 2; in 2022 Senegal's catch as in DP Table 1 | P151 Figure 2 draws SA Table 2 in all ten years, so that is the catch the model used | low |
| A4 | Purse seine sets of unknown school type; "other" gears | fleet 3; fleet 16 = USA, Canada and St Helena, fleet 22 = the rest without Brazil | SA21 Table 20 | low |
| A5 | Maturity: P151 p. 2 has 50% at age 4, SA21 p. 340 at age 3, both "unchanged" | 0, 0, 0, 0.5, 1 for ages 0-4 | with SS3's Lorenzen M of 0.32 it gives 28.62 kg of SSB0 per recruit, printed 28.65; 50% at age 4 gives 24.8. The printed SE of SSB first rises in 1977, when the first estimated cohort is age 3 | settled |
| A12 | M: the median curve of P151 Figure 5 averages 0.302 over ages 4-10, not 0.32 | SS3's Lorenzen M with a mean of 0.32 | as printed, and SSB0 per recruit fits (A5) | low |
| A13 | Brazil's longline in the tropics: SA21 has it in fleet 19 | fleet 20, catch and lengths | P151 Figure 2 shows the shift year by year (45,816 t in all); both fleets fit Figure 9 better | settled |
| A6 | Francis weights | sum of adjusted N (P151 Figure 9) divided by our sum of ln(n). Fleet 7 is not legible: estimated. Fleet 8 reads 1,070.8 (first digits partly hidden) | follows from the printed sums | medium |
| A7 | Which length samples were used | quarters with at least 50 fish (20 in fleet 16) of 20-300 cm, without outliers: CV, skewness and kurtosis within the central 95% of all samples, in the years of P151 Figure 1. Straight fork length or ICCAT's conversion to it. Left out by the authors: Ghana 1996-2008, South African baitboats, Chinese Taipei before 2007, several years of the other longline fleets | P085 p. 3 and Figure 10 print the rule and the limits. The upper limit of the CV is 0.465 here, printed 0.476: P151 Figure 11 shows no sample between 0.467 and 0.474 | low |
| A8 | Purse seine by school type | fleet 3 free schools only, fleet 2 all sets | P085 Table 2 and P151 Figure 11 | settled |
| A9 | US rod and reel: fish that were weighed or measured along the curve | weights to length with the length-weight relation (gutted weight x 1.16), curved length as it is | P151 Figure 9 | low |
| A10 | Knots of the splines, which knot values are estimated and what the others are | see the script | only the estimated values of three knots per fleet are printed. We estimate four of five knot values, the authors three: with the deviations of 2023 and 2024 this is why we have 181 parameters and they have 171 (8 spline fleets + 2) | medium |
| A11 | Month of the longline index; tail compression, constant added to the compositions, population length bins | see the script | not printed | medium |

"Weight" is our judgement of the effect on the comparison.

## Data that ICCAT's file holds twice

| Data | Fish | Copies |
|---|---|---|
| Japan longline 1978: 10x20 squares repeat the 5x10 squares | 58,446 | 26,440 |
| Japan longline 1977, the same | 42,859 | 1,787 |
| Japan baitboat 1978, the same | 6,820 | 2,686 |
| Venezuela purse seine 1994: samples of one month with identical counts | 55,707 | 27,116 |
| Venezuela purse seine 1995, the same | 28,150 | 14,039 |

The authors kept the Japanese longline copies: their numbers for 1978 (P085 Table
2) include them. They stay in `n` and are left out of `n_corrected`. The effect is
small, because the sample size is ln(n). Weights and lengths of the same fish
(USA, Canada: types WGT and WGT-SFL) are both in T2SZ; only one is used.

## Order of running

```
scripts/00-download-iccat.r   # ICCAT_RAW sets the folder (default: the R user cache)
scripts/01-extract-data.r
```

## Credits

Data: ICCAT Secretariat and the national scientists who report to it (Task 1 and
Task 2, CATDIS). ICCAT is acknowledged as the source under its data rules. Model:
the authors of SCRS/2025/151 and of the 2021 model it builds on; Stock Synthesis
(Methot and Wetzel 2013) and r4ss.
