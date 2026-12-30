# `opal_mcmc()` warns about lambdas although every weight is at its default

**What happens.** With a model from `opal_setup()`, `opal_mcmc()` can warn "Likelihood/prior lambdas other than 1 temper the posterior." although the user changed no weight. The posterior is right; only the warning is wrong.

**Why.** A fleet without compositions still has a prior on its composition dispersion (`log_lf_tau`), and this unused prior is written with lambda 0. `.opal_lambda_tempered()` (`R/lambdas.R`) counts every prior lambda that is not 1, whether or not the parameter is used.

**Example.** The example of the NEWS section 0.2.9001 followed by `opal_mcmc(fit)`: the fleet `fishing_trol_2` has no compositions. Every default configuration with such a fleet should give the warning.

**What to do.** Do not count a lambda of 0 on a parameter that is not estimated and not used, or leave such a prior out. A weight that the user sets must still give the warning, also a lambda of 0 on an estimated parameter.

**Done when** the example samples without the warning, and tests cover a lambda set by the user on a used prior (0 and 0.5) and on a likelihood.

Found in the review of the pre-release 0.2.9001.
