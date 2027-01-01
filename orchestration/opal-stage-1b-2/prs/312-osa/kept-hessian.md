# What the kept Hessian would need (an estimate, no code)

**What changes.** The Laplace value at a point needs the best random effects there, the objective, and the determinant of one Hessian. TMB calculates a Hessian in every step of the search for the best random effects: 3 to 4 per evaluation. With the Hessian of the neighbouring point as a fixed direction matrix, the search takes more steps (6 on Opakapaka), but each only needs a gradient. Then one Hessian for the determinant. The formula stays TMB's.

**Two ways to build it.**

1. *A better start, TMB does the rest.* Our search runs first and gives TMB the random effects it found; TMB then has to find them good enough at once. TMB's value is used, so no number can come from our own code unless the start leads to another solution. To be tried first: whether TMB then calculates one Hessian or two. `oneStepPredict()` makes its own model and sets its own start, so we would have to change a function inside RTMB or copy it.
2. *Our own evaluation.* Our function gives the value to `tmbprofile()` or to a walk of our own. This also needs a copy of the part of RTMB that makes the model with the observations as parameters.

**Code.** The search with a limit of steps, a check and the way back to TMB: about 60 to 80 lines. The connection to RTMB: 50 to 100 lines that depend on its insides and have to follow its versions; this is the larger burden. Tests: the same numbers as TMB on all cases of `test-engine-predict.R`.

**Where it could give another number.**

* *Two solutions for the random effects.* A search with a fixed matrix can end in the other one. TMB can too. Both are rare in models with cohorts (see `study/`), and neither is seen.
* *A solution that is not a minimum, or a stop too early.* To be excluded by a limit on the gradient as strict as TMB's (1e-8) and by a Cholesky factor of the last Hessian; otherwise TMB's own evaluation.
* *A failed evaluation.* opal now reads from what TMB prints whether a walk failed. Our own evaluation would have to report it itself: simpler in way 2, unchanged in way 1.
* *The kept factor.* Matrix stores a factor in the matrix, which TMB then changes in place. My first trial had the determinant wrong by 0.009 for this reason. A test has to compare the determinant with one from a fresh copy.

**What it gives.** Opakapaka: 0.25 to 0.08 s for an evaluation, 3.3 times faster, measured for one point near the fit and not for whole residuals. IO yellowfin: not measured; the Hessian takes 4.3 s and a gradient 0.013 s, so an evaluation can not go below about 4.3 s.

**Against it.** The decision of 2026-12-25 was to take these residuals from TMB and to have no calculation of our own to maintain. Way 1 keeps to its purpose, way 2 does not.

**Order proposed.** First several cores (no new numerics, 2.6 times faster on 3), then way 1 if indices of large models are to be exact as a routine.
