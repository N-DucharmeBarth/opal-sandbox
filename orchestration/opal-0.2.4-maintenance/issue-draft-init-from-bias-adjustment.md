<!-- Title: Carry an adjusted recruitment bias adjustment back into a configuration -->
<!-- Milestone: for the user to decide (suggested: with #361) -->

## Problem

`opal_bias_adjust(fit)` (#359) puts the adjusted values in the data of the fitted object (`bias_adj_y`, `init_bias_adj_a`). `init_from(cfg, fit)` copies only the parameters of a fit into a configuration. The configuration's `recruitment_bias_adjustment` and `initial_bias_adjustment` rows keep their old values, 1 by default.

A saved model is its configuration tables (DESIGN section 2, principle 1). A model that is adjusted, saved as its configuration and built again therefore runs with the old bias adjustment, and nothing says so. On the penalised Indian Ocean yellowfin model of #359 that is the difference between a B0 of 2.277e6 (adjusted) and 2.460e6 (b = 1).

`?opal_bias_adjust` shows the steps that carry the values over by hand.

## Proposal

One of:

1. `init_from(cfg, fit)` also copies the bias adjustment vectors, or
2. it leaves them and gives a message when the fit's vectors differ from the configuration's, or
3. a verb does it on request.

Option 1 changes the engine inputs of the configuration, not only its starting values, so it needs a decision. Under #361 the adjustment follows the estimation mode, which may settle the question: the values of a penalised fit would then be part of the fit's configuration.

## Acceptance

* A model adjusted with `opal_bias_adjust()`, written to a configuration and built again has the same objective at the same parameters, or a message says why not.
* Help pages of `init_from()` and `opal_bias_adjust()`; NEWS entry.
