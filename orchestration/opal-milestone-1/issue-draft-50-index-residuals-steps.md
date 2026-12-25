# `opal_osa()`: index residuals with random effects can be wrong when the random effects are strong and the index is precise

**What happens.** For models with random effects, RTMB evaluates the model at points along the log index and puts a spline through them. Where the density bends sharply the points are too far apart, and the residual is wrong without a message. opal 0.2.4 and earlier versions do this. Models without random effects and composition residuals are not affected.

**Example.** One index value whose mean is log(0.2 + 0.8 exp(1.4 u)), with u from a standard normal distribution and an index SD of 0.02 (exact values by integration):

| Exact residual | 0.2.4 |
| --- | --- |
| 0 | 2.57 |
| 1 | 4.97 |

With an index SD of 0.2 the same values come out as -0.005 and 0.996.

**Where it matters** (4,790 small cases, one value and one random effect): errors above 0.1 begin at a random effect with an SD of 1.0 for an index SD of 0.02, and of 1.2 for 0.05 and 0.1. There were none at an index SD of 0.15 or more, or at an effect SD of 0.8 or less. In a small opal model an index of recruits at a sigma_R of 1 was off by up to 0.50 at an index SD of 0.1, and 0.12 at 0.3; none at a sigma_R of 0.6. No full assessment has been checked.

**The help gives too small an error for the Laplace approximation, too.** `?opal_osa` says about 0.1 at a sigma_R of 0.6. In small models it was up to 0.19 for an index of all ages and 0.30 for an index of recruits, and up to 1.6 for an index of recruits at a sigma_R of 1. This part cannot be repaired by finer steps.

**What to do.** The new engine uses finer steps (#300). For 0.2.x: the same change and the corrected numbers in the help, with the next maintenance release if there is one.

**Until then:** with a sigma_R near 1, do not read an unusual index residual of a model with random effects as misfit without another check, as the help already says.

**Done when** the example is within 0.05 of the exact values on `dev`, and the help has the new numbers.

Found in the review of #300. Related: #393.
