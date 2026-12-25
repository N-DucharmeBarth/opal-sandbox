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
* Residuals of models with random effects (`R/engine-predict.R`): RTMB's `oneStepPredict()`, as
  opal 0.2.4 uses it, for indices and the three composition likelihoods. TMB 1.9.25 can end such an
  integral early where the model has no finite value, without a warning; opal reads what
  `tmbprofile()` prints and leaves that residual blank with a reason. A workaround until TMB says
  it itself (TMB issue: number to follow).
* An empty bin in a Dirichlet sample with `add_to_comp = 0` is now an error of `opal_setup()`
  (`setup_dirichlet_zero`): the objective was infinite. This is the one change for users of the
  0.2.0 engine.
* Rows that share a label must have the same prior under the default preset (R57). The error is in the
  new engine's tables; `opal_setup()` raises it from #301 on.

Left out, because it needs #301 or fits: the sentences of the help on Stock Synthesis's
`addtocomp` (R54) and the numbers on the Dirichlet's constant; and of the tests in ENGINE-SPEC
section 12, those that need fits: rounded against unrounded data on a real model, recovery with
fish outside the size range (#380), and the message when theta runs to its bound.

Files of #298 and #299 that change: see "Changed files of #299" in `notes.md`.

Sources: the pipeline of compositions, the index and the priors come from opal 0.2.0, which was
built on Darcy Webber's `sbt`; constants added to compositions as in Stock Synthesis (Methot
and Wetzel 2013). The Dirichlet-multinomial is the saturating form of Thorson et al. (2017).
One-step-ahead residuals follow Thygesen et al. (2017) and, for compositions, Trijoulet et al.
(2023); the split of a multinomial into binomials is that of RTMB. Residuals with random effects use
TMB (Kristensen et al. 2016) and RTMB; the ends of the sums, the repeats for outliers and the logits of
the shares come from opal 0.2.4 (#393).
