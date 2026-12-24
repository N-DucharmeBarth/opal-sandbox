# opal_osa() gives wrong composition residuals for fits with random effects

Found 2026-12-24 in the stage 1a clean-up and reproduced separately. In every version so far, `dev` included. The fix goes into 0.2.4 (decided 2026-12-24).

## What happens

For a fit with random effects, `opal_osa()` computes the length and weight composition residuals with `RTMB::oneStepPredict()`. The exact range of each residual can be worked out for small cases. Through `opal_osa()`, 12 samples per case, 8 or 15 bins:

| Likelihood | Residuals | Outside the exact range | Of these blank |
| --- | --- | --- | --- |
| Dirichlet-multinomial | 454 | 344 (76%) | 0 |
| Dirichlet | 504 | 460 (91%) | 20 |
| multinomial, fractional counts | 476 | 182 (38%) | 20 |
| multinomial, whole counts | 476 | 19 (4%) | 0 |

Most wrong values look normal, so nothing warns. Only the blank ones do.

**Not affected:** fits, estimates and standard errors; residuals of fits without random effects, which use an exact calculation.

**Index residuals of the same fits** are right up to about 4, but larger ones are cut off without a warning: exact values of 5, 6 and 8 come out as 3.50, 3.49 and 3.93, so an outlier looks moderate. The cause is another one: `oneStepPredict()` integrates only the part of the density within its default `ytol`.

## Why

1. The call sums over counts as if they were continuous, from 0 to infinity (`range = c(0, Inf)`). They are whole numbers from 0 to the sample size.
2. `.opal_ddirmult()` gives a density to counts above the fish that are left, where it should give none.

## Fix

`discreteSupport` with whole numbers up to the sample size instead of the range, no density above the remaining count, and a correction of the same kind for the Dirichlet. With it, no residual of the cases above is blank or outside its range.

## Acceptance

* A test compares the one-step residuals with the exact ranges, for the multinomial and the Dirichlet-multinomial, with empty last bins too, and fails with today's code.
* The same for the Dirichlet.
* Time of `opal_osa()` on Opakapaka with random effects, before and after.
* Also in the new engine (#300).
