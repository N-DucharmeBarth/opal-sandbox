# opal_osa() gives wrong composition residuals for fits with random effects

Found 2026-12-24 in the stage 1a clean-up and reproduced separately. In every version since 0.2.0, `dev` included. The fix goes into 0.2.4 (decided 2026-12-24).

## What happens

For a fit with random effects, `opal_osa()` computes the length and weight composition residuals with `RTMB::oneStepPredict()`. Their exact range is known for a model without random effects, so the same call can be checked there (12 samples of 8 bins, 84 residuals):

| Likelihood | Outside the exact range | Of these blank | SD of the others (should be near 1) |
| --- | --- | --- | --- |
| Dirichlet-multinomial | 63 | 11 | 0.79 |
| multinomial | 19 | 19 | (1.5 by the data simulated) |

The Dirichlet-multinomial values are finite and look normal, so nothing warns. The blank ones do give a warning.

**The Dirichlet** is wrong too: 54 of 56 residuals of a small case (found while fixing the other two).

**Not affected:** fits, estimates and standard errors; residuals of fits without random effects, which use an exact calculation; index residuals.

## Why

1. The call sums over counts as if they were continuous, from 0 to infinity (`range = c(0, Inf)`). They are whole numbers from 0 to the sample size.
2. `.opal_ddirmult()` gives a density to counts above the fish that are left, where it should give none.

## Proposed

`discreteSupport = 0:n` instead of the range, and no density above the remaining count. With both, all 84 residuals are inside the exact range (mean -0.04, SD 0.99), and all 348 of a second case with 30 bins (mean 0.02, SD 0.95).

## Acceptance

* A test compares the one-step residuals with the exact ranges, for the multinomial and the Dirichlet-multinomial, with empty last bins too, and fails with today's code.
* The same for the Dirichlet.
* Time of `opal_osa()` on Opakapaka with random effects, before and after.
* Also in the new engine (#300).
