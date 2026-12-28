# `opal_osa()` with random effects: two rare cases of wrong residuals without a message (precise index, very concentrated Dirichlet)

Both cases concern fits with random effects only, and unusual settings. opal 0.2.4 has both.

## 1. Index residuals: strong random effects and a precise index

**What happens.** RTMB evaluates the model at points along the log index and puts a spline through them. Where the density bends sharply the points are too far apart, and the residual is wrong without a message.

**Example.** One index value whose mean is log(0.2 + 0.8 exp(1.4 u)), with u from a standard normal distribution and an index SD of 0.02 (exact values by integration):

| Exact residual | 0.2.4 |
| --- | --- |
| 0 | 2.57 |
| 1 | 4.97 |

With an index SD of 0.2 the same values come out as -0.005 and 0.996.

**Where it matters** (4,790 small cases, one value and one random effect): errors above 0.1 begin at a random effect with an SD of 1.0 for an index SD of 0.02, and of 1.2 for 0.05 and 0.1. There were none at an index SD of 0.15 or more, or at an effect SD of 0.8 or less. In a small opal model an index of recruits at a sigma_R of 1 was off by up to 0.50 at an index SD of 0.1, and 0.12 at 0.3; none at a sigma_R of 0.6. No full assessment has been checked.

**The help gives too small an error for the Laplace approximation, too.** `?opal_osa` says about 0.1 at a sigma_R of 0.6. In small models it was up to 0.19 for an index of all ages and 0.30 for an index of recruits, and up to 1.6 for an index of recruits at a sigma_R of 1. This part cannot be repaired by finer steps.

**Until it is repaired:** with a sigma_R near 1, do not read an unusual index residual of a model with random effects as misfit without another check, as the help already says.

## 2. Dirichlet residuals: a concentration of about a million or more

**What happens.** The numerical integration can step over the very narrow peak. The residual then has the right sign but is too large, so an ordinary value looks like an outlier. The concentration of a sample is its sample size times exp(`log_lf_tau`): at a `log_lf_tau` of 0 that takes a sample size of a million, at its upper bound of 9 about 125 fish. The multinomial and the Dirichlet-multinomial are not affected.

**How often.** In small models none of 698 residuals was wrong up to a concentration of 1e6, 36 of 101 between 1e6 and 1e7, and 97 of 108 above that. None was wrong where the random effect clearly moves the bin. In a small fit at 1e7, 10 of 92 residuals were wrong (1.23 shown as 2.36) and 26 blank; the warning names only the blank ones. Whether real fits get there was not checked.

**Until it is repaired:** look at `log_lf_tau` before you read such residuals as outliers, above all when it is at its upper bound.

## What to do

The new engine uses finer steps for the index and scales the integration of the Dirichlet (#300). For 0.2.x: the same changes and the corrected numbers in the help, with the next maintenance release if there is one.

**Done when** the index example is within 0.05 of the exact values on `dev`, Dirichlet residuals at a concentration of 1e7 are right or blank, and the help has the new numbers.

Found in the review of #300. Related: #393.
