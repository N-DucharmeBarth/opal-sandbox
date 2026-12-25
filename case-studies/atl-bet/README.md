# Case study: Atlantic bigeye tuna

**This is not the ICCAT assessment.** It rebuilds, from published reports and
ICCAT's public data, the Stock Synthesis (SS3) reference case of Atlantic bigeye
tuna (*Thunnus obesus*) of the July 2025 assessment meeting, in order to test
opal. Its model runs are preliminary explorations and must not be used for
management advice. The advice is ICCAT's, in the reports cited below.

Status: data extracted and checked against the reports; SS3 rebuild in progress.

## Sources

| Short name | Source |
|---|---|
| DP | *Report of the 2025 bigeye tuna data preparatory meeting*, SCRS/2025/005 |
| SA | *Report of the 2025 bigeye tuna stock assessment meeting* (July 2025) |
| P151 | Urtizberea A., Lauretta M., Ortiz M., Kimoto A. et al. (2025), *Preliminary 2025 Stock Synthesis assessment model for bigeye tuna in the Atlantic Ocean*, Col. Vol. Sci. Pap. ICCAT 82(5), SCRS/2025/151. Its run "09_Francis" is the reference case of SA (SA p. 4) |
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
| `model-files/reference/iccat/length-comps.csv` | Fish measured by fleet, year, quarter and 4 cm bin: `n` as the authors have them, `n_class_limits` with the limits of ICCAT's size classes respected (A1) |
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
| Catch by gear | SA Table 2, 1950-2023 | CATDIS is within 25 t in all years except purse seine in 2018 (77 t) and 2022, which ICCAT revised after the meeting (purse seine 22,205 t, printed 17,823 t; baitboat 7,975 t, printed 6,861 t). Our table is scaled to the reports (A3) |
| Catch by fleet and quarter, 2017-2019 | SA21 Table 20, 59,919 t | longline fleets differ by 323 of 26,769 t in total, all fleets by 3,413 t (the surface catches were revised since 2021) |
| Lengths by year | P151 Figure 1, digitised | all fleet-years of the figure are in T2SZ; nine have no quarter with 50 fish (fleet 16: 20) |
| Pooled lengths by fleet | P151 Figure 9, digitised | largest difference in a proportion 0.001-0.009 for 17 of 20 fleets, 0.017 for fleets 2 and 13, 0.028 for fleet 3; fleet 22 by eye |
| Indices | copied from P151 Tables 3-4 | joint longline 65 years, buoy 56 quarters |

## Printed settings of the reference case

SS3 3.30.23; one area, one sex, 1950-2023, four seasons, annual ages 0-10+;
recruits settle in January, April, July and October (P151, Table 5). 22 fleets (SA
Table 4). M: Lorenzen, 0.32 averaged over ages 4-10. Growth: Richards, L-infinity
178.6 cm, K 0.42, Richards coefficient 0.00034, 57.6 cm at the lower reference age,
CV of length 0.1 (young) and 0.067 (old). Weight 2.396e-5 L^2.9774 (DP p. 11).
Maturity 0, 0.5 and 1 at successive ages (A5). Beverton-Holt, steepness 0.8,
sigma_R 0.4; recruitment deviations 1974-2022 with a bias-adjustment ramp. Joint
longline index of 1959-2023 on fleet 11 with a step in catchability in 1979 and
lambda 10; echosounder-buoy index (juveniles) with the selectivity of fleet 4;
the index of purse seine sets on floating objects is only in a sensitivity run.
Lengths in 4 cm bins, 20-220 cm; input N is ln(n), then Francis weights.
Selectivity at length: cubic splines (fleets 1-6, 17, 22), double normal (7-13, 16,
18-20), logistic (14, 15), fleet 21 like 18. Time blocks 2008-2023 (fleet 3) and
2009-2023 (fleet 6), random walk 2013-2023 in two parameters of fleet 8.

## Targets

P151 Table 3 and 5: total negative log-likelihood 4,225.4; 171 parameters; ln R0
10.73 (SE 0.018). P151 Table 6: virgin SSB 1.31 million t (SE 25,900), virgin
recruitment 45.7 million, SSB, recruitment and the exploitation rate relative to
MSY by year. P151 Table 3 also has the likelihoods of runs with other M,
steepness and indices. **No status relative to MSY is printed for the
reference case alone:** SSB2023/SSBMSY 1.23, F2023/FMSY 0.59 and MSY 86,030 t (SA)
are medians of the 27-model uncertainty grid, which is out of scope here.

**P151 Table 6 has misplaced rows.** Read as printed, the exploitation rate does
not follow the catch. In our reading:

* F relative to MSY: rows 1950-2011 are right; rows 2012-2021 hold 2014-2023; the
  values of 2012-2013 are lost.
* Recruitment: rows 1950-2011 start with SS3's "virgin" and "initial" values, so row
  y holds year y - 2 (the deviations start in row 1976, but in 1974 in the model);
  rows 2012-2023 are right; 2010-2011 are lost.
* SSB: row y holds SS3's value for the start of year y + 1.

`results-scrs151-table6.csv` keeps the values as printed; the comparison uses the
rows as read here.

## Assumptions

| # | Not printed, or in conflict | What we use | Reason | Weight |
|---|---|---|---|---|
| A1 | How ICCAT's size classes map to 4 cm bins | the class label as the length, whatever limit it names (`n`); `n_class_limits` has them corrected | reproduces P151 Figure 9: for Japan's longline fleets the largest difference in a proportion is 0.001-0.004, against 0.003-0.008 corrected. Matters for Japan (2 and 5 cm classes labelled by the upper limit) and part of the other longline | medium |
| A2 | Limits of the areas north, tropics, south | read from SA21 Figure 3, applied to the centre of the 5x5 square | reproduces the longline catch shares of SA21 Table 20. Baitboats south of 10N are all in fleet 6 (DP Table 8 puts those of the southern area in fleet 9): Table 20 and P151 Figure 1 need it | low |
| A3 | Total catch by year: P151 Table 6 differs from SA Table 2 by -686 to +2,368 t in ten years | gears scaled to SA Table 2, then all fleets to P151 Table 6 | that is the catch the model used | low |
| A4 | Purse seine sets of unknown school type; "other" gears | fleet 3; fleet 16 = USA, Canada and St Helena, fleet 22 = the rest without Brazil | SA21 Table 20 | low |
| A5 | Age at 50% maturity: 0.5 at age 4 by the tables | tested against the printed SSB0 per recruit (28.65 kg) | see the rebuild | medium |
| A6 | Francis weights | sum of adjusted N (P151 Figure 9) divided by our sum of ln(n). Fleet 7 is not legible: estimated. Fleet 8 reads 1,070.8 (first digits partly hidden) | follows from the printed sums | medium |
| A7 | Which length samples were used | quarters with at least 50 fish (20 in fleet 16) in the years of P151 Figure 1; straight fork length or ICCAT's conversion to it. Left out by the authors: Ghana 1996-2008, South African baitboats, Chinese Taipei before 2007, several years of the other longline fleets | SA21 p. 337-338, P151 Figures 1 and 9 | medium |
| A8 | Lengths of purse seine by school type | fleet 3 free schools only, fleet 2 floating objects only | P151 Figure 9 fits better than with all sets | low |
| A9 | US rod and reel: fish that were weighed or measured along the curve | weights to length with the length-weight relation (gutted weight x 1.16), curved length as it is | P151 Figure 9 | low |
| A10 | Knots of the splines, which knot values are estimated and what the others are | see the script | only the estimated values of three knots per fleet are printed | medium |
| A11 | Month of the longline index; end points and maximum of the bias-adjustment ramp; tail compression, constant added to the compositions, population length bins | see the script | not printed | medium |

"Weight" is our judgement of the effect on the comparison.

## Data that ICCAT's file holds twice

Weights and lengths of the same fish (USA, Canada: types WGT and WGT-SFL) are both
in T2SZ; only one is used. Japan's baitboat fish of 1978 (2,686) are listed in two
square sizes. No large duplicates like those of South Atlantic albacore were
found.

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
