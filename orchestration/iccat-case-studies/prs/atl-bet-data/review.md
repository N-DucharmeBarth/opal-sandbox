# Independent review: Atlantic bigeye tuna input data

Reviewed 2026-12-25: `case-studies/atl-bet` at commit d703444f (tables, scripts 00 and 01,
README) against SA, DP, P151 (SCRS/2025/151), SA21 and the raw CATDIS and T2SZ files
(short names as in the README). The README was edited while I worked (SSB rows, bias
adjustment, lost F values); I note below what that edit already settles.

**Result: 2 blockers, 9 should-fix, 7 minor.** The committed tables do what the script
says and the copied tables have no errors. The blockers are choices about which data the
model used. The figures of P151 (2, 11 and 13) settle them and were not used before.

"TV" is half the sum of absolute differences between two sets of proportions. For
Figure 9 both sides are scaled to sum to 1.

## Blockers

### B1. The model used the catch of SA Table 2, not the "reported catch" of P151 Table 6 (A3)

P151 Figure 2 draws the landings of the model as stacked bars. I measured the bar tops
in the embedded image (1 pixel = 182 t; the spread against known years is 54 t):

| Year | Figure 2 | SA Table 2 | P151 Table 6 |
|---|---|---|---|
| 2003 | 88,297 | 88,282 | 87,596 |
| 2010 | 75,714 | 75,750 | 76,074 |
| 2011 | 76,443 | 76,492 | 76,749 |
| 2015 | 79,543 | 79,563 | 80,000 |
| 2016 | 79,179 | 79,190 | 79,897 |
| 2017 | 78,267 | 78,252 | 78,665 |
| 2018 | 72,613 | 72,599 | 73,077 |
| 2019 | 74,984 | 74,905 | 75,384 |
| 2020 | 57,477 | 57,554 | 57,971 |
| 2023 | 59,300 | 59,226 | 61,594 |

In all ten years the bar is SA Table 2. The script scales every fleet to Table 6, so
all fleets are 4.0% too high in 2023 and 0.8% too low in 2003.
**Fix:** drop the scaling to Table 6 and correct A3 ("that is the catch the model
used" is wrong).

### B2. Brazil's tropical longline is in fleet 20 (LL Other South), not fleet 19

Figure 2 gives the catch of each fleet from the lines between the colours. All
boundaries of 1990-2023 agree with our catch to 5-182 t on average, except the one
between fleets 19 and 20, which is 1,057 t off. The gap is Brazil's longline catch in
the tropical area, year by year:

| | 1995 | 1999 | 2002 | 2010 | 2012 | 2015 | 2018 | 2020 | 2022 |
|---|---|---|---|---|---|---|---|---|---|
| gap (t) | 1,636 | 1,834 | 1,475 | 1,061 | 762 | 2,427 | 1,558 | 1,312 | 2,624 |
| Brazil LL, tropical (t) | 1,445 | 1,856 | 1,456 | 1,030 | 766 | 2,315 | 1,539 | 1,309 | 2,469 |

With Brazil in fleet 20 the mean error of that boundary falls to 108 t. The lengths say
the same: with Brazil's 15,548 tropical longline fish moved to fleet 20, TV against
Figure 9 falls from 0.067 to 0.035 for fleet 20 and from 0.054 to 0.043 for fleet 19.
The catch moved is 45,816 t in all, half as much again as the present fleet 20
(88,596 t). SA21 Table 20 does have it in the tropical fleet: this changed between 2021
and 2025, so agreement with Table 20 is no test of the 2025 fleets. No text states the change.
**Fix:** put Brazil's longline catch and lengths in fleet 20, recompute the weights
(sum of ln n: fleet 19 708.1 to 699.1, fleet 20 608.1 to 689.7) and add an assumption.

## Should fix

### S1. Not all quarters with 50 fish were used: P151 Figure 11 shows which ones (A7, A8)

Figure 11 has one dot per length sample. Fleet 2 has 8 dots, our table 16 samples. The
dots are at 1986 Q1, Q4; 1987 Q1, Q3; 1988 Q1, Q2, Q4; 1990 Q4. With only those:

| Fleet 2 | samples | TV to Figure 9 | sum of ln(n) |
|---|---|---|---|
| committed (floating objects) | 16 | 0.095 | 107.6 |
| 8 quarters, floating objects | 8 | 0.052 | 54.4 |
| 8 quarters, all school types | 8 | 0.045 | **55.6** |

The printed "Sum of N adj." is **55.6**, so the last row gives a weight of exactly 1.
Of the 12,870 ways to choose 8 of the 16 quarters, this is the only one that fits
Figure 9 this well. Hence fleet 2 uses all school types; A8 is wrong for it, and the
committed weight 0.517 should be 1.

Fleet 3 has the same problem: we have 106 samples, and the figure shows far fewer. It
has one clear dot in 2003, 2004, 2005, 2007, 2009, 2021 and 2023, where we use
two to four quarters. The 36 dots I could read well (free schools only) bring TV from
0.114 to 0.061; random subsets of a similar size (27) give 0.135 at the median and
0.091 at the 5% point. The weight of 0.243 is therefore too low, perhaps by half.
**Fix:** read the dots of fleet 3 by eye; use the eight quarters and all school types for
fleet 2; compare the number of dots for fleets 1, 13, 16, 17 and 22. SA21 p. 337 says
skewness, kurtosis and CV were used to drop outliers, which may be the reason.

### S2. Fish listed twice: Japan's longline of 1978 and Venezuela's purse seine of 1994-1995

README: only Japan's baitboat fish of 1978 are double, "no large duplicates". There are:

| Data | Fish | Listed twice |
|---|---|---|
| Japan longline 1978 (10x20 grid repeats 5x10) | 26,450 of 58,412 | 26,440 match by month and size class |
| Japan longline 1977 (same) | 1,787 | 1,787 |
| Japan baitboat 1978 (known) | 2,686 | 2,686 |
| Venezuela purse seine 1994 (pairs of strata, same month, identical counts) | 55,707 | 27,116 |
| Venezuela purse seine 1995 (same) | 28,150 | 14,039 |

For Japan the copy can land in another fleet, because a 10x20 square crosses the area
limits: fleet 12 has 3,658 fish on the 5x10 grid and 48 on the 10x20 grid; the rest
of the copies went to fleet 11 or 10. In 1978 Q4 fleet 11 falls from 10,925 to 4,340 fish
without the copies (TV of the quarter 0.045).
The effect on the fit is small, since N is ln(n) (0.7 per doubled quarter), and the
authors may have used both. Purse seine strata with identical counts are also common
in 2018-2023 in fleet 4 (Guatemala 2018: 3,723 of 5,890; Curaçao 2018: 3,975 of
8,389): probably one sample assigned to several squares.
**Fix:** correct the README section; drop the 10x20 copies of 1977-1978, or state that they
are kept as the authors may have.

### S3. The scaling of 2022 changes the wrong fleets

The later revision of 2022 is one flag, Senegal. DP Table 1 has Senegal purse seine
645 t and baitboat 92 t; CATDIS now has 5,027 and 1,206 t. The differences, 4,382 and
1,114 t, are exactly those between CATDIS and the printed gear totals. The script instead takes
20% off all purse seine and 14% off all baitboat fleets. Fleet 5 (Ghana) has 2,949 t
against 3,647 t in CATDIS and in Figure 2; fleet 9 is about 720 t too low and fleets 6
and 8 are too high.
**Fix:** scale only Senegal's rows of 2022, not the gears.

### S4. Maturity: 0.5 at age 3, not at age 4 (A5)

A5 says "0.5 at age 4 by the tables". The sources conflict:

- P151 p. 2: ages 0-3 immature, 50% at age 4, "unchanged from the previous assessment".
- SA21 p. 340 (the previous assessment): 0 at ages 0-2, **0.5 at age 3**, 1 from age 4.
- DP p. 11: unchanged; 50% at 100-110 cm.
- DP p. 12: M is averaged over ages 4-10 because these are "the ages in the model for
  which 100% maturity is assumed".

The printed results support age 3. The first estimated deviation is 1974. The SE of SSB
is flat to 1976 (25,500 t) and rises in 1977 (27,300 t), when that cohort is age 3. With
maturity starting at age 4 it could not change before 1978.
The test with the SSB0 per recruit (28.65 kg) cannot decide alone: in a simple
calculation, 0.5 at age 3 with mean M 0.32 (27.9 kg) and 0.5 at age 4 with M as in
P151 Figure 5 (29.2 kg) both come close.
**Fix:** use 0, 0, 0, 0.5, 1 for ages 0-4 and rewrite A5 with these page numbers.

### S5. M: P151 Figure 5 does not average 0.32

The digitised median curve is correct as a reading, but averages **0.302** over ages 4-10
(low 0.207 for 0.22, high 0.453 for 0.48: all three are 6% low). DP Figure 10 (p. 82),
the same curve, averages about 0.32 (age 0 1.31, age 1 0.635, age 10 0.29). The README
gives only "0.32 averaged over ages 4-10".
**Fix:** list the conflict as an assumption and test both.

### S6. The uncertainty grid has 18 models, not 27

SA p. 4 and p. 9 and DP Table 9: 3 M x 3 steepness x 2 juvenile indices = 18, weighted by M
(0.26, 0.32, 0.39). 27 was the 2021 grid. **Fix:** README, "Targets".

### S7. Printed settings the README says are missing or does not mention

- **SA21 Table 12 (p. 422)** has phase, bounds, initial value, prior mean and prior SD of
  every parameter of the 2021 model the 2025 model starts from. The prior SDs are 10% of
  the prior mean, and the prior mean is the initial value. In P151 Table 5 the SEs
  of the weakly informed "Normal" parameters are also 10% of the estimate (e.g.
  fleet 7 top: -12.16, SE 1.22), so the same rule held in 2025. Not cited anywhere.
- **Splines have 5 knots** (SA21 Table 5, DP Table 8: "5KCS"). A10 should say so.
- **P151 Figure 10** draws the selectivity of 2023 of every fleet: a check on the knots
  and on the values that are not printed. The curves go flat beyond the last knot at
  about 145 cm (fleets 1 and 6) and 160 cm (fleet 3).
- **Longline index in numbers:** DP Table 6 (p. 74), "indexing: Number". P151 Table 3 is
  its columns LL_R2_early (x 1.04) and LL_R2_allCPCs (x 1.05). The CVs are not DP's:
  scaled to a mean of 0.2 (early), and 0.20 flat from 1979. The month is not printed.
- **Catchability step:** `LnQ_base_..._ENV_mult` -0.07 in P151 Table 5 is an environmental
  link that multiplies ln q: -8.14 x exp(-0.07) = -7.59 from 1979, i.e. q x 1.73.
- **Catchability of the buoy index** is not among the parameters (P151 p. 4 counts two:
  the base and the link), so it was not estimated as a free parameter.
- **Buoy index CV:** 0.30 set by hand for season 1 of 2021-2023 (P151 p. 2).
- **Spawning biomass:** SA21 p. 340 and SA Table 6 call it "end of the year", but P151
  Table 6 behaves as start of year (see "Table 6"). Worth a line.

### S8. P151 Table 6: the reading of SSB was wrong in the reviewed README; F 2012-2013 are not lost

See the next section. The README edit made during this review corrects both.

### S9. Some small longline flags, and Japan's baitboats, were probably left out

SA p. 3: some size data "from several small fleets" with few, sporadic samples were
excluded from the LL Others fleets. TV against Figure 9 when a flag is dropped, one after
the other, with B2 applied:

| Fleet | TV before | Dropped | TV after |
|---|---|---|---|
| 19 | 0.043 | Belize, St Vincent, Namibia | 0.028 |
| 20 | 0.035 | Uruguay, Belize | 0.027 |
| 18 | 0.068 | mixed flags (KR+PA), St Vincent | 0.057, but then 1976-1977 have no sample although Figure 1 has them |
| 6 | 0.072 | Japan, then Brazil | 0.044, 0.035 |
| 9 | 0.047 | Venezuela | 0.031, but 2020 loses its sample |

Japan's baitboats are the strongest case. The flags were picked to fit the figure, so
this is a lead, not proof. **Fix:** test fleets 6, 19 and 20; keep the rest as a sensitivity.

## Table 6: my own reading

I worked from the numbers and P151 Figures 12, 13 and 15 before comparing with the README.

- **Exploitation rate:** agree. Figure 12, digitised, equals rows 1996-2011 to 0.002. For
  2012-2023 it gives 0.840, 0.776, 0.866, 0.923, 0.925, 0.909, 0.819, 0.788, 0.564, 0.430,
  0.531, 0.486. So rows 2012-2021 hold 2014-2023, rows 2022-2023 repeat 2014-2015, and
  the missing values are **2012 = 0.840 and 2013 = 0.776** (+-0.003). As a second check,
  SA Table 6 (F/FMSY of the grid) follows the shifted series and not the printed one.
- **Recruitment:** agree. Rows 1950-2011 hold year y - 2 (rows 1950-1951 are SS3's virgin
  and initial values), rows 2012-2023 are right, 2010-2011 are missing from the table;
  Figure 13 (deviations) with the stock-recruitment curve gives them.
- **SSB:** all rows are right, start of year y; not "start of year y + 1".
  (a) Figure 15, digitised, equals the printed row of the same year for all 74 years
  (within 5,000 t, which is rounding and pixel size). (b) Putting the recruitment of
  1958-1973 through the Beverton-Holt curve (h 0.8) gives the SSB of the same row with a mean
  error of -0.1%; one row up or down gives about 1.0%. (c) Falls in SSB follow the catch of the
  year before (largest in 1966 and 1972, after the high catches of 1965 and 1971).
- **Bias adjustment:** from the two curves of Figure 13 I get about 0.89 in 1974 and
  0.93-0.97 in the full period, with no fall before 2022 and none applied in 2023. This
  agrees with the README's new 0.93 / 0.987 / 0.915 within the pixel error (+-0.03).
  SA21 Figure 15 shows the 2021 ramp: 0.865 in 1974 to 0.965 from 1979.

## The early longline index (1959-1978)

It is in the reference model, although P151 p. 2 describes the index as "1979-2023":
Figure 1 draws it from 1959, Table 3 lists it, Table 5 has the link parameter that only
makes sense with two periods, SA p. 3 asks for a sensitivity run without it, and DP
p. 10 specifies it. The README is right. SA p. 2 corrects its origin to Japan-Brazil
(DP says Japan-US).

## Minor

1. README "Targets": "P151 Table 3 and 5: total negative log-likelihood". It is **P151
   Table 1** (or SA Table 3); P151 Table 3 is the longline index.
2. "All fleet-years of the figure are in T2SZ; nine have no quarter with 50 fish".
   Six are used with their largest quarter (13-48 fish). The other three have **no** usable
   sample and are not in our table: fleet 17 in 2023 (76 fish, total length), fleet 19 in
   1973 (918 Korean fish, weight only), fleet 22 in 1980 (nothing). The first two
   suggest that the authors also used converted total lengths and weights.
3. "Catch by fleet and quarter, 2017-2019, SA21 Table 20, 59,919 t": the table is the
   *assumed catch of 2020*, spread with the 2017-2019 shares. Say so.
4. DP Table 2 (p. 70) is a better source than SA Table 2 for the total of 2022 (62,644 t,
   LL 32,792). The 686 t of 2003 is purse seine only (Panama; DP p. 6, SA p. 2).
5. Figure 9 comparison: the README quotes the largest difference after a tolerance of 1.5 cm.
   Without it the largest differences are 0.002-0.054 and TV is 0.013-0.114 (fleets 3,
   2 and 13 worst). Give both.
6. `length-comp-weights.csv`: Fleet 7's sum ends in ".6" (in SA Figure 6 too); the
   digits before it are hidden, so "not legible" is fair.
7. "SS3 3.30.23 ... annual ages 0-10+": the plus group 10 comes from P151 p. 3 and Figure 5.
   The README gives no page for most settings: add them.

## Checked and found right

- **P151 Table 5:** 115 printed rows, 15 of them repeats without conflict; all 100 parameters
  equal the CSV (value, SE, prior). 94 selectivity parameters + 22 random-walk values
  (2 x 11 years) = the 116 printed; with 1 + 3 + 2 + 49 this is 171.
- **P151 Table 6:** 74 rows by 7 columns equal the CSV (SSB values also against the page
  image and Figure 15).
- **P151 Table 3:** 65 of 65 years. **P151 Table 4:** 56 of 56 quarters. Both also agree
  with DP Tables 6 and 7 up to a constant (buoy) or exactly (purse seine index, 55 of 55).
- **SA Table 2:** 74 years by 5 columns; gears add up to the total within 5 t.
- **SA Tables 3 and 4** (19 runs, 22 fleets) and **SA21 Table 20** (19 fleets by 4 quarters,
  renumbered correctly): by eye against the page images.
- **Figure 1 (digitised):** 635 fleet-years agree with the image where I compared them
  (all of fleets 1-18, by eye). **Figure 9 (digitised):** peaks of all 20 panels agree to
  0.02; 19 of 19 legible sums of N are right. **Figure 5:** all three curves.
- **Catch:** my own aggregation (areas read from SA21 Figure 3) has the same 4,094
  cells; 16, all in 1977-1978, differ by more than 0.01 t (at most 39 t). There my rule
  put squares off Argentina west of 60W in the north; the script has them in the south,
  which is right.
- **Lengths:** 1,932 of 1,932 samples and 7,230,226 fish are identical bin by bin. My code was
  separate, but I had read the script, so the filters (types, 50 fish, codes of
  the sampling areas) are not an independent judgement.
- **Other settings** (growth, weight, h, sigma_R, deviations 1974-2022, blocks, random
  walk, lambda 10, bins, ln(n)): agree with P151 pp. 2-4 and DP pp. 10-12. L at the lower
  age is 57.6 in SA21 Table 6 and "58" in P151 p. 2.
- **Gross errors in lengths:** 2,581 fish lie below 22 cm or from 216 cm up (Guatemala 2017:
  1,083, Côte d'Ivoire 2012: 1,045); too few to matter.

## Not checked, or not possible

- Month of the longline index, knot positions, tail compression, added constant and
  population bins: I found no printed value.
- Units of the buoy index: DP Table 7 leaves them blank; DP p. 7 speaks of "biomass".
- Reference age of the 57.6 cm: not printed in the pages read.
- Quarters of fleet 3 and of the other fleets in Figure 11: dots overlap; read only in part.
- Fleet boundaries of Figure 2 before 1975, hidden by the legend. In 1983-1985 the baitboat
  part (fleet 9) differs by 540-860 t; not explained.
- The rebuild's SS3 files were not reviewed.
