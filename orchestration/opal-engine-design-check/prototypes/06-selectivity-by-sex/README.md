# Prototype 06: one curve at length for both sexes, with a curve at age by sex?

**A sketch, not code for opal.** For the review of the rule "one selectivity curve at length
per fishery for all sexes and morphs; a curve at age may differ by partition"
(`orchestration/opal-stage-1b-2/prs/301-curves-by-partition/`), and for the author of stage
11a. Written 2026-12-28. Run: `Rscript --no-init-file run.R`, 2 minutes, base R only; output
of the last run in `run-output.txt`, the table in `results.csv`.

## Question

The North Pacific blue shark base case (Stock Synthesis) gives the females of 12 fisheries
their own curve at length (offsets of peak and widths, and a scale) and one fishery (F18) a
male curve of its own. With the case study's growth by sex, numbers at age and sample sizes:
how closely can a common curve at length times a value at age by sex give the selectivity at
age and the lengths by sex of the catch of these 13 fisheries?

## Method

All inputs come from the report of the Stock Synthesis run (`extract.R`, which needs r4ss,
writes `bsh-extract.rds`: keys at mid-year by sex, curves at length by sex, numbers at age
by sex and year, sample sizes, the report's expected proportions). No opal function is used.
Target: the catch at length by sex with the report's curves. Four stand-ins:

| Model | Curve at length | Value at age by sex |
|---|---|---|
| `scale` | the male curve for both | females times one number (their share of the catch) |
| `exact` | the male curve for both | females: at every age what gives the report's selectivity at age |
| `both` | any common curve, chosen to bring the lengths closest | both sexes: what gives the report's selectivity at age |
| `best` | any common curve | any value at each of 25 ages by sex, fitted to the lengths alone |

`loglik` is the expected loss of multinomial log-likelihood: the adjusted sample sizes of the
fishery times the information lost when the target is replaced by the stand-in.

## What it shows

Growth: females Linf 257 cm, K 0.146; males 285 cm, 0.117; the SD of length within an age is
16 to 30 cm (CV 0.25 falling to 0.10). Sum over the 13 fisheries of the expected loss:
`scale` 64.7, `exact` 32.3, `both` 21.2, `best` 0.08.

| Fishery | n | Female top / male top | `scale`: age, loglik | `both`: female mean length, loglik | `best`: age |
|---|---|---|---|---|---|
| F7_JPN_ENY_DP | 440 | 0.50 | 0.17, 49.6 | +4.8 cm, 17.8 | 0.94 |
| F4_JPN_KK_SH | 371 | 0.27 | 0.03, 3.4 | +2.2 cm, 0.6 | 0.12 |
| F1_MEX | 271 | 0.34 | 0.06, 4.5 | +2.8 cm, 0.6 | 0.18 |
| F20_TAIW_SM | 114 | 0.34 | 0.05, 1.5 | +2.5 cm, 0.5 | 0.16 |
| F9_JPN_LG_MESH_LATE | 61 | 0.60 | 0.10, 2.1 | +3.1 cm, 0.7 | 0.94 |
| the other 8 | 2 to 27 each | 0.03 to 1.11 | 0.00 to 0.42, 3.8 together | +0.4 to +6.6 cm, 1.0 together | 0.19 to 0.93 |

("age": largest difference in selectivity at age from the report's, as a share of the
largest value. F8 selects almost no females; its mean length is not meaningful.)

1. **A scale alone is not the missing piece.** It gives the females their share of the
   catch, but their lengths are 5 to 25 cm too large and the selectivity at age is off by up
   to 0.4 of its range.
2. **The rule cannot give both.** With the selectivity at age of both sexes exactly the
   report's, the best common curve leaves the females caught 0.4 to 7 cm too long. In
   likelihood it matters for one fishery, F7 (18 units); for the others it is under 1 unit,
   because their adjusted sample sizes are small.
3. **The rule can give the lengths**, almost exactly (0.08 units in all), but then with a
   selectivity at age that differs from the report's by up to 0.9 of its range. With this
   much spread of length within an age, lengths by sex do not tell a curve at length by sex
   from a curve at age by sex: they are two different models that fit the same data.
4. The females' value at age in `exact` is smooth and mostly falls with age (for example F1:
   0.83 at age 1 to 0.20 at age 20; table at the end of `run-output.txt`), so a model under
   the rule could be written with a simple curve at age for females. It would be a new
   blue shark model, not a replicate of the Stock Synthesis one.

## Checks

| Check | Result |
|---|---|
| Selectivity at age from key x curve against the report's own, 13 fisheries | 9e-7 |
| Expected proportions by sex and length of all 216 samples against the report's | within 0.001 (the report adds a constant to each bin) |
| `best` from two starts: same lengths | 0 |
| `both` from two starts (the 4 fisheries with n > 100): difference in loss | 0 to 0.01 |
| Largest loss (`exact`, F7) by a second route, sample by sample with each year's numbers | 27.4 against 27.5 |

## What it does not show

A refit. The numbers say how far the rule's best stand-in is from the Stock Synthesis
expectation, not how the estimates of stock size would move. `best` and `both` use a free
value at every age, more freedom than a curve with a few parameters has. Sample sizes are the
adjusted ones of that run; with other data weights the likelihood numbers scale with them.

Source: 2022 ISC North Pacific blue shark base case files in
`case-studies/npo-bsh/model-files/ss3/00-s6-base/`. Sex offsets of selectivity at length:
Stock Synthesis (Methot and Wetzel 2013), size selectivity "male" options 2 and 4.

## Added by the orchestrator: between the two extremes (`tradeoff.R`)

`both` and `best` are the ends: selectivity at age exact, or lengths exact. The value 0.9 for
`best` is one of many solutions that fit the lengths alike, not the nearest. In between, for
the four fisheries with the largest losses (one curve at length, a free value at each age and
sex; loss in units of log-likelihood, difference as a share of the largest selectivity):

| Fishery | exact at age: loss | off by about 0.01-0.02: loss | off by more: loss |
|---|---|---|---|
| F7 | 17.7 | 14.8 (0.02) | 10.0 (0.07); 2.0 (0.26); 0.2 (0.42) |
| F1 | 0.6 | 0.2 (0.01) | 0.05 (0.03) |
| F4 | 0.6 | 0.1 (0.01) | 0.02 (0.03) |
| F9 | 0.7 | 0.6 (0.01) | 0.4 (0.04); 0.1 (0.18) |

So one curve at length comes close to that model in three of these four; F7 is the exception.
A free value at every age is more than a real model would estimate. No refit was made.
