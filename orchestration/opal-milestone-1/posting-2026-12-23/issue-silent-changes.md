Four places where opal changes a model without saying so. Each was recorded in an earlier review and never became an issue. All were reproduced on `dev` on 23 December 2026.

| # | What happens | Effect |
| --- | --- | --- |
| 1 | `init_from(cfg, fit)` drops the fit's initial fishing mortality and initial-age deviations when `cfg` has no rows for them | the rebuilt model starts close to unfished |
| 2 | `initial_state(cfg, deviations = TRUE)` writes deviations fixed at 0 with a bias adjustment of 1. Recruitment deviations fixed with `parameter_values(estimate = FALSE)` keep theirs too | initial numbers are multiplied by `exp(-sigma_R^2 / 2)`: 16% too low at `sigma_R` 0.6 |
| 3 | `parameter_values(cfg, ..., init = )` leaves a default prior centred on the old start | the prior pulls towards a value the user replaced |
| 4 | `opal_obj(..., model = "baseline")` with another growth option (Richards, K multipliers, SD growth) has another parameter layout, so the bundled map and bounds are not used | with a K multiplier, 0 selectivity values are estimated instead of 21 |

Also: the IO yellowfin article calls a bias adjustment of all ones "no adjustment"; it is the full adjustment.

## Proposal

Say so, and change no result of a model that is set up correctly:

1. A message that names each parameter of the fit that has no row in the configuration.
2. The verb writes a bias adjustment of 0 with deviations fixed at 0, by the rule of #359 and #361. Setup gives a message for deviations fixed at 0 whose adjustment is not 0. Imported models are not changed.
3. A default prior (origin `"default"`) moves with a new `init`, and the message says so. A prior set by the user stays.
4. A message that the bundled map and bounds do not fit this layout and were not used.
5. The sentence in the article.

## Acceptance

* A test for each that fails on `dev`.
* Tables, inputs, objectives and gradients of the bundled models and the articles unchanged, except where 2 and 3 apply; those are listed in the pull request.
* Message ids in CONFIG-SPEC section 9.

Before #320 is closed.
