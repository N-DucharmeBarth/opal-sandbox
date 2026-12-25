# Case study: South Atlantic albacore

**This is not the ICCAT assessment.** It rebuilds, from published reports and
ICCAT's public data, the Stock Synthesis (SS3) reference model of South Atlantic
albacore (*Thunnus alalunga*) assessed in 2026, in order to test opal. Its model
runs are preliminary explorations and must not be used for management advice.
The advice is ICCAT's, in the reports cited below.

Status: data audit done and independently reviewed
(`orchestration/iccat-case-studies/prs/satl-alb-data/review.md`). No model yet.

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
| `model-files/reference/iccat/` | Catch by fleet, length compositions, Francis weights, indices |
| `model-files/reference/reports/` | Tables copied from the reports (DP Tables 4 and 9, SA Table 2, P156 Tables 3-4) and P156 Figure 4 digitised (random error about 0.002, up to 0.004 at the peaks; all values about 0.001 low, because the zero line was read from bins that hold a small added constant) |

## Decisions

* 2026-12-25 (user): the SS3 model is first rebuilt with the lengths **as
  published** (`length-comps.csv`) and checked against the printed results. The
  **first bridge step** then replaces them with the corrected lengths
  (`length-comps-corrected.csv`; A1 and A13). opal is built on the corrected data.
* 2026-12-25 (user): the product is a **report-style vignette**, like those of the
  other case studies. What opal lacks is a section of it, not a list of issues.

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
| A2 | Bias adjustment of recruitment, end of the early and late deviations, F method, start values, priors and phases of selectivity, constant added to the compositions (about 0.001 by P156 Figure 4), form of the maturity curve, plus group | set in the SS3 step, chosen with the printed likelihood, SSB0 and SE as targets | not printed | **high**; step 2 |
| A3 | Which double-normal parameters are estimated | peak, width of the plateau, both slopes, final level; initial level fixed at about 0 | P156 p. 7 ("all estimated") and Figure 11, where the curves end at 0.43, 0.09, 0.21 and 0.18 for fleets 1-4 | medium; step 2 |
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
| A12 | SSB: both sexes or females only, and the date of SSB in SA Table 2 | both sexes; date to be settled in step 2 | in a trial run SSB0 is 124,088 t for both sexes and half of it for females (printed: 119,080 t). P156 p. 7 says "female", SA Figure 19 "at the end of each year", and SA Table 2 starts in 1957 | medium |

## Order of running

```
scripts/00-download-iccat.r   # ICCAT_RAW sets the folder (default: the R user cache)
scripts/01-extract-data.r
```

## Trial runs of 2026-12-25

A first SS3 set-up, not tuned (bias adjustment and starting values are guesses)
and not kept, to see what the choice in A1 and A13 does. Francis weights as in A4.

| Lengths | Total likelihood | SSB0 (t) | SSB2024/SSBMSY | F2024/FMSY | MSY (t) |
|---|---|---|---|---|---|
| P156, S05 (printed) | 218.2 | 119,080 | 0.94 | 0.90 | 24,333 |
| as published | 224.3 | 124,088 | 0.99 | 0.84 | 25,272 |
| class limits respected | 211.2 | 124,034 | 1.00 | 0.84 | 25,232 |
| class limits, and fish counted once | 195.5 | 126,272 | 1.10 | 0.77 | 25,623 |

Likelihoods of different data cannot be compared with each other.
