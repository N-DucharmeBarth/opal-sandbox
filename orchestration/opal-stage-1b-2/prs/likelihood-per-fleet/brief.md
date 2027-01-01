# A likelihood per fleet for compositions (new engine)

ENGINE-SPEC section 1 *(proposed, #300)* lets the rule go that `distribution`, `n_cap`, `add_to_comp` and `tails` take one value per component. The engine has them per sample since #300, but `opal_setup()` still refuses them (`.opal_setup_check_likelihood_values()`, and two places in `opal_from_legacy()`). Found through the article on the new engine and a question of the project lead (2027-01-01): a fleet whose Dirichlet-multinomial `theta` has no finite optimum should be able to take the multinomial alone. SS3 chooses the distribution per fleet, MFCL one for all lengths and one for all weights with parameters by group of fisheries.

**Trial of the orchestrator:** with the check switched off, quickstart Opakapaka fits with `fleet_1` Dirichlet-multinomial and `fleet_3` multinomial, each judged by its own (`opal_data_weights()`).

**Do:** on `engine = "event_walk"` each fleet (and group) has its own value of the four; 0.2.0's engine refuses as today, with a message that names the new one. `weights(target = , distribution = )`: the `theta` rows of a fleet follow its distribution (none for the multinomial). Look at everything that assumes one value: setup messages, `opal_data_weights()`, `opal_compare()` (comparable observations and constants by fleet), `init_from()`, outputs, simulation, residual functions, the record of a fit, identity. No default and no number of an existing model changes.

**Tests:** the objective of a mixed model is the sum of the fleets' terms of two models with one distribution each, at the same parameters; gradient; each of the four alone; all fleets equal gives today's numbers exactly. Spec, help of `weights()` with a minimal example and when to use it (a fleet whose theta sits at its upper bound), NEWS, the message for theta at its bound.

Own branch `tmp-likelihood-per-fleet` on `tmp-usability-fixes`, after the usability fixes are done; one reviewer, no Gemini. Not needed for 0.2.9003, welcome if ready.

**Second trial (default preset, Opakapaka from plain tables, commercial selectivity mirrored, 2027-01-01):** `weights(cfg, "length_composition", target = "commercial", distribution = "multinomial")` takes away the commercial `length_comp_theta` row by itself. Both Dirichlet-multinomial: commercial theta 8103 at its bound, no standard errors, B0 4,465 t, 84 parameters. Mixed: research theta 31.2 (SE 8.7), B0 4,511 t (SE 218), 83 parameters, nothing at a bound. Use it as the help's example and as a test.
