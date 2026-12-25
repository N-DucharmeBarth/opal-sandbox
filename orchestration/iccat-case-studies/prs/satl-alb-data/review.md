# Independent review: South Atlantic albacore input data

Reviewed 2026-12-25: `case-studies/satl-alb` (tables, `scripts/01-extract-data.r`,
`README.md`) against DP (SCRS/2026/005), SA (SCRS/2026/010), P156 (SCRS/2026/156)
and the raw T1NC and T2SZ files. Catch, lengths and indices were first rebuilt with
separate Python code from the sources, before the script and README were read.

**Result: 0 blocking, 7 should-fix, 9 nits.** The tables do what the script says.
The problems are properties of the size data that the README does not tell the user,
and places where the rebuild differs from the paper's own figures.

"TV" below is half the sum of absolute differences between two sets of proportions.
P156 Figure 5 was compared by drawing our samples as bubbles on the same axes and by
reading the figure by eye; it is a small image, so these readings are approximate.

## Should-fix

### S1. South African baitboat fish are counted twice, once in the longline fleet

T2SZ holds the South African baitboat samples of 1985-1988 a second time under gear
`UN` (GearCode UNCL, 5x5 squares, label 1 cm lower). By month and length class, with
`UN` shifted by 1 cm:

| Year | BB fish | UN fish | matching |
|---|---|---|---|
| 1985 | 7,307 | 7,307 | 7,307 |
| 1986 | 2,498 | 2,498 | 2,498 |
| 1987 | 3,594 | 3,778 | 3,590 |
| 1988 | 2,926 | 2,926 | 2,926 |

`BB` goes to fleet 4 and `UN` to fleet 3 (script line 34). So 16,509 of the 19,388
fish of fleet 3 in 1985-1988 are baitboat-caught (88, 63, 90 and 100% by year). Without
them the mean length bin of fleet 3 rises from 80.3 to 97.0 cm in 1985, 86.1 to 95.2 in
1986 and 81.7 to 94.8 in 1987, and 1988 has no fleet 3 sample.

The paper did the same: Figure 5 shows small fish in fleet 3 in exactly these years, and
Table 1 lists "South Africa (LL, UN)". Keeping them is therefore right for the rebuild.
But the README says nothing, and they pull the fleet 3 selectivity, which the
Brazil-Uruguay index shares.
**Fix:** add an assumption (weight at least medium, for the user), and a flag column or
a corrected variant next to `n_class_limits`.

### S2. South African baitboat samples of 1994-1999 are in the file twice

Each year has a 1 cm and a 2 cm version of the same sample. Binning the 1 cm version to
2 cm gives the 2 cm one: 4,093 of 4,093 fish (1994), 4,859 of 4,859 (1995), 5,876 of
5,877 (1996; the 2 cm version has 6,360), 7,946 of 7,956 (1997), 5,089 of 5,089 (1998),
2,348 of 2,348 (1999). The script adds both, so `n_fish` of fleet 4 is about 30,200 too
high over the six years.

Effect: the proportions barely change, except relative to the Namibian fish of 1994, 1995
and 1999. ln(n) is up to 0.69 too high in a year; the fleet 4 sum of ln(n) falls from
341.1 to 337.3 and its implied weight rises from 0.868 to 0.877. Whether the paper also
added both cannot be seen.
**Fix:** drop the 2 cm version, or keep it and state it. The model effect is small.

### S3. Fleet 3 in 2018 does not match P156 Figure 5

| Length bin (cm) | ours | Figure 5, read by eye |
|---|---|---|
| 70 | 0.38 | about 0.12 |
| 80 | 0.17 | about 0.01 |
| 95 | 0.22 | about 0.5-0.6 (largest circle) |
| 120 | 0.12 | about 0.10 |

Our 70 cm peak comes from one Belize record, StrataID 1440839: 3,957 fish, all at
70 cm. Dropping that record alone does not reproduce the figure (80 cm stays too high),
so the paper probably used another version of the Belize data. This one year explains a
good part of the misfit of fleet 3, the worst of the five fleets in Figure 4: with 2018 as
read off Figure 5, TV falls from 0.040 to 0.030 and the largest difference from 0.017
to 0.010 (both sides scaled to sum to 1).

"Largest difference 0.013" for the pooled data hides this.
**Fix:** list it as a known mismatch, and use the Figure 5 shape, leave the year out,
or keep it with a note.

### S4. Fleet 1 in 1991, 1994 and 1995 does not match P156 Figure 5 either

- 1991: the figure has almost all fish in the 70-80 cm bins; ours spread over 60-115 cm,
  with a second peak at 105-115.
- 1994: the figure has 70-100 cm with a peak near 90; ours has an extra group at 50-65.
- 1995: the figure has its largest circles at 105-110; ours at 55-60.

Without these three years (and 2018 in fleet 3), TV of fleet 1 falls from 0.029 to 0.020.
The paper seems to have used only part of the Chinese Taipei samples in those years; no
single latitude or quadrant band reproduces it. All other years of fleets 1, 2, 4 and 5
look alike by eye.
**Fix:** say in the README that Figure 5 was compared year by year and which years fail.

### S5. Korean weights: the script does not use the paper's rule

The script converts the class centre (`ClassFrq + SzInterval / 2`, line 82). Rule A1 is to
take the label as it is, and Figure 5 supports that for 1973, the year made only of these
fish (one dominant circle at 100 cm, of about the size of the 0.4 legend circle):

| Bin (cm) | 90 | 95 | 100 | 105 | 110 |
|---|---|---|---|---|---|
| label (kg) converted | 0.13 | 0.15 | 0.45 | 0.21 | 0.03 |
| ours (centre) | 0.01 | 0.28 | 0.27 | 0.29 | 0.14 |

With the label, TV of fleet 1 in Figure 4 also falls, from 0.029 to 0.027. It affects 1973,
1975 (1,802 fish) and 1976 (61 fish).
**Fix:** drop `+ SzInterval / 2` for column `n` (keep it in `n_class_limits`), and state
the rule in A9.

### S6. "Mixed flags (KR+PA)" goes to fleet 2 without being mentioned

These 9,235 fish (Korea and Panama, 1975-1987) reach fleet 2 only through the default
`gear == "LL", 2L` (line 36). Neither the printed fleet table nor the README names them.
They are 2,503 of the 2,510 fish of fleet 2 in 1976, 88% of 1977, 84% of 1983 and 72% of
1984. The catches of these flags are in other fleets: Korea in 1, Panama in 3.

The choice reproduces the paper: Figure 1 has fleet 2 lengths in 1976, 1983, 1984 and
1987, which Japan alone (7, 80, 120 and 129 fish) cannot give under the 250-fish rule, and
without them TV of fleet 2 rises from 0.013 to 0.046.
**Fix:** add it to the assumptions with this evidence. The same default also puts Venezuela
(9 fish, 2016) and Liberia (10 fish of 19-38 cm, 2023) in fleet 2, although Table 1 says
"all others" are fleet 5. That is harmless, but list the flags so that an unexpected one
stops the script.

### S7. Settings that matter for the model are missing from the README

- **Constant added to the compositions, about 0.001.** In Figure 4 the empty bins sit
  about 0.9 pixel (0.001) above the zero tick. The digitised curves, which take that level
  as zero, add up to only 0.957-0.968. Adding 0.001 to all 30 bins brings the sums to
  0.986-0.997. This is what SS3's `addtocomp` = 0.001 would give (an inference, not
  printed). It changes the length likelihood, so the target of 218.2 depends on it. It also
  means the digitised file is about 0.001 low everywhere, not randomly off by "about 0.002".
- **Index units.** DP Table 9: the longline indices are in numbers, the South African
  baitboat index in weight. Neither README nor `indices.csv` says so.
- **Index selectivity.** P156 p. 4 and Figure 11: each index has the selectivity of its
  fleet (1, 1, 2, 3, 4).
- **Maturity form.** "50% at age 5, 100% at age 6" is not a full SS3 specification
  (logistic by age, or a fixed vector). DP section 2.2 gives L50 = 90 cm as the base case
  instead; the S05 growth curve gives 91.4 cm at age 5. SSB0 depends on the choice.
- **Fecundity** is proportional to weight (P156 p. 7), and the maximum age is 15 (DP
  section 2.3); the plus-group age of the model is not printed.

**Fix:** add these to the settings or to A2.

## Nits

- **N1. A6 breaks the pattern of A5, A7 and A8**, which follow the paper. Figure 2 has
  fleet 3 in 1956 at the same height as 1958 (1,047 t), and Figure 1 shows the point as
  well, so the published model had this catch. Zero is the better data, about 1,050 t the
  better rebuild. The effect should be small (about 1% of SSB0).
- **N2. Fleet table conflict not listed.** DP Table 11 has only South Africa in fleet 4;
  P156 Table 1 adds Namibia baitboat (48,527 t). Figure 2 confirms P156.
- **N3. Length-weight exponent.** DP Table 12 and P156 Table 2 print 1.37E-05 and
  **3.09773**; DP Table 3 prints 1.3718e-5 and 3.0973. The difference is about 0.1% in
  weight. Mention the conflict.
- **N4. A4 is less firm than "follows from the printed sums".** Only the sum of adjusted N
  is printed; our ln(n) uses sample sizes the paper may not have had (S2-S4).
- **N5. Pooling weights.** ln(n) is assumed. Equal weights per year fit Figure 4 better for
  fleets 3, 4 and 5 (TV 0.037, 0.008, 0.009 against 0.040, 0.015, 0.012), worse for fleet 2
  (0.020 against 0.013). The conclusion of A1 holds either way.
- **N6. Many recent samples are not real length distributions.** Belize 2017 is two records
  of 98 cm (5,971 fish, 97% of the fleet 3 sample) and all its strata from 2017 on hold a
  single length. Of the Chinese Taipei fish of 2020-2024, 84-90% are in strata with one
  length class (under 1% in 2015-2019); the spread of the lengths hardly changes, so this
  looks like a change of reporting. The paper has the same data; worth a line for the user.
- **N7. Identical records.** Three Namibia baitboat strata of February 2018 are identical
  (4,301 fish each), and one stratum of September 2022 (1,122 fish, 45 classes) is in both
  Namibia BB (fleet 4) and LL (fleet 3).
- **N8. Small conflicts not listed.** SSB2024/SSBMSY of S05 is 0.94 (P156 Table 3) and
  0.95 (SA p. 8 and SA Table 2, MVLN median). SSB0 without Brazil-Uruguay is 123,532 t
  (P156 Table 4) and 123,536 t (SA p. 6).
- **N9. Fleet 5 in 1981 has exactly 250 fish**, so "fewer than 250" keeps it. The paper may
  have used "250 or fewer"; that would explain one of the five samples left out. The other
  four remain unexplained.

## Verdict on A1-A12

| # | Verdict |
|---|---|
| A1 | Supported. The label rule beats class centres, lower limits, rounding and rounding up; only fleets 2, 3 and 5 tell them apart (fleet 5: TV 0.012 against 0.17 for centres). Korean weights do not follow it (S5). The mean length changes by -0.9, -0.7 and +0.4 cm in fleets 2, 3 and 5 with true class limits |
| A2 | Right, but incomplete (S7) |
| A3 | Supported: Figure 11 ends at about 0.43, 0.09, 0.21 and 0.18 |
| A4 | Arithmetic right; depends on S2-S4 (N4) |
| A5 | The five samples are right; reason unknown (N9) |
| A6 | Zero is right for the data, not for the rebuild (N1) |
| A7 | Supported by SA p. 6 (21,840 t) and by Figure 2, where fleet 2 in 2024 has no room for the extra 340 t |
| A8 | Supported: red is visible in Figure 2 in 1977 and 1979, which fits 323 and 319 t but hardly 180 and 185 t |
| A9 | Counts right (13,026 dorsal lengths; 353 others). US weights are not double counted. Conversion rule: S5 |
| A10, A11 | Supported by the cited pages |
| A12 | Rightly open |

## Checked and found clean

- **Catch by fleet:** rebuilt from T1NC, equal in every cell except the documented changes
  (Brazil SURF; fleet 2 in 2023-2024). Totals agree with DP Table 4 within 0.5 t up to 2022.
  Figure 2, digitised separately, agrees in all fleets and years except fleet 3 in 1956.
- **Initial catch:** the mean of fleet 2 over 1956-1960 is 2,696.2 t.
- **Lengths:** rebuilt with the script's rules, all cells of `n` are equal except the 170
  Korean fish of S5. The years agree with Figure 1; 206 of 211 samples is right.
- **South African longline in fleet 3** was tested because leaving it out improves Figure 4
  (TV 0.040 to 0.021). Year by year, Figure 5 fits better with it, clearly so in 1999 and
  2007, so the script is right.
- **DP Table 9:** all 186 values and CVs equal, columns checked by their position on the
  page and on the rendered page. No shifted column.
- **DP Table 4** totals (75 years), **SA Table 2** (68 rows, 6 columns) and **P156 Tables 3
  and 4** (18 rows; rendered pages read): all equal. "16,8872" is rightly 168,872.
- **Indices:** years, the 0.2 floor and the reference-model flag are right; the 2025 value
  and Namibia are left out.
- **Printed settings** in the README agree with the cited pages.

## Not checked

- The R script was not run; its logic was read and its output compared with the rebuild.
- `n_class_limits` was checked for its logic and totals, not cell by cell.
- The paper's own SS3 files are not public, so S2-S4 cannot be settled from the sources.
- Citations of P156 page numbers were checked only for the settings and assumptions.
