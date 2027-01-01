# Usability fixes before the pre-release 0.2.9003

From `../new-engine-article/usability.md` (numbers as there): a reviewer used the new engine as a new user would. Asked for by the project lead, 2027-01-01. Small and safe only: **no result, no default and no decided name changes.**

Base: `dev` 09672bb7 with `301-followups` (91d7a850, opal pull 450) merged. Branches in the fork: `tmp-usability-fixes`, then `usability-fixes` for the pull request.

| | What | Ruling |
| --- | --- | --- |
| 1 | Failed check on the gradient | The warning names the gradient, the limit and, without random effects, `newton_steps = 5`; the same in the profile's message. The default of `newton_steps` is a question for the project lead: do not change it |
| 2 | `plot(fit)` on the new engine | Refused with `opal_engine_unsupported` and #311. `fitted()` and `residuals()` too, if that is a few lines and R's generics allow it cleanly |
| 3 | Deviations as random effects | `parameter_values(random = )` writes the column, with its checks; the print of the setup says how many are random; `?recruitment` names it |
| 4 | Biomass with standard errors | `opal_derived(fit, "outputs")` calculates them when they are missing, with a message that says so and how to keep them in the object |
| 5 | `opal_fit(setup)`, `opal_fit(cfg)`, `opal_obj(cfg)` | A clear message with the chain of calls. Nothing is built silently |
| 6 | Setup recommends `opal_bias_adjust()` | Not here: #361 makes it work on the new engine |
| 7 | Print of `opal_compare()` | Fewer columns, as proposed; the data frame keeps all. **`delta` with other weights stays as it is:** given with a note, a decided rule (see its help); make sure the note stands beside the table |
| 8 | Names of the bundled Opakapaka | Not here: #433 |
| 9 | Posterior `parameters` | Names and values belong together. Quantiles in the natural unit; mean and SD there only from the draws themselves, if they are at hand. If it is not small, tell me: it goes to #311 |
| 10 | Empty messages, "Active parameters: NA" | As proposed |
| 11, 12, 13 | Nearest name, `K`, `readRDS()` | As proposed |
| 14 | Profile of a fixed parameter, axes | Worker of the profile plots |
| 15 | What to do after a failed MCMC check | Worker of the MCMC check |

A test for each. Snapshot and message tests of today's engine: a changed text is fine, a changed number is not. Files concerned side by side, whole suite from the results, R CMD check. Notes, draft of the pull request (not "closes": "part of #301"), a walk-through in plain words, into this folder on your branch of the sandbox. Head in at most 6 lines. No other agents.
