opal fits the Dirichlet-multinomial to whole-number counts, which `.opal_integerize_composition()` makes from proportions x sample size. For samples of whole fish this changes nothing. For samples that are scaled down or hold fractions, the tails round to 0, the fitted distribution is too narrow, and samples whose size rounds to 0 are left out. Nothing tells the user, apart from a count of the samples left out.

Size of the effect: samples of 1,000 fish with an SD of 4.00, scaled down to 5, 20 and 50 fish, give estimates of about 1.6, 3.5 and 3.8.

Decision (2026-12-22): 0.2.4 keeps the rounding and says so where it matters. The new engine fits the data unrounded under the default preset (#300).

## Do

`opal_setup()` gives one message per composition component when the Dirichlet-multinomial is used and, for at least one fitted fleet:

* the median sample loses more than 5% of its fish to bins that rounding empties, or
* a sample is left out because its size rounds to 0.

Direct calls of `prep_lf_data()` and `prep_wf_data()` give the same message. This is what reaches users of the 0.2.4 release, which is made from `main` and has no `opal_setup()`.

The check is by fleet. The message names the fleets, their median sample size and the share lost or left out, and gives the ways out: supply the number of fish measured, with `var_adjust` at 1, and let the model estimate the weight; combine length bins; or `weights(distribution = "multinomial")`. It takes the place of the present count of samples left out for the same fleets, so that a user does not get two messages about one thing.

Also: a sentence in the help of `weights()` and of `prep_lf_data()` / `prep_wf_data()`.

## Acceptance

* No change to any objective, data list or stored result.
* No message for whole-fish samples, for fleets that are not fitted, or for the multinomial and the Dirichlet.
* A test for each trigger, by fleet, and for a component where only one of several fleets is affected.
* A NEWS entry and the message's id in CONFIG-SPEC section 9.
