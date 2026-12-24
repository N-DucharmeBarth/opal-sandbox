# Review: OSA composition residuals of fits with random effects (#393)

Diff a582724a..6d0d2710 (597da7ef counts, 6d0d2710 Dirichlet). Own checkout, own scripts, own exact values in base R. No branch was changed.

**Go.** In every realistic case the new residuals are the exact ones, for all three likelihoods. No finite value outside its range came from an opal model, except beyond about -9, where the help says so. Nothing outside these residuals changes. No finding blocks the merge. M1 needs a sentence in the help.

## Numbers

"Outside" = the residual's probability is outside the exact range by more than 0.01 (in brackets: more than 0.001). 84 residuals per row (LF and WF, 2 fisheries each, 3 samples, 8 bins), `opal_osa()` on the opal example model, `rdev_y` random with SD 1e-4. "Before" = a582724a through `opal_osa()`, same data.

| Case | before: blank / outside | after: blank / outside |
| --- | --- | --- |
| multinomial, 40, 200, 1000 fish, drawn from the model or from a flatter one | 0 / 0 (0) | 0 / 0 (0) |
| DM theta 20, 40 fish | 0 / 42 (48) | 0 / 0 (0) |
| DM theta 20, 200 fish | 0 / 64 (71) | 0 / 0 (0) |
| DM theta 20, 1000 fish | 0 / 67 (77) | 0 / 0 (0) |
| DM theta 200, 40 / 200 / 1000 fish | 0 / 9, 17, 8 (11, 21, 21) | 0 / 0 (0) |
| DM theta 2000, 40 / 200 / 1000 fish | 0 / 8, 5, 0 (10, 8, 0) | 0 / 0 (0) |
| Dirichlet tau 0.05, n 40 / 200 / 1000 | 18, 6, 0 / 62, 75, 65 | 0 / 0 (0) |
| Dirichlet tau 1, n 40 | 1 / 63 (81) | 0 / 0 (0) |
| Dirichlet tau 20, n 200 / 1000 | 0 / 51, 50 (69, 59) | 0 / 0 (0, 1) |
| sizes 1 to 3000 in one fit: multinomial / DM (theta 50) / Dirichlet | 0, 0, 8 / 4, 21, 59 (4, 26, 70) | 0 / 0 (0) |

**How wrong the old code was depends on theta against the sample size.** With theta 20, half to four fifths of the Dirichlet-multinomial values were wrong, by up to 0.65 in probability, and none was blank. With large theta few were. That explains 7 of 336 against 63 of 84: a wide distribution reaches the fish left, where the old sum did not stop. The multinomial was right for whole counts of equal size and a random effect of nearly no variance. With a real random effect it had finite wrong values too (4 of 82 and 2 of 79).

**Edge cases** (after, multinomial and DM): empty first, middle and last bins, one fish, all fish in one bin, lambda 0, a removal fishery, samples of 5500 fish far from the prediction, DM theta 0.001 to 1e6; for the multinomial also fractional counts, counts of x.5, and samples that round to no fish. All residuals inside the exact range, or blank with an exact value above 8. Values beyond about -9 are clipped (exact -13 to -36 shown as -9.8 to -10).

**Real random effect** (one free deviation in the opal model, integrated on a grid of 3001 points in base R; SD 0.3, 0.8, 1.5; 18 runs, 1472 residuals): 0 outside by 0.001. Largest error in probability 3.8e-4 (Dirichlet). 1 blank, multinomial.
Stress on a small model (SD to 8, 30 to 3000 fish, samples that contradict each other): largest error 0.0047, at SD 8 (Laplace). 12 blank, exact values 8.7 to 32.

**Calibration** (400 sets, 3 samples of different size and theta, random effect SD 1):

| | n | blank | mean | SD | KS p | beyond 3 (expected) |
| --- | --- | --- | --- | --- | --- | --- |
| multinomial | 5561 | 0 | 0.024 | 1.006 | 0.13 | 16 (15) |
| Dirichlet | 6000 | 2 | 0.001 | 0.995 | 0.53 | 18 (16) |
| Dirichlet-multinomial | 5470 | 0 | 0.001 | 1.013 | 0.85 | 20 (15) |

**Unchanged** (`identical()` between a582724a and 6d0d2710): objective, gradient and report of 8 models (2 with random deviations) and 3 stored fits, at two points; 3 default fits, two of them with their fixed-effect residuals; simulated data, also with fractional counts. The CPUE residuals of random-effect fits are the same.
**Stored fits:** 12 fits written by 0.2.3 and a582724a (three likelihoods, with and without random effects) read with no warning, rebuilt or not. The `R/model.R` change does not touch the model signature.

## Findings

### Medium

**M1. The Dirichlet leaves bins with almost no expected share blank, and this is not documented.**
If the concentration of a bin (expected share x n x tau), or of all bins after it, is below about 1e-4, `integrate()` fails and the residual is blank. In 1200 random cases: below 1e-6 all 706 blank, 1e-6 to 1e-5 166 of 170, 1e-5 to 1e-4 106 of 136, above that 3 of 188. No case gave a wrong finite number that matters (the largest error was 0.05, at an exact 8.08).
Such bins are normal in opal: far length bins hold only `lf_addtocomp` (1e-8 or 1e-10). With Opakapaka's lengths as Dirichlet, 14 % of the bins are below 1e-4, and in its first sample 3 of 16 residuals are blank (before: 5, as `-Inf`). The help names only values above 8 as the cause of blank ones. Fixed-effect fits give a value.
Reproduce: scripts `d3.R` and `opd.R`, or the test file's `toy_osa()` with two bins, `theta = 1`, `eta = log(c(1e-6, 1))` and shares 1e-6 and the rest.
*Proposal:* say it in the help and in the reason. A better scale would cure it later, for example the beta probability at the fitted values.

**M2. If the inner optimisation fails at a count inside the walk, the residual is finite and wrong.**
RTMB stops at the NaN, drops the point, but still sums up to it with an extrapolated spline. Forced on a sample of 50 fish (count 12, p = 0.5, exact -3.92 to -3.61): failing above 16 gives -2.52, above 13 gives -1.66 (`nan.R`). This is fault (a) of the notes. It is cured for impossible counts, not for a failed optimisation.
I could not make it happen in an opal model: 0 of 1248 walks had a NaN, with 12 random deviations, SD 0.6 and 1.5, 20 to 1500 fish and data that contradict the model (`wn.R`). So it is a gap in "never a wrong finite number", not a known error.
*Proposal:* not for 0.2.4, but list it in the notes and in the issue for the new engine. RTMB returns nothing that shows it.

### Low

**L1. Outliers are dropped from the SDNR.** Every blank count residual I found was a large positive outlier. With flat data and 1500 fish, 10 of 56 multinomial residuals were blank, so the SDNR leaves out the worst ones. For the follow-up commit: `oneStepPredict()` also returns `nlcdf.lower`, `nlcdf.upper` and `nll`. From these opal can compute the upper tail itself, instead of RTMB's `1 - p`. That should give values up to about 9.5 on both sides, at no extra evaluations. I did not build it. It needs opal's own random draw.

**L2. The Dirichlet has become much slower, and the notes give only the multinomial's time.** Opakapaka's first sample as Dirichlet, loaded machine: 35 s before, 436 s after for 16 residuals (27 s each). Scaled to 1197 residuals that is about 9 h. "Can be hours" in the help is true.

**L3. `issue.md` and `brief.md` say "since 0.2.0"; NEWS says 0.1.0. NEWS is right.** v0.1.0 has the same call with `range = c(0, Inf)`. Correct the issue text before it is posted.

### Nits

* The comment on `impossible` says that exp() of it is 0 "also with a small lambda". True down to about 1e-3; at 1e-5 it is exp(-10), and the walk does not stop there. Such residuals are tempered and warned about anyway. Give the bound, as the notes do.
* `vignettes/assessment-tools.qmd` line 84 is not wrapped.
* Dirichlet accuracy: `integrate()` can miss its tolerance. One of my 84 with concentration 20 000 was off by 0.006. In a scan of 60 000 the largest error was 0.005 below 1e5 and 0.014 up to 1e6, for residuals of ordinary size. At 1e6, exact 5 and 7 came out as 5.6 and 7.7. Notes: "2.7e-5 at 1e5" is not the maximum.

## Answers

**Derivation.** Right. The walk evaluates each whole number, and the spline is read only at its own points. It stops at a change of 50 against the *observed* count, not the best one. So an observation far in a tail ends the walk before the mode; that gives the clip near -9 and the blank above 8, no other error. The -1e6 is met only by the count under test, at the last point of the walk. RTMB then restores its start values, so it does not reach another residual. The counts conditioned on are always possible after the rounding. -Inf would fail (mutation below). The Dirichlet density on the logit scale is right, with its Jacobian. The switch is on only while the tape is made and used, and is reset after an error.

**Fractional counts.** Rounding the whole stream is right: the residuals are then conditionals of one proper distribution. Rounding within the sample only would mix two. The help states it correctly, including that the other stream stays as fitted. Samples of fractions below 0.5 get no residual ("exhausted counts"), as for fixed-effect fits.

**Time.** I see nothing wasteful that opal can remove. The observed count is evaluated three times of about 30; the Dirichlet's third integral (the mean) is not used. Both are inside RTMB. `ytol` 37 would save at most 15 % and lower the clip. `parallel = TRUE` in `oneStepPredict()` is the real gain, on Linux and macOS, for later. My time for the multinomial on Opakapaka: 1.6 and 4.7 s per residual in two samples (author: 10 s, on a more loaded machine). I did not run it to the end.

**NEWS, help, article.** They agree with the behaviour, except M1.

## Do the tests notice?

18 changes, run against `test-osa-random-effects.R` (the calibration test left out, except for `ytol`). The unchanged code passes the whole file (235 s).

| Noticed (failures) | Not noticed |
| --- | --- |
| `ytol` 10 (1), adaptive steps (6), `maxit` 50 (1), half the range (1), no rounding (2), `impossible` 0 (17), -10 (15), -Inf (17), limit one too high (12), RTMB's `dmultinom` (2), RTMB's spline for the Dirichlet (4), a and b swapped (5), wrong Jacobian (5), switch left on (1) | `ytol` 20: only values beyond about 6 change. Range to infinity: the same result, the walk stops at the fish left. Observation order ignored (both densities): the same result, opal always asks in ascending order. |

One expectation on a residual near 7 would notice `ytol` 20. Optional.

## Not checked

Full suite, R CMD check (run elsewhere). Opakapaka from start to end. Fits with own bin schemes and random effects. Scripts: `/tmp/claude-0/s/191430816612/scratchpad/r5/osa/`.

# Review of the follow-up: 6d0d2710..d3bab2d8, and d3bab2d8..0e4240d7

RTMB 2.0. Own integration for every "exact" value. Scripts and results: `/tmp/claude-0/s/191430816612/scratchpad/r5/idx/`.

**No go for d3bab2d8 and for 0e4240d7 as they are.** Two small code changes (F1, F2) and the numbers in the help (F3) are needed. I tried both code changes: they remove the fault in my cases. The fault of the outside review (`largest`) is fixed. The two new commits change no residual.

## Findings, by weight

**F1. Dirichlet-multinomial: wrong finite residuals, new in this follow-up (reproduced, toy and whole opal model).**
Where a bin and all bins after it have almost no expected share, but fish are left, the count is either 0 or everything that is left, each with probability 0.5. The probabilities between are so small that the walk of 25 stops before it reaches the other end, and `.opal_osa_beyond()` does not see it.
Input: shares (1, 1e-10, 1e-10), theta 1, counts (3, 0, 30). The residual of bin 2 should always be below 0; opal draws it from the whole normal distribution.
Whole model (`ab.R`): theta 0.5 and 1, two empty last bins, 397 fish in the last one: the exact residual is below 0, opal gives values up to 1.15. This happens with the default `lf_addtocomp` 1e-8 too. At theta 30 it happens with 1e-10, not with 1e-8.
It happens when the concentration of the bin is below about 7e-12 times the fish left. That is rare: many fish where the model expects none. 6d0d2710 (walk of 50) does not have it.
Fix: `walk(50, ...)` and `.opal_osa_beyond(pred, 50)`. Of the 288 residuals of the second bin in a grid of 288 samples, 154 were wrong with 25 and 0 with 50, in the same time (34 and 31 s).

**F2. Index: ordinary residuals are blank when the index error is small and the mean is not linear in the random effect (reproduced, toy and opal model).**
The step of the longer walks grows with the walk (`ystep = ytol / 100`, so 1, 3 and 6.5). The interpolation is then too coarse, no two walks agree, and the residual is blank.
Input: y ~ N(log(1 + exp(u)), 0.02), u ~ N(0, 1), y at u = 3.4. Exact 3.40, RTMB's first value 3.41, opal: blank, "non-finite residual". In this sweep 17 of 44 cases were blank.
In a second sweep two such values (exact 3.39 and 6.64) were called "extreme outlier ... far above". The new help text calls that "the strongest kind of misfit".
In opal models (`oi.R`, 12 random deviations, 504 residuals), blank among the residuals above 2: 0 of 39 with sigma_R 0.4, 2 of 35 with 0.6, 10 of 42 with 1. All 12 say "non-finite residual".
Fix: a fixed step, `ystep = 0.3`, with a larger `maxit` (I used 5000 in the toy, 20000 in opal). Then 0 of the 44 toy cases and 0 of 42 in opal (sigma_R 1) are blank.

**F3. The help understates the Laplace error (reproduced).**
Index: the help says "below 0.03, and once 0.1". That holds for the simple test, not for opal models. There the index is centred on the mean of all its years, so it depends on all deviations in a curved way. First three residuals against plain Monte Carlo (Monte Carlo error about 0.02, more at sigma_R 1), largest error:

| sigma_R | error |
| --- | --- |
| 0.2 | 0.004 |
| 0.4 | 0.02 (within the Monte Carlo error) |
| 0.6 | 0.09 |
| 1 | 0.86, and 1.26 in another model (second residual: exact -0.32, Monte Carlo error 0.11, opal gives -1.58) |

The large errors are not a fault of the residual code. My own Laplace approximation gives the same first residual within 0.12 where the error is above 0.3. At sigma_R 1 the Laplace density jumps (by a factor of about 80 between two neighbouring index values in one case), so RTMB's value also depends on the step: -2.46 with step 0.5, -0.87 with 0.1, exact -1.21 (opal: blank). The likelihood of the fit uses the same approximation. This is not new in 0.2.4.
Compositions: errors at neighbouring-bin SD 1 were up to 0.018 (help: below 0.01), at SD 2 up to 0.044 (help: up to 0.03). Values for counts are lower bounds, because only the distance outside the exact range was measured.
Fix: give these sizes, and say that the index error grows with sigma_R and can exceed 1 when sigma_R is 1.

**F4. Index: wrong reason between 24.5 and 25 (reproduced, 21 of 21).** These are blank with "non-finite residual"; they are extreme outliers. The test `abs(z) > 25` should be about 24.

**F5. Dirichlet reasons.** In d3bab2d8 ordinary residuals were called "extreme outlier", sometimes with the wrong side. 0e4240d7 corrects this and is right to join the two causes. Two things are left:
- "expected share almost zero" still comes first. In my grid at least 66 cells with an exact residual beyond 7 have it, and the help says it "does not mean that the observation is unusual". Better: it says nothing about whether the observation is unusual.
- The help speaks of "a concentration of thousands with strong random effects". Blanks begin earlier: with neighbouring-bin SD 0.2, 8 of 512 at concentration 1000, 19 of 490 at 10,000, 67 of 434 at 100,000. With SD 1 and concentration 2000, 8 of 32.

**F6. NEWS, small.** "Other index residuals change by less than 0.0001": residuals between 2 and 3 changed by up to 0.006 in the opal models. Below 2 nothing changes.

**F7. Known limit, unchanged.** A NaN inside the walk still gives a finite wrong value (M2 of the first review).

## What the sweeps covered

| Sweep | Residuals | Result |
| --- | --- | --- |
| All compositions of 1 to 10 fish in 3 bins and 1 to 6 in 4 bins; equal, mixed and single samples; multinomial, DM theta 0.5, 20, 2000; six share vectors; both ends of the range | 32,800 | 0 wrong, 0 blank |
| Up to 5000 fish, shares 1e-4 to 0.97, theta 0.01 to 1e6, fractional counts also rounding beyond the largest sample | over 6,000 | 0 wrong; blank only from 36.01 on; side always right |
| Empty last bins (F1) | 1,176 | 72 wrong |
| Dirichlet grid of shares and concentrations | 1,440 cells less shares of 0 and 1 | right for shares above 1e-15, but 0.03 off at concentration 1e6 |
| Linear index, error 0.02 to 1, 0 to 100 on both sides, fine grid around 2 | 860 | error at most 8.5e-6; right up to 24.25; no extreme value got a small first value; no two walks agreed on a wrong value |
| Curved index, error 0.02, 0.2, 0.5 | about 570 | up to 0.068 at SD 1 |
| Compositions with real random effect, SD 1 and 2 (neighbouring bins 0.2 and 0.4), high concentration, both sides | about 3,300 | largest error 0.006 below 7; 0.05 to 1.4 in the Dirichlet at 17 to 37, 3.8 at 41 |
| The same with neighbouring-bin SD 0.5, 1, 2 and 5 to 2000 fish | about 980 | see F3 |

An earlier sweep of mine showed large composition errors. They came only from cases with an extreme random effect, probably beyond the end of my integration grid. With random effects well inside the grid, up to 4 SD, they did not come back. I did not repeat the old cases with a wider grid.
A share of exactly 0 or 1 makes all Dirichlet residuals of its stream blank. opal cannot fit such data.

## Answers

- **`method = "cdf"`** is wrong for ordinary residuals, as the notes say: 1.34 for 0.5 at error 0.02, 0.70 at 0.2, 0.52 at 0.5. `oneStepGeneric` is exact in all 25 cases. I know no simple faster method that is as right.
- **Can two walks agree on a wrong value?** Not in the linear sweep. At sigma_R 1 in opal, walks agree with each other and are still wrong, by the Laplace error (F3).
- **Failures.** All or the only residual of a stream failing gives blanks with a reason, for the three families and the index. A real error still stops. Options, scale and random state are restored. The same seed gives the same result, also `seed = NULL` after `set.seed()`. Recognition uses the call, not the message text; I could not show it in German, because R's translations are not installed here.
- **Unchanged against a582724a:** objective, gradient, report, simulated data and fixed-effect residuals identical; model signature the same; stored fits of 0.2.3 and a582724a read without warnings.
- **8d4e4465:** right. With `warn` 2 or 3 every fit of `opal_grid()` fails and gives its warning; `opal_profile()` gives three warnings, one for each fit. With -1, 0 and 1 there is one warning.
- **d3bab2d8..0e4240d7:** 320 residuals with real random effects, all families, identical. Only reasons, warnings and `failures` differ, as the diff says.
- **NEWS and help:** 36, 24 and 7 agree with my sweeps. I did not time the 96 residuals again. A few help lines are still not wrapped.

## Do the tests notice? (0e4240d7)

I broke the code in 21 ways and ran `test-osa-random-effects.R`, and the spec file where that did not notice. 17 are noticed: the range, the first walk (8), the search for unfinished walks (off, or 60), conditioning (counts and index), rounding, the random draw, the side (counts and index), the smaller tail, the switch at 2 (3.5), fewer long walks, the shift left on, a real error swallowed, the all-failed case not caught, an option left changed.
Four are not noticed:
- `maxit = largest` instead of `largest + 1`: changes nothing in 320 residuals, so no test is needed.
- No shift of 100 in the long index walks: 12 of 96 linear cases become blank (for example mean 0, error 0.05, exact 8). Add one with a log index near 0.
- Walks "agree" within 2 instead of 0.001.
- The limit for "expected share almost zero" at 1e-7 instead of 1e-3.
F1, F2 and F4 need a test each. The inputs above can be used.

## Not checked

Full suite and R CMD check (run elsewhere). The times. A real assessment from start to end.

# Check of 287b8461

RTMB 2.0, scripts in `/tmp/claude-0/s/191430816612/scratchpad/r5/idx/`. **Go.** F1, F2 and F4 are fixed. Nothing below blocks.

## Findings, by weight

**C1. Help: "0.1 with 0.6" holds only without outliers (reproduced).** One opal model with sigma_R 0.6, index error 0.1, 8 indices, the third one pushed 5 SD down: residual 5 is -2.72 in opal, exact -2.3 (two runs of importance sampling: -2.33, -2.28). Without outliers I found at most 0.10 at sigma_R 0.6 (25 residuals, 7 models), as the help says. Suggestion: add "in data without outliers; more after an outlier".

**C2. Do not make the step smaller later.** At sigma_R 0.6 and 1 the Laplace density has jumps, and the value then depends on the step. In the cases I checked, step 0.3 is close to the exact value and step 0.06 is not:

| Case | exact | opal (0.3) | step 0.06 |
| --- | --- | --- | --- |
| sigma_R 1, error 0.3 | -12.96 | -13.38 | -7.83 |
| sigma_R 1, error 0.3 | -4.34 | -4.56 | -3.37 |
| sigma_R 1, error 0.1 | 8.76 | 8.80 | 7.65 |
| sigma_R 1, error 0.1 | -3.23 | -3.25 | -2.99 |
| sigma_R 0.6, error 0.02 | about -7.7 (rough) | -7.64 | -4.12 |

This is not proof that 0.3 is best. A sentence in the code comment would keep someone from "improving" it.

**C3. A far outlier can still say "non-finite residual".** Mean exp(0.3 u), exact 23 to 33: `integrate()` fails in the longest walks (10 of 54 cases on this curve). Blank and honest, not wrong. Not seen in opal models.

**C4. Two small gaps in the tests.** Nothing notices if `row$lambda` is dropped from the bound, which would be too short for a lambda above 1. No test needs `pmax` either, but `pmin` only makes the walk longer.

**C5. Counts, with very strong random effects.** The comment says 25 is ample for the change of the shapes. With a neighbouring-bin SD of 5, 1 of 269 residuals was finite and wrong (-0.27; about -10.5 with a walk of 60). That sample contradicts the one before it: its residuals of -9 and -12 show it. At SD 0.5, 2 and 10 there was none (841 residuals). In 1,706 more residuals with 30 to 600 fish the walk length changed two, both next to residuals beyond 9. Too extreme to matter; 25 was there before.

## The questions

1. **F1.** The bound is right. From count 0 the depth is log(n / 4a), and what is missed at the far end is a / b as large, so `max(a, b)` is enough; from n the same with a and b exchanged. A lambda scales all logs. Own sweep: 9,984 residuals, both ends of every range. Near-empty bins 1e-3 to 1e-15, equal and up to 1e9 apart, 1 to 2000 fish, theta 0.01 to 30; shapes 0.5 to 3 (also 0.99, 0.999, 1) against 1 to 1e-14; 700 random streams with mixed samples and lambda 0.1, 0.5, 1, 3. **0 wrong** (largest error 2e-9 in probability); 8 blank, all beyond 36. The Dirichlet-multinomial uses whole numbers, so fractional sizes do not reach the bound.
2. **F2.** No two walks agreed on a wrong value. Toys: 529 residuals, linear and six curves, error 0.01 to 0.5, exact 2 to 40 on both sides. Largest error 0.012 (Laplace). The only blanks below 31 are those of C3. Reason: a walk that ends too early gives about 7.4, 9.2, 11.6, 13.9, 17.1, 21.0, 25.9 and 31.5 for the lengths 30 to 500, at least 1.8 apart. Opal models: 504 residuals, 12 blank before, 0 now; 133 more with pushed observations, 0 blank. `maxit`: 40 times ytol gives identical results in all 36 cases, so there is at least a factor of 2 left.
3. **F4.** Consistent. 30.5 and 31.0 are given, 32 to 40 are blank as "extreme outlier" with the right side (except C3).
4. **Unchanged:** all 388 index residuals up to 2 in the 36 opal models, composition residuals (320, and four whole models), objective, gradient, report, simulated data: identical.
5. **Help and NEWS.** 31, "0.04 with a sigma_R of 1" (0.036 here; 0.003 at 0.6), 0.02, 0.1 and 1 for the index, 0.02 and 0.04 for compositions, "one in five" at 100,000 (15 to 24%): supported. Only C1 is missing. Time: 35 to 91 s for a small model with one far outlier and often others above 2, on a busy machine; "up to a minute" is fair. "Possibly hours in a large one" is an estimate, as the notes say.
6. **Tests.** Noticed: 25 instead of the bound, bound without the 25, old step, old lengths, limit 33, no shift, agreement within 2, almost-zero limit 1e-7 and 0.03, `maxit` 200. Not noticed: limit 24, which changes nothing.

**Proposal for the time.** "residuals of simulated data have mean 0 and SD 1" takes 165 of about 750 s here (busy machine). Eight broken versions (range, walk 8, no search for unfinished walks, no conditioning, half-even rounding, wrong draw, interpolation, old tail formula) are all noticed by other tests, which compare exact values. It could run with the extended tests only. "every count from 0 to the fish left" (113 s) must stay: of the tests I ran it alone notices the wrong range.

## Not checked

Full suite, R CMD check, the extended-only test, large real models, the stated composition times.
