# Case study: South Atlantic albacore

**This is not the ICCAT assessment.** It rebuilds, from published reports and
ICCAT's public data, the Stock Synthesis (SS3) reference model of South Atlantic
albacore (*Thunnus alalunga*) assessed in 2026, in order to test opal. Its model
runs are preliminary explorations and must not be used for management advice.
The advice is ICCAT's, in the reports cited below.

Status: data audit done and independently reviewed
(`orchestration/iccat-case-studies/prs/satl-alb-data/review.md`). SS3 model
rebuilt, compared with the printed results, bridged in seven steps and converted to opal
0.2.9001. **Report: `vignettes/satl-alb-ss3-to-opal.html` (and `.pdf`).**

## Sources

| Short name | Source |
|---|---|
| DP | *Report of the 2026 Atlantic albacore data preparatory meeting*, SCRS/2026/005 |
| SA | *Report of the 2026 Atlantic albacore stock assessment meeting*, SCRS/2026/010 |
| P156 | Kikuchi E., Mourato M., Hordyk A., Sant'Ana R., Kimoto A., Ortiz M., Cardoso L.G. (2026), *Preliminary Stock Synthesis assessment for South Atlantic albacore covering 1956-2024*, Col. Vol. Sci. Pap. ICCAT 83(3), SCRS/2026/156. It gives the set-up of the model; its scenario S05 is the reference model of SA |
| T1NC | ICCAT Secretariat, Task 1 nominal catch, `t1nc-20260129_ALL.xlsx`, downloaded 2026-12-25 |
| T2SZ | ICCAT Secretariat, Task 2 size samples, `t2sz_ALB1950-2024.csv` (file date 2026-03-17), downloaded 2026-12-25 |

The PDFs and the raw ICCAT files are not committed; `scripts/00-download-iccat.r`
downloads the data files and checks that they are the same versions.

## Contents

| Path | What it is |
|---|---|
| `scripts/00-download-iccat.r` | Downloads T1NC and T2SZ to a folder outside the repository |
| `scripts/01-extract-data.r` | Makes the tables below and checks them against the reports |
| `scripts/02-build-ss3-rebuild.r` | Writes and runs the rebuilt SS3 model, two index scenarios, sensitivities and jitter runs |
| `scripts/03-build-ss3-bridge.r` | The SS3 bridge: seven steps from the rebuilt model to one with opal's equations, and jitter runs of the last two |
| `scripts/04-convert-fit-satl-alb-opal.r` | Builds, checks and fits the opal models |
| `scripts/ss3-model-functions.r` | Writes and runs the SS3 models of scripts 02 and 03 |
| `model-files/ss3/00-rebuild*/` | SS3 inputs and outputs of the three rebuilt models |
| `model-files/ss3/01-*` to `07-*` | the same for the bridge steps |
| `model-files/opal/` | the fitted opal models |
| `vignettes/satl-alb-ss3-to-opal.*` | the report |
| `vignettes/data/satl-alb-ss3-rebuild-cache.rds` | Results of all runs |
| `model-files/reference/iccat/` | Catch by fleet, length compositions, Francis weights, indices |
| `model-files/reference/reports/` | Tables copied from the reports (DP Tables 4 and 9, SA Table 2, P156 Tables 3-4) and P156 Figure 4 digitised (random error about 0.002, up to 0.004 at the peaks; all values about 0.001 low, because the zero line was read from bins that hold a small added constant) |

## Decisions

* 2026-12-25 (user): the SS3 model is first rebuilt with the lengths **as
  published** (`length-comps.csv`) and checked against the printed results. The
  **first bridge step** then replaces them with the corrected lengths
  (`length-comps-corrected.csv`; A1 and A13). opal is built on the corrected data.
* 2026-12-25 (user): the product is a **report-style vignette**, like those of the
  other case studies. What opal lacks is a section of it, not a list of issues.
* 2026-12-25 (user): the opal models use the pre-release `v0.2.9001` (commit `c03ff47a`).
  It is installed in its own library, `/opt/opal-0.2.9001` (`OPAL_LIB` in script 04 if it is elsewhere).

## How well the data are recovered

| Data | Check | Result |
|---|---|---|
| Total catch | DP Table 4, 1956-2024 | within 1 t each year, except 2023 (public file 10 t higher) and 2024 (340 t higher). The assessment used the printed totals: their 2022-2024 mean is the 21,840 t of SA p. 6 |
| Catch by fleet | P156 Figure 2, digitised (error about 100 t) | all five fleets agree in all years, except fleet 3 in 1956 (figure about 1,050 t, T1NC 0) and fleet 2 in 2024 (the 340 t) |
| Initial catch, fleet 2 | 2,696.2 t (P156 p. 4) | 2,696.2 t |
| Years with lengths | P156 Figure 1, digitised | 206 of our 211 samples; five are not in the figure (fleets 2 and 3 in 1995, fleet 4 in 2023, fleet 5 in 1981 and 1999). None is missing |
| Pooled lengths by fleet | P156 Figure 4, digitised | largest difference 0.013 in a proportion |
| Lengths by year | P156 Figure 5, by eye (reviewer) | alike, except fleet 1 in 1991, 1994 and 1995 and fleet 3 in 2018 (one Belize record of 3,957 fish, all at 70 cm). The authors probably had another version of these data |
| Indices | copied from DP Table 9 | 164 values with CV |

## Printed settings of the reference model (S05)

SS3 3.30.23.1; one area, one sex, one season, 1956-2024 (P156 p. 7). Five fleets
(P156 Table 1). Growth: L-inf 121.24 cm, k 0.238, t0 -0.891, CV of length at age
0.125 for young and old fish (P156 Table 2, p. 6). Weight 1.3718e-5 L^3.0973 (DP
Table 3). M 0.36 at age 11, Lorenzen form (P156 p. 6). Maturity 50% at age 5,
100% at age 6. Beverton-Holt, steepness 0.75, sigma_R 0.4. Main recruitment
deviations 1970-2020, early ones from 10 years before (P156 p. 7). Catch CV 0.01
and an initial catch of 2,696.2 t for fleet 2 (P156 p. 4). Double-normal
selectivity at length for fleets 1-4, logistic for fleet 5. Length bins of 5 cm,
15-160 cm; samples under 250 fish left out; input N is ln(n), then Francis
weights. Index CVs raised to at least 0.2. Longline indices are in numbers,
the South African baitboat index in weight (DP Table 9); each index has the
selectivity of its fleet (P156 Figure 11). Fecundity proportional to weight (P156
p. 7); maximum age 15 (DP p. 4).

## Targets

Reference model (P156 Table 3, S05): total negative log-likelihood 218.2; SSB0
119,080 t (SE 3,343); SSB2024 22,885 t (6,803); SSB2024/SSBMSY 0.94 (0.26);
F2024/FMSY 0.90 (0.18); MSY 24,333 t (583). Without the Brazil-Uruguay index
(P156 Table 4): 240.1; 123,532 t; 32,494 t; 1.29; 0.73; 25,148 t. (SA p. 6 prints
0.77 for F2024/FMSY of this run.) Without Chinese Taipei's late index (SA p. 6):
SSB2024/SSBMSY 0.43, F2024/FMSY 1.35. SA Table 2 has the yearly status.

## Assumptions

| # | Not printed, or in conflict | What we use | Reason | Weight |
|---|---|---|---|---|
| A1 | How ICCAT's size classes map to 5 cm bins | the class label as the length, whether it names the lower limit, centre or upper limit (`n`). A corrected version is in `n_class_limits` | reproduces P156 Figure 4 (largest difference 0.013, against 0.051 for the corrected version). It shifts part of the fish by up to one class: fleets 2, 3 and 5 are affected | **high, with A13; decided, see Decisions** |
| A2 | Bias adjustment of recruitment, end of the early and late deviations, F method, start values, priors and phases of selectivity, constant added to the compositions (about 0.001 by P156 Figure 4), form of the maturity curve, plus group | start values and phases ours. Bias adjustment rises over 1955-1975, falls over 2018-2023, at most 0.45. Main deviations to 2020 as printed (SA Figure 11 looks like 2022), later ones "late". F method 3; plus group at 15. F as catch over biomass of ages 1+ | only the 0.45 was tuned, to SSB0; r4ss, given the rebuilt model, recommends 0.45 by itself. The F definition is the one that follows the printed yearly F/FMSY | medium: 113,000-124,000 t in SSB0, little in status |
| A3 | Which double-normal parameters are estimated | peak, width of the plateau, both slopes, final level; initial level fixed at about 0 | P156 p. 7 ("all estimated") and Figure 11, where the curves end at 0.43, 0.09, 0.21 and 0.18 for fleets 1-4 | low |
| A4 | Francis weights | sum of adjusted N (P156 Figure 4) divided by our sum of ln(n): 1.03, 0.61, 1.08, 0.87, 1.21 | follows from the printed sums | medium |
| A5 | Five samples that T2SZ has and P156 Figure 1 does not | left out (`in_paper` is FALSE) | rebuild of the published model | low |
| A6 | 1956 catch of fleet 3 in P156 Figure 2 (about 1,050 t) | 0 | DP Table 4 (21 t in 1956, all fleets) and T1NC have none; likely an input slip | low |
| A7 | Total catch 2023 and 2024 | DP Table 4; difference taken from fleet 2 | P156 Figure 2 shows it there | low |
| A8 | Brazil's "surface" catch (0-143 t, 1977-1988) | fleet 5 | P156 Table 1 says fleet 3, its Figure 2 shows fleet 5 | low |
| A9 | Records that are not straight fork length | Korean weights (class label, as in A1) converted with the length-weight relation; US weights as ICCAT converted them; first dorsal lengths of Uruguay (13,026 fish, 1983-1988 and 2013) and about 350 other fish left out | the only 1973 fish of fleet 1 are Korean weights, and P156 has that year. With the dorsal lengths as they are, fleet 3 fits Figure 4 worse | low |
| A10 | Reference age of M | 11 years | P156 p. 6. DP Table 1 has the mean over ages 6-10 | medium |
| A11 | Years of the later Japanese index | 1979-2007 | DP Table 9 and P156 Table 1; DP Table 11 has "1979-2017" | low |
| A13 | Fish that ICCAT's file holds twice: South Africa's baitboat samples of 1985-1988 again as gear "unclassified" (16,509 fish, 63-100% of fleet 3 in those years), and those of 1994-1999 again in 2 cm classes (about 30,200 fish, fleet 4) | kept in `length-comps.csv`; counted once in `length-comps-corrected.csv`, which also respects the class limits (A1) | P156 kept the first kind (small fish in fleet 3 in Figure 5); for the second it cannot be seen | **high; decided, see Decisions** |
| A14 | Size samples of "Mixed flags (KR+PA)", 9,235 fish, 1975-1987 | fleet 2 | no report names them; without them fleet 2 would lack years that P156 Figure 1 shows | low |
| A12 | SSB: both sexes or females only, and the date of SSB in SA Table 2 | both sexes; the printed yearly SSB is taken as end of year, SS3's value for the next 1 January | in a trial run SSB0 is 124,088 t for both sexes and half of it for females (printed: 119,080 t). P156 p. 7 says "female", SA Figure 19 "at the end of each year". Our SSB of the next 1 January follows SA Table 2 (mean difference 5%), that of the same year does not (13%). Whether P156's "SSB2024" is start or end of year stays open | medium |

## Order of running

```
scripts/00-download-iccat.r   # ICCAT_RAW sets the folder (default: the R user cache)
scripts/01-extract-data.r
scripts/02-build-ss3-rebuild.r   # about 10 minutes on 4 cores
scripts/03-build-ss3-bridge.r    # about 10 minutes
scripts/04-convert-fit-satl-alb-opal.r   # about 3 minutes; needs opal 0.2.9001
../../shared/benchmark/benchmark-ss3-opal.r satl-alb   # speed and memory; about 10 minutes, on an idle machine
quarto render vignettes/satl-alb-ss3-to-opal.qmd
```

## The rebuilt model against the printed results

Standard errors in brackets. "End of year" is SS3's value for the start of the
next year (A12).

| | Rebuilt | Printed (P156, SA) |
|---|---|---|
| **Reference model (S05)** | | |
| SSB0 (t) | 119,446 (3,518) | 119,080 (3,343) |
| MSY (t) | 24,337 (566) | 24,333 (583) |
| F2024/FMSY | 0.89 (0.16) | 0.90 (0.18) |
| SSB2024/SSBMSY, start / end of year | 0.99 (0.29) / 0.96 (0.28) | 0.94 (0.26) |
| SSB2024 (t), start / end of year | 24,139 / 23,491 | 22,885 (6,803) |
| ln R0 | 10.73 | 10.81 |
| Index RMSE; mean length RMSE | 27.4%; 5.6% | 27.6%; 5.7% |
| Total negative log-likelihood | 240.8 | 218.2 |
| **Without the Chinese Taipei index of 1981-2024** | | |
| SSB2024/SSBMSY, start / end; F2024/FMSY | 0.43 / 0.40; 1.36 | 0.43; 1.35 |
| **Without the Brazil-Uruguay index** | | |
| SSB0; MSY (t) | 126,023; 25,515 | 123,532; 25,148 |
| SSB2024/SSBMSY, start / end; F2024/FMSY | 1.48 / 1.42; 0.72 | 1.29; 0.73 |
| Index RMSE | 21.1% | 20.9% |

By year (SA Table 2, 1957-2024) all 68 values of SSB/SSBMSY (end of year) and of
F/FMSY lie inside the printed 95% intervals. The mean absolute difference is 5% for
SSB/SSBMSY and 3% for F/FMSY (4% and 2% from 1971).

What still differs, and why as far as we know:

* **Total likelihood, 22.6 units higher.** Its level depends on settings that are
  not printed: the constant added to the compositions, tail compression and the
  bias adjustment move it by 17 to 26 units and hardly move the results (next
  table). Leaving out the Brazil-Uruguay index changes it by 20.8 units,
  printed 21.9.
* **ln R0, 0.08 lower.** SSB0 per recruit is higher than the printed one by the
  same factor (1.08-1.09) in every growth and M scenario of P156 whose R0 can be
  read (Figures 17, B8 and C7). The simplest
  explanation is that the authors' weights at length are about 8% lower than the
  printed parameters give (MSY per recruit differs by the same factor). An exponent of 3.0793 instead of the
  printed 3.0973 (two digits exchanged) would explain it; that is a guess. It
  changes R0 only, not SSB0, MSY or status, so we keep the printed value.
* **1957-1970, SSB/SSBMSY 7% higher.** The printed SSB starts at about 85% of SSB0,
  ours at 93%. An initial F of 0.065 instead of the estimated 0.030 removes about
  40% of the difference in 1957 and leaves 2024 as it is.
* **Selectivity of fleets 1-4.** The printed curves drop more abruptly at the right
  of the peak (final levels 0.43, 0.09, 0.21, 0.18; ours 0.38, 0.06, 0.19, 0.14).
  The data say little about this: the widths of the plateaus are not estimable.
* **Run without the Brazil-Uruguay index, more optimistic** (1.42-1.48 against
  1.29), about half a standard error.

### Settings that are not printed, one at a time

| Change | NLL | SSB0 (t) | SSB2024/SSBMSY, start of year | F2024/FMSY | MSY (t) |
|---|---|---|---|---|---|
| Rebuilt model | 240.8 | 119,446 | 0.99 | 0.89 | 24,337 |
| Weight exponent 3.0793 | 240.8 | 119,126 | 0.99 | 0.89 | 24,341 |
| Population length bins 5 cm, not 1 cm | 241.9 | 118,901 | 0.98 | 0.90 | 24,322 |
| Spawning in month 12, not 1 | 243.7 | 103,831 | 1.13 | 0.85 | 24,617 |
| Main deviations to 2022, not 2020 | 240.7 | 118,546 | 0.99 | 0.91 | 24,158 |
| No bias adjustment | 263.0 | 113,353 | 0.98 | 0.93 | 23,136 |
| Bias adjustment to 0.8, not 0.45 | 223.6 | 124,445 | 1.00 | 0.87 | 25,325 |
| Initial F fixed at 0.065 | 240.9 | 119,370 | 0.98 | 0.90 | 24,328 |
| No tail compression, constant 0.0001 | 267.0 | 119,170 | 0.97 | 0.91 | 24,299 |
| 1,050 t for fleet 3 in 1956 (A6) | 240.8 | 119,443 | 0.99 | 0.90 | 24,337 |
| All 211 length samples (A5) | 260.5 | 119,074 | 0.95 | 0.91 | 24,289 |
| Corrected lengths (A1, A13): the first bridge step | 212.1 | 121,340 | 1.11 | 0.84 | 24,632 |

Likelihoods of different data cannot be compared with each other.

Jitter: of 11 different runs with start values moved by 10%, 9 return to the same minimum
and 2 stop 0.05 units above it, with SSB2024/SSBMSY 0.95 and F2024/FMSY 0.91. The
likelihood is therefore flat enough that status in 2024 is loose by about 0.04.

### A last round of tuning

On 2026-12-25 we tried eight more settings that are not printed, one at a time (runs not
kept). None brings the model nearer to the printed results as a whole, so the rebuilt model
stays as it is.

| Change | NLL | What it does |
|---|---|---|
| Bias-adjustment ramp recommended by r4ss | 240.5 | nothing visible |
| Population length bins 2.5 cm | 241.1 | nothing visible |
| Constant in the compositions 0.01 | 132.8 | only the level of the likelihood |
| Tail compression 0.001, or off | 241.8, 234.3 | nothing visible |
| Early deviations from 1955 | 240.3 | SSB/SSBMSY of 1965 2.50, nearer to the printed 2.14 (other runs 2.8-2.9), status in 2024 0.95; but P156 prints 1960 as the first year |
| Deviations that need not sum to zero | 240.5 | SSB0 111,960 t and MSY 22,871 t, further away |
| Initial catch of fleet 2 fitted loosely | 240.7 | nothing visible |

In all but the run without the sum-to-zero rule, SSB0 is 118,950-119,850 t, MSY 24,284-24,422 t and
SSB2024/SSBMSY 0.95-1.00.

## The bridge and the opal models

| Model | SSB0 (t) | SSB2024 (t) | SSB2024/SSBMSY | MSY (t) |
|---|---|---|---|---|
| SS3 00, rebuilt | 119,446 | 24,139 | 0.99 | 24,337 |
| SS3 06, all steps but selectivity | 112,420 | 29,060 | 1.20 | 23,923 |
| SS3 07, selectivity by age | 148,426 | 49,042 | 1.43 | 26,374 |
| opal O1, fitted to the same model as 07 | 149,570 | 50,353 | 1.45 | 26,576 |
| opal O3, selectivity by length as in 06 | 163,806 | 69,674 | - | - |
| opal O3a, O3 with SS3's harvest limit (a test) | 147,606 | 53,460 | - | - |
| opal O3L, O3 with the curve by length kept (a test) | 114,376 | 31,145 | - | - |
| opal O3La, both (a test) | 112,585 | 29,234 | - | - |

At the estimates of step 07 opal gives SS3's spawning biomass within 0.4% (0.1% from
1970). With selectivity by length opal gives 41 kt more in 2024 than SS3 step 06. Most of this seems to come
from opal's use of one selectivity per age for the lengths and the weight of the catch, which ignores
that a fleet takes the larger or the smaller fish of an age: with the curve by length kept, a change in memory
(`shared/ss3-to-opal/opal-test-variants.R`), opal gives 31 kt, and 29 kt with SS3's harvest limit too. The report
describes both differences in detail ("Two differences examined"). O3 and O3a have no MSY: their yield still
rises at the highest harvest rate opal allows.

From step 06 on SS3's penalty on leaving out catch has a weight of 1,000 (our assumption), because opal
always takes the whole catch. With SS3's weight of 1, step 07 gives 42 kt in 2024 but leaves out up to
half of a fleet's catch in a year, and step 06 has solutions near 13 kt that also leave out catch. Also
our assumption: selectivity by age with ln(width) of at least -1 and no plateau.

The case study was reviewed independently on 2026-12-25
(`orchestration/iccat-case-studies/prs/satl-alb-bridge/review.md`; what we did with each finding is in
`response.md` next to it).
