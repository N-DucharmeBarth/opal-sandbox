# Notes: OSA residuals of compositions in fits with random effects (#393)

Branch `tmp-024-osa-random-effects` (fork), base a582724a, head 6d0d2710.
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
1e6: up to 5e-3 and 4 of 80 blank (integration fails).

## Before and after (opal model, `rdev_y` random with SD 1e-4, exact ranges)

Eight samples of 4 to 60 fish, 10 or 15 bins, LF and WF, 4 data sets; "outside" by more
than 1e-3 in probability.

| | n | blank before / after | outside before / after | largest distance before | SD before / after |
| --- | --- | --- | --- | --- | --- |
| multinomial, whole counts | 336 | 0 / 0 | 5 / 0 | 0.063 | 1.10 / 1.12 |
| multinomial, fractional counts | 336 | 4 / 0 | 138 / 0 | 0.44 | 0.94 / 1.12 |
| Dirichlet | 368 | 85 / 0 | 276 / 0 | 0.42 | 0.96 / 1.02 |
| Dirichlet-multinomial | 336 | 0 / 0 | 7 / 0 | 0.016 | 1.06 / 1.05 |

The issue's data give more (63 of 84 for the Dirichlet-multinomial, with a wider spread).

Issue's own data (12 samples of 8 bins, after): multinomial 78 residuals, 0 blank, 0
outside; Dirichlet-multinomial 78, 0, 0, mean 0.00, SD 1.08. (84 in the issue; the 6 others are
exhausted bins.)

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

## Time

Opakapaka, `rdev_y` random, 1197 residuals, loaded machine. **Neither full run was seen
to its end**: the run after was stopped by the 2 h limit of background jobs, the run
before was stopped by me after about 1 h. Estimated from six stretches of 8 residuals each
(tape time taken off): before 6.1 s per residual, about 2.0 h; after 10.1 s, about 3.3 h
(1.6 times). One evaluation takes about 0.25 s (5 Newton steps).

`discreteSupport = 0:754` would need about 24 times the evaluations, some 80 h (scaled).

Large samples: about 32 evaluations per bin in Opakapaka. The multinomial's number grows
with the square root of the sample size; the Dirichlet-multinomial's can be the whole number
of fish left in every bin, because its distribution is wide: up to 4000 evaluations per bin for a sample
of 4000 fish. Before, it was a few tens at any size.

## Limits and other findings

* **Index residuals of fits with random effects are capped near 3.7.** RTMB's walk stops
  at an objective difference of 10, so an outlier's distribution is cut off before its
  mode. Exact 4, 5, 6, 8 come out as 3.72, 3.75, 3.14, 3.68. Values up to 3.5 are right.
  `ytol = 50` in that call would probably cure it. Not changed (index residuals were to
  stay identical).
* A composition residual above about 8.2 is blank ("non-finite residual"), because RTMB computes 1 - p.
  Fixed-effect fits give a value there. A count residual below about -9 is given as about -9.
* An existing test ("latent OSA does not announce ... rounding") stated that nothing is
  rounded. It now expects one message.
* No stored fit, article or reference value holds residuals of a fit with random
  effects: only `assessment_example.rds` has OSA residuals, from a fixed-effect fit.
* `vignettes/assessment-tools.qmd` said "Multinomial rounding follows the likelihood",
  which was not so; corrected.

## Tests

`tests/testthat/test-osa-random-effects.R`: 8 tests, 60 expectations, about 150 s on the
loaded machine. With a582724a 10 failures by value, then the reporter's limit.
On the branch: the 28 residual, OSA, simulation, likelihood, golden, signature and spec
files passed with `NOT_CRAN=true OPAL_EXTENDED_TESTS=true`. `roxygenise()` leaves no change.
Full suite not run.

## dev

The diff merges into `upstream/dev` 59bd47ab with a conflict in NEWS.md only (dev has no
0.2.4 section). On that tree the new tests, `test-osa-residuals.R` and the length and
weight likelihood tests pass.
