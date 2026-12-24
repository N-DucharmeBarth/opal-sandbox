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
