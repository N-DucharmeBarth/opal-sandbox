# OSA residuals of compositions in fits with random effects (0.2.x)

**Defect** (`issue.md`; scripts beside it): `opal_osa()` calls `RTMB::oneStepPredict()` with `range = c(0, Inf)` for count compositions, and `.opal_ddirmult()` gives a density to counts above the fish that are left. Dirichlet-multinomial residuals are wrong without any warning, multinomial ones partly blank. In every version since 0.2.0.

**Affected:** only residuals of length and weight compositions in fits with random effects. Not fits, estimates, standard errors, fixed-effect residuals or index residuals: these must stay bit-identical.

**What right means.** The residual of bin j in a sample is the randomised quantile of the count given the counts of the bins before it, integrated over the random effects given the other data as `oneStepPredict()` defines it. Without random effects, or with random effects of nearly zero variance, that is exactly the sequential binomial (multinomial), beta (Dirichlet) or beta-binomial (Dirichlet-multinomial) distribution which opal uses for fixed-effect fits (`.opal_composition_pit()`). So the two routes can be checked against each other.

**To be right about**
1. Support: whole numbers from 0 to the fish left. One call has samples of different sizes; the support goes to the largest, and no sample gets density above its own remaining count.
2. **Fractional counts.** The fixed-effect route rounds multinomial counts and says so. The random-effect route does not ("The latent RTMB OSA path does not round observations"), and a fractional count is not in a whole-number support. Multinomial samples with an effective size that is not whole are common (`lf_var_adjust`, SS3 inputs). Decide what is statistically right, consistent with the fixed-effect route, and documented.
3. Samples left out, exhausted counts, empty last bins, a lambda of 0, several fisheries with different bins, length and weight together.
4. The Dirichlet (range 0 to 1): the proportion left is less than 1 after the first bin. Check it against exact values. Report; fix only if the change is as small.
5. The model checksum: `.opal_ddirmult()` is used in the model function. Stored fits must read without a warning, as before.
6. Fitting and simulation: the ordinary density bit-identical; objective, gradient and report unchanged.
7. Time: `opal_osa()` on Opakapaka with `rdev_y` random, before and after; and what a large sample size costs.

Principle of the project: statistical correctness comes before computational gains.
