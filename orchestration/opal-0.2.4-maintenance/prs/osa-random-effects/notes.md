# Notes: OSA residuals of compositions in fits with random effects (#393)

Branch `tmp-024-osa-random-effects` (fork), base a582724a, head 6d0d2710; follow-up on
`tmp-024-osa-index`, head d3bab2d8 (sections below).
Commit 1: counts (multinomial, Dirichlet-multinomial). Commit 2: Dirichlet.

## What RTMB 2.0 computes

`oneStepPredict(method = "oneStepGeneric", discrete = TRUE)`, observation k, with
the observations before it switched on and those after it off:

* f(y) = Laplace objective with observation k set to y; F(y) = exp(f(obs) - f(y)).
  F1 = sum over y <= obs, F2 = sum over y > obs; residual = qnorm(F1/(F1+F2) - U/(F1+F2)).
  Only ratios matter: the sum over the support is the normaliser.
* **With `range`** (as opal called it): `TMB::tmbprofile()` walks up and down from
  the observed count in steps that double or halve, until the objective differs by
  10; RTMB puts a spline through these points and sums it over whole numbers
  between the first and last point. Faults:
  (a) points above the fish left count; if the objective is NaN there, the point is
  dropped but still sets the end of the range, so the spline is extrapolated;
  (b) at the lower end the walk stops before 0 when the next step would be below 0,
  so 0 can be missed;
  (c) interpolation.
* **With `discreteSupport`** and no range: f at every value given, one set for the
  whole call. The observations are rounded with `as.integer(round())` (half to even),
  so an observation not in the support is not an error: it is evaluated at its rounded
  value, F1 sums the support up to it, and its own term is missing from F1 when the
  rounded value is outside the support. The observations conditioned on keep their
  fractions. So fractional counts give a distribution that does not sum to 1, silently.
* A log density of -Inf in the model stops the inner optimisation (Newton) and
  gives NaN. One NaN in the support makes the residual NaN. The issue's proposal
  with RTMB's `dmultinom` therefore blanks every sample smaller than the largest once
  there is a real random effect (checked: all 4 residuals blank with support 0:15, n = 10).
* The multinomial total: RTMB fixes it when the tape is made (`getValues()`), so it
  does not follow the varied count (checked against `dbinom()` with a fixed total).

## Counts

* `.opal_dcounts_osa()`: product of the conditionals. The sample size is data.
* Count above the fish left: log density -1e6. Not -Inf (above). exp(-1e6) is exactly
  0 in double precision, also with a lambda down to about 1e-3; and 1e6 leaves about
  10 decimals for the inner optimisation. The density itself is evaluated at count 0,
  so nothing is infinite in the bins that are switched off.
  Test: the probabilities over 0..20 sum to 1 (1e-12), those above are exactly 0.
* `adaptive = FALSE, ytol = 50, range = c(0, largest)`: RTMB then evaluates every whole
  number, so the spline passes through every point it is summed at. The walk ends at 0,
  at the first impossible count of *that* bin, or where the probability has changed by
  exp(50). exp(-50) = 2e-22 is below the rounding of the sum even for 1e5 counts.
* Why not `discreteSupport = 0:n`: one support for all samples. Opakapaka's samples
  have 23 to 754 fish: 1197 bins x 755 = 904,000 evaluations; one support per bin would
  be 117,000; with the walk about 38,000.

## Fractional counts

The binomial is a distribution of whole numbers. With a fractional total the gamma
continuation does not sum to 1 over 0..n, so there is no exact residual. Rounding the
sample's counts with floor(x + 0.5) and taking the total of the rounded counts gives
a proper distribution, and is what the fixed-effect route does. The rounding is done on
the residual's own runtime, for the whole stream, before the calculation: rounding only
the count under test would leave a fractional total. The fit is not changed.
With `rdev` variance near 0 both routes agree, fractional or not.
A message says so once per call ("... for one-step-ahead composition residuals.").

The other defensible answer: round only within the sample under test and let the other
samples of the stream inform the random effects with their unrounded counts, as in the
fit. The residuals would then condition on exactly what was fitted. Not taken: the
rounded stream has one joint distribution, whose conditionals are what the residuals
must be for them to be independent. The other stream (LF or WF) does stay unrounded.

## Dirichlet

Wrong before too. The observations become the logit of each bin's share of what is
left; on that scale a residual is the same (increasing transformation), the range is the
whole line, and there is no singular end for alpha < 1. RTMB's spline still missed the
bend for alpha about 0.01 (error up to 0.46 in the residual), so `splineApprox = FALSE`:
`stats::integrate()` on the function itself. RTMBdist's density stays for everything
else; a package-internal switch (`.opal_osa_scale`) is on only during the call.
Errors in the residual against `pbeta()`, by total concentration:
0.1: 1.3e-4; 1: 7e-7; 100: 1.5e-8; 1e3: 7e-8; 1e4: 7e-8; 1e5: 2.7e-5;
1e6: up to 5e-3 and 4 of 80 blank (integration fails). Larger scan: see the limits.

## Before and after (opal model, `rdev_y` random with SD 1e-4, exact ranges)

12 samples per case (LF and WF, 2 fisheries), last bin 0.5% (8 bins) or 0.1% (15 bins) of
the fish; "outside" by more than 1e-3 in probability; exhausted bins left out.
a582724a through `opal_osa()`. **After, all 16 cases have 0 blank and 0 outside.**

| | bins, fish, theta | n | blank | outside | largest miss |
| --- | --- | --- | --- | --- | --- |
| Dirichlet-multinomial | 8, 40, 20 | 78 | 0 | 66 | 0.48 |
| | 8, 200, 200 | 84 | 0 | 75 | 0.62 |
| | 15, 100, 50 | 152 | 0 | 133 | 0.52 |
| | 15, 30, 30 | 140 | 0 | 70 | 0.39 |
| Dirichlet | 8, -, 20 | 84 | 0 | 82 | 0.80 |
| | 8, -, 200 | 84 | 0 | 70 | 0.74 |
| | 15, -, 50 | 168 | 8 | 154 | 0.80 |
| | 15, -, 30 | 168 | 12 | 154 | 0.60 |
| multinomial, whole counts | 8, 40 | 83 | 0 | 5 | 0.08 |
| | 8, 200 | 84 | 0 | 0 | 0 |
| | 15, 100 | 158 | 0 | 5 | 0.09 |
| | 15, 30 | 151 | 0 | 9 | 0.15 |
| multinomial, fractional | 8, 37.2 | 83 | 6 | 29 | 0.15 |
| | 8, 186 | 84 | 3 | 38 | 0.12 |
| | 15, 93 | 158 | 4 | 64 | 0.33 |
| | 15, 27.9 | 151 | 7 | 51 | 0.40 |

An earlier table here (7 of 336 for the Dirichlet-multinomial) came from mild cases: at
least 11% of the fish were in the last bin. In a582724a a higher count under test takes fish
from the later bins; when fewer are left than a later bin holds, that bin gives NaN and the
walk stops. The sum above the observed count thus ends after as many fish as the last bin
holds. Theta matters too: a narrow distribution does not reach that far.

## Real random effect against integration in base R (3 samples, 5 bins)

Largest error in probability, SD of the random effect 0.3 / 0.8 / 1.5:
multinomial 1.8e-7 / 5.6e-6 / 6.1e-5; Dirichlet 4.0e-6 / 2.7e-5 / 5.0e-4;
Dirichlet-multinomial 3.3e-6 / 7.6e-5 / 7.4e-4. What is left is the Laplace approximation.

## Calibration (500 simulated sets, random effect SD 0.8, samples of 8, 25, 60)

| | n | blank | mean | SD | KS p |
| --- | --- | --- | --- | --- | --- |
| multinomial | 5939 | 0 | -0.016 | 1.001 | 0.25 |
| Dirichlet | 6000 | 0 | -0.010 | 1.000 | 0.75 |
| Dirichlet-multinomial | 5925 | 0 | 0.013 | 1.006 | 0.49 |

Standard error of the mean 0.013.

## Unchanged

Bit-identical between a582724a and this branch, small model (three families, whole and
fractional counts, with and without random effects) and Opakapaka: objective, gradient,
report, simulated observations; all residuals of fixed-effect fits; index residuals.
Model checksum unchanged (`opal_model()` is not edited).

## Follow-up on `tmp-024-osa-index` (from 6d0d2710)

6fe18c18 specification tests; 10c4ec79 extreme outliers, shorter walk; b1536835 reasons for
blank residuals; 1076f05f index residuals; 7e014c14 adds `.opal_dcounts_osa` and
`.opal_osa_scale` to `opal_globals()`.

* **Extreme outliers.** The residual is computed on the log scale from the smaller tail
  (`nll`, `nlcdf.lower`, `nlcdf.upper`), with opal's own random draw, not RTMB's 1 - p.
  Counts and proportions are right to about 36 on either side. The largest I compared
  with exact values: 34 and -14 (multinomial), 20 (Dirichlet-multinomial), 30 (Dirichlet).
  The clip near -9 is gone.
* **Telling an outlier from a failure.** Counts: RTMB's integrals are finite, but more than
  exp(650) times the probability of the observation. Index: the longest walk still gives
  a finite value above 30 without settling (25 until 0e4240d7). Anything else is "non-finite residual".
* **Dirichlet, almost no expected share.** Concentration of the bin, or of all bins after
  it, below about 1e-4: `integrate()` fails. Own reason (given for blank residuals below
  1e-3) and warning. A cure for later: use the beta probability at the fitted values as the
  scale instead of the logit. Any increasing scale gives the same residual, so that would
  be exact, and nearly flat to integrate. Not built.
* **Index.** The default call, then for a residual above 2 longer walks (30, 100, 300, 650;
  since the last round 30, 45, 70, 100, 150, 225, 340, 500, 650) until two agree within 1e-3. A walk that ends too early gives about 3 to 4, 6 to 7.4, 11 to
  14, 20 to 23, 30 to 33: never the same twice. `ytol = 50` alone gives finite wrong
  values from about 9 on. The log indices are shifted by 100 for the longer walks only,
  because RTMB also integrates their mean, which fails near 0.

Index residuals against exact values, errors 0.05, 0.2 and 1, -60 to 60: at most 7e-6 up to
3.5; 1.3e-7 beyond, up to 20 on either side; blank with the reason from 26. With a real
random effect (480 residuals, SD 0.3 to 1, against integration): largest 0.022, the same as
before the change (Laplace); before, 110 of the 480 were off by more than 0.02, now that one. Residuals up
to 2 are bit-identical; those up to 3.5 change by at most 2.6e-5.

## External review of 6d0d2710 (d3bab2d8, on 8d4e4465)

* **A bin that holds the stream's largest sample.** `range = c(0, largest)` ended the walk at
  the observed count. RTMB then sums the upper tail over `(obs + 1):obs`, which counts the
  observed one again. Now `largest + 1`. Sweep over every count of all samples of 1, 2, 3, 6 and 10
  fish in 3 bins (equal and mixed sizes), a single sample (1,0,0), and 120 fish in one bin;
  multinomial and Dirichlet-multinomial (theta 0.5, 20, 2000), a common and a rare first bin.
  Before: finite wrong values in 58 of the 64 cases, only where the count is the
  stream's largest sample, by up to 0.69 in probability. After: 0, and both ends of every
  range (draw 0 and draw 1) are within 1e-6. One blank: 120 of 120 fish at p = 0.001,
  a true extreme outlier. No other end (count 0, one fish, the walk of 25, the longer walk,
  `maxit`) showed a fault.
* **All residuals of a stream fail.** RTMB stops then (`pred$nlcdf.lower` of a vector). opal
  recognises that error by its call, not its text, which is translated; the residuals are
  blank with their reason. Any other error stops, also in the longer walks, where
  1076f05f had hidden it. RTMB's printed `integrate()` errors are off during the call.
* **Dirichlet far tails.** `integrate()` fails from about 7 on for distributions like
  Beta(100, 100), and goes on to 20 for skewed ones. d3bab2d8 called such a blank
  residual an extreme outlier if the beta probability at the fitted values was beyond 7; since the
  commit after afdec32b it is "could not be calculated: an extreme outlier, or a failure of the
  integration", because the two cannot be told apart. It counts in `failures` and has its own warning.
  With shares below about 1e-30 a finite value can be too small (Beta(0.5, 2): -8.9 for -15);
  such shares do not occur in data.
* **`method = "cdf"` for the index: not used.** With the sign switch both tails are exact to
  36, and it is fast, but only while the random effects hardly move the index. Laplace's
  approximation is then of a normal distribution function in the random effect, which is a
  step when the index error is small. One observation y ~ N(u, sd), u ~ N(0, 1), error of the
  residual by exact z (the present method: 0.0000 everywhere):

  | sd | 0.5 | 1 | 2 | 3 | 5 | 7 |
  | --- | --- | --- | --- | --- | --- | --- |
  | 0.02 | 0.84 | 0.67 | 0.41 | 0.26 | 0.14 | 0.08 |
  | 0.1 | 0.47 | 0.31 | 0.14 | 0.08 | 0.03 | 0.015 |
  | 0.2 | 0.20 | 0.20 | 0.07 | 0.03 | 0.010 | 0.004 |
  | 0.5 | 0.02 | 0.05 | 0.02 | 0.005 | 0.001 | 0.000 |
  | 1 | 0.002 | 0.005 | 0.006 | 0.001 | 0.000 | 0.000 |

  60 random data sets with a non-linear or linear index against integration, largest error, cdf /
  present: up to 3: 0.92 / 0.10; 3 to 7: 0.04 / 0.02; -7 to -3: 0.12 / 0.001; 7 to 15: 0.012 / 0.004.
  opal model, index of adults (12 random deviations, sigma_R 0.4): the two differ by at most
  0.0002 with an index error of 0.13 and 0.003 with 0.03. Index of recruits (age 1 only,
  sigma_R 0.6): by up to 0.72, 0.40, 0.17 and 0.06 with errors of 0.05, 0.1, 0.2 and 0.4.
  The reviewer's checks used the first kind.
* The Dirichlet's unused mean integral is inside RTMB; not a few lines.

## Data that say much more than the random effects (tests only, afdec32b, not pushed)

* Index, y ~ N(u, sd), u ~ N(0, 1), sd 0.02, 0.2, 0.5, exact z from -6 to 15, also 1.9, 1.99,
  2.01, 2.1 on both sides: error at most 8.3e-6 up to 2 and 1e-13 above. RTMB's default walk and the walk
  of 30 agree within 8.3e-6 up to 3, so there is no jump at the switch.
* Compositions, 3 bins, random effect moving the logits of neighbouring bins by SD 0.5, 1 and 2,
  200 and 2000 fish or concentration, against a grid (twice as fine: changes below 1e-10). Largest
  error: SD 0.5: 0.002; SD 1: 0.009; SD 2: 0.031. Almost only in the first bin of the first
  sample, where the random effect is not known yet; elsewhere mostly below 0.001. Large
  residuals (-6 to -30) agree within 0.001.
* **Dirichlet, blank ordinary residuals.** With a concentration of thousands and a strong random
  effect, RTMB's third integral (the mean, which nobody uses) meets a point where the inner
  optimisation fails, and the residual is lost although its own two integrals are right. Random
  data sets, 72 residuals each, blank ones: concentration 200: 0 (SD 1), 1 (SD 2); 2000: 0, 6;
  20,000: 9, 12. With SD 0.17: none. In the toy model the reason was often "extreme
  outlier", which is wrong; its prediction is not at the fitted random effect, opal's is. In
  the opal example with a concentration of 12,000 and sigma_R 0.4 and 1: 0 of 96 blank.
  A cure was tried in a script, not built: the index's method (longer walks until two agree) for the
  blank ones only. It gave 23 of 31 back, all within 0.001. The other 8 (SD 2) stayed blank:
  the longer walks meet failed optimisations there and give finite wrong values (1.3 to 2.5
  for -0.3 to 0.3), which do not agree with each other. This is M2, reached in a toy model.

## Last round: review of 0e4240d7 (no go), findings F1 to F7

* **F1, cause.** Beta-binomial with both shapes a, b far below 1: nearly all probability is on 0
  and on n (all fish left). The counts between have about a n / (k (n - k)) of the probability of 0,
  at least 4a / n. The walk stops where the probability has changed by exp(ytol), so with ytol 25
  it stops between the ends when 4a / n < exp(-25), and the other end is missed.
* **Is 50 always enough? No.** It fails for 4a / n < 2e-22: for example a share of 1e-15 with
  theta 0.01 and 400 fish gives 1e-19, so 50 holds there, but the bins' expected numbers are not on a
  fixed scale and `lf_addtocomp` can be smaller. Bound used: 25 + lambda log(n / (4 max(a, b))).
  max(a, b) is enough: from the end with the smaller probability b / a the gap is deeper by
  log(a / b), but what is missed is smaller by the same factor. 25 is the room left for what the
  random effects do to a and b. It exceeds 25 only where a bin and all after it are nearly empty.
  The multinomial has one peak: no gap. The Dirichlet is integrated, not walked.
* **F1, sweep.** 5 bins, 16 patterns of 1 to 4 empty bins (last, first, middle, mixed), shares
  1e-8, 1e-10, 1e-15, theta 0.01 to 1000, 1 to 400 fish, both ends of each range against the exact
  ones. Dirichlet-multinomial: 1399 of 86,254 wrong in 0e4240d7 (up to 0.75 in probability),
  0 now (largest error 6e-9). Multinomial, also fractional: 0 of 14,208 wrong. The only blanks are
  beyond 37. Whole model (the reviewer's `ab.R`): right in all six cases; 9.4 min, before 9.7.
* **F2.** Fixed step 0.3 as proposed; `maxit = 80 ytol` cannot be reached. The walks also get
  longer in smaller steps: from 100 to 300 `integrate()` missed the narrow part near the
  observation when the walk was much longer than needed, and an exact 8 was called an extreme
  outlier (mean exp(0.6 u)). Curved toys, 4 curves, errors 0.02 to 0.5, -4 to 8: 0 of 380 blank, largest error
  0.06 (Laplace; first walk below 2). Opal models: blank among residuals above 2, before / now:
  sigma_R 0.4: 0 / 0 of 39; 0.6: 2 / 0 of 35; 1: 10 / 0 of 42. A step of ytol / 300 is 3 times
  faster for extreme values, but made right residuals of 18 and 22 blank. Not used.
  Still blank, as "non-finite": exact 11 and more on the curve exp(0.6 u), which are log indices of 700.
* **F2, time.** 36 small opal models, one to six residuals above 2 each: 161 s before, 149 to 162 s
  now. One outlier in 14 indices, whole `opal_osa()`, before / now: 5: 4.1 / 4.9 s; 10: 4.5 / 8.1; 20:
  6.6 / 42; 45: 9.1 / 65. On Opakapaka a walk of 30 took 175 s, so an index residual of 20
  or more would take an hour or more there (scaled, not measured).
* **F3.** Checked with my own Monte Carlo (12,000 draws, first three index residuals, 16 models):
  largest error at sigma_R 0.2 / 0.4 / 0.6 / 1: 0.003 / 0.019 / 0.088 / 0.57 (median 0.22 at 1). Agrees with
  the reviewer's 0.004 / 0.02 / 0.09 / 0.86 and 1.26. Composition sizes are the reviewer's.
* **F5.** My count of blank ordinary Dirichlet residuals, of 128 each, neighbouring-bin SD 0.2:
  0 / 2 / 11 / 31 at concentration 300 / 1000 / 10,000 / 100,000; SD 1: 7 / 10 / 20 / 34.
* **F6.** Residuals between 2 and 3 change by up to 0.00004 / 0.003 / 0.036 at sigma_R 0.4 / 0.6 / 1; none below 2.
* **F7.** No change; see M2 below and "Limits".
* **Linear index** again, errors 0.02 to 1, -25 to 30.8: 0 of 84 blank or wrong, error at most 8.2e-6.
* **Tests** (extended on): `test-osa-random-effects.R` 1917, `test-osa-residuals.R` 159, `test-spec-osa-random-effects.R`
  112, `test-spec-349-osa-include.R` 108, `test-composition-schemes-reporting.R` 176, `test-model-weight-integration.R` 34
  (`opal_globals()`), no failures. On 0e4240d7 the four new sweeps fail (10, 3, 140 and 10 expectations). Mutations
  noticed: no gap, no 25, no shift, walks agree within 2, almost-zero limit 1e-7 and 0.03, outlier limit 33,
  the old step, the old walk lengths, `maxit` 200. Not noticed: agreement within 0.05 (no case differs).

## For the new engine (#300)

1. **Blank Dirichlet residuals.** RTMB loses a residual when only its unused mean integral
   fails. Longer walks on the logit scale until two agree within 1e-3, for the blank ones only,
   gave back 23 of 31 (all within 0.001) and would tell outliers from failures. An engine that
   does not compute the mean needs no cure.
2. **M2, a failed inner optimisation inside a walk.** RTMB drops the point but integrates up to it: a
   finite wrong value, with nothing in the result that shows it. Reached in a toy model
   (Dirichlet, SD 2 on the logit): single longer walks gave 1.3 to 2.5 where the exact values are
   -0.3 to 0.3. The rule that two walks must agree rejected all 8. The count
   walks have no such rule; never seen in an opal model (0 of 1248 walks). The new engine should
   stop at a NaN in the walk and say so.

## Time

Opakapaka, `rdev_y` random, 1197 residuals, loaded machine. **No full run was seen to its
end**: the run after was stopped by the 2 h limit of background jobs, the run before was
stopped by me after about 1 h. Estimated from six stretches of 8 residuals each (tape time
taken off), at 6d0d2710: before 6.1 s per residual, about 2.0 h; after 10.1 s, about 3.3 h
(1.6 times). The walk of 25 instead of 50 (10c4ec79) takes 28% less in two stretches of 8
late in the stream (108 to 84 s and 181 to 140 s, tape included): about 1.3 times.

Where it goes (profile): 97% is the objective, that is Newton steps with a sparse Hessian;
about 32 evaluations per bin at 6d0d2710, 25 now, 0.25 s each late in the stream and 1 ms at
its start. An evaluation with an impossible count costs no more than another.

`discreteSupport = 0:754` would need about 24 times the evaluations, some 80 h (scaled).

Large samples: the multinomial's number of evaluations grows with the square root of the
sample size; the Dirichlet-multinomial's can be the whole number of fish left in every bin,
because its distribution is wide: up to 4000 per bin for a sample of 4000 fish. Before,
it was a few tens at any size.

Final code, `opal_example_inputs()` (12 random deviations, 120 fish per sample, 48 LF and 48 WF
residuals, 48 indices), idle machine, seconds for the 96 composition residuals; before is
a582724a, two runs each: multinomial 16 / 13 before, 15 / 17 after; Dirichlet-multinomial
12 / 12, 28 / 22; Dirichlet 18 / 22, 123 / 121. All of `opal_osa()`: 26, 23 and 30 before; 28, 39
and 134 after. The reviewer measured 2.6, 3.6 and 8.7 times for 6d0d2710 on Windows.

Dirichlet (reviewer's numbers): 16 residuals of Opakapaka's first sample 35 s before,
436 s after, about 12 times; about 9 h for all 1197, scaled from these 16.

Index, 82 residuals, none above 2: 1022 s with the old call, 984 s with the new one, same
values. On this model one residual pushed to 8 took 32 s in the old call and 175 and 95 s for
the first two of its longer walks (busy machine), so some minutes per outlier.

## Limits and other findings

* If the inner optimisation fails at a count inside the walk, RTMB drops the point but still
  sums up to it with an extrapolated spline, and the residual is finite and wrong. The
  reviewer forced it on a sample of 50 fish: -2.52 and -1.66 instead of -3.9 to -3.6. Never
  seen in an opal model (0 of 1248 walks). RTMB returns nothing that shows it. For the new
  engine.
* Dirichlet accuracy: `integrate()` can miss its tolerance. Reviewer's scan of 60,000: up to
  0.005 below a concentration of 1e5, 0.014 up to 1e6, for residuals of ordinary size; at
  1e6, exact 5 and 7 came out as 5.6 and 7.7. My scan of 500 bins, 2 observations each:
  one error above 0.02 (exact 22.80, given 23.07, concentration 1.7e5).
* The index residual reaches about 31, not 36: two walks must agree (500 and 650).
* If every residual of a stream fails, RTMB itself stops with an error, as before.
* The SDNR leaves out blank residuals; the help says so.
* An existing test ("latent OSA does not announce ... rounding") stated that nothing is
  rounded. It now expects one message.
* No stored fit, article or reference value holds residuals of a fit with random
  effects: only `assessment_example.rds` has OSA residuals, from a fixed-effect fit.
* `vignettes/assessment-tools.qmd` said "Multinomial rounding follows the likelihood",
  which was not so; corrected.

## Tests

d3bab2d8, with `NOT_CRAN=true OPAL_EXTENDED_TESTS=true`: `test-osa-random-effects.R` 268
expectations, `test-osa-residuals.R` 159, `test-spec-osa-random-effects.R` 112, and 19 other files
(spec, likelihood, signature, model-weight-integration, fit-start-warnings), no failures.
Full suite not run here.

## dev

The diff merges into `upstream/dev` 59bd47ab with a conflict in NEWS.md only (dev has no
0.2.4 section). On that tree the new tests, `test-osa-residuals.R` and the length and
weight likelihood tests pass.
