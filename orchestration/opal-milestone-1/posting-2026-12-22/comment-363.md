Limits of `simulate()` that this issue has to settle. They are documented in the #356 pull request (PR 370) and were not in the scope above.

* **A prior on a random deviation block** makes `simulate()` stop, because a random value may be drawn only once. To do: it works, or `opal_setup()` refuses the combination with a message that says why.
* **Deviations shared by several steps** are drawn separately. The deviation map (#361) settles this: a shared deviation is one value.
* **Lambdas are not applied to the draws.** A recruitment lambda other than 1 implies a different SD in the objective (`sigma_r / sqrt(lambda)`) than the one the draws use, and observation lambdas are ignored. To decide: draw from what the weighted objective implies where that is a proper distribution (normal deviations and indices), or draw from the unweighted model and warn. Until then a warning when a lambda is not 0 or 1.

Penalties do not affect the draws. That is intended: they keep the optimiser away from impossible values and are not part of the statistical model.
