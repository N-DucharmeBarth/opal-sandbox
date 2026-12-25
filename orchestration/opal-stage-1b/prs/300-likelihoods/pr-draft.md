# Likelihoods of the new engine (draft; steps 1 and 2)

The objective of the new engine: seven weighted terms (recruitment, initial recruitment,
prior, penalty, index, length and weight compositions), whose sum equals opal 0.2.0's for the
four bundled models under the legacy preset. Nothing uses it before #301.

* One function per likelihood fits, simulates and gives residuals (R7): multinomial,
  Dirichlet-multinomial (saturating form, unrounded data under the default preset) and
  Dirichlet. `R/engine-likelihood.R`, `R/engine-objective.R`.
* Simulated samples have n fish, rounded up or down at random. Simulated data and residuals
  follow the weights (lambda) for indices, deviations and the multinomial, and warn where they
  cannot.
* Samples below one fish have no residual, and one message says how many.
* Setup says which Dirichlet samples have empty bins (`setup_dirichlet_empty`).
* `simulate()` keeps fixed random deviations at their values, and stops when random deviations
  share a value or have a prior.
* The prior of a shared parameter counts once under the default preset (R57). This belongs to
  the tables of #298, which was reviewed without it.
* Residuals of models with random effects: open.

Files of #298 and #299 that change: see "Changed files of #299" in `notes.md`.

Sources: the pipeline of compositions, the index and the priors come from opal 0.2.0, which was
built on Darcy Webber's `sbt`; constants added to compositions as in Stock Synthesis (Methot
and Wetzel 2013). The Dirichlet-multinomial is the saturating form of Thorson et al. (2017).
One-step-ahead residuals follow Thygesen et al. (2017) and, for compositions, Trijoulet et al.
(2023); the split of a multinomial into binomials is that of RTMB.
