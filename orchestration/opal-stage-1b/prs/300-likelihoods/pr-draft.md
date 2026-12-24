# Likelihoods of the new engine (draft; step 1 only)

* Shared values: under the default preset the prior of a shared parameter counts once
  (R57). This belongs to the tables of #298, which was reviewed without it.
* Multinomial compositions: one function for fitting, simulation and residuals (R7).

Sources: the composition pipeline comes from opal 0.2.0, which was built on Darcy Webber's
`sbt`; constants added to compositions as in Stock Synthesis (Methot and Wetzel 2013).
One-step-ahead residuals follow Thygesen et al. (2017) and, for compositions, Trijoulet
et al. (2023); the split of a multinomial into binomials is that of RTMB.
