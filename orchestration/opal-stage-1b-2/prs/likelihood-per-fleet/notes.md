# Notes: a likelihood for each fleet

Branch `likelihood-per-fleet` (fork: `tmp-likelihood-per-fleet`), on `tmp-usability-fixes` c109e983. Brief: `brief.md` on the orchestrator's branch.

* **What refused:** `.opal_setup_check_likelihood_values()`, now for 0.2.0's engine only. The two places in `R/opal-legacy.R` belong to the adapter to 0.2.0's data,
  so they stay, with the same new text.
* **What assumed one value:** `init_from()` read one distribution for all thetas of a fit, and the texts on a missing theta and on one at its bound.
* **What did not:** records, constants, terms, residuals, simulation, `opal_data_weights()` and `opal_compare()` work by sample; the identity has the configuration.
* **Test of the sum** (`test-likelihood-per-fleet-v7.R`), default and legacy preset, each of the four options and each distribution: the terms of a fleet are
  identical to those of the model in which all fleets have its option. Objective and gradient are those of the plain model with the term of this fleet exchanged
  (1e-10 and 1e-8).
* **Weight compositions** have the same code, but no test of a mixed model of their own.
* **Not changed:** the distribution is for a fleet and a component, not for a year or a sex.
