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

## Added: the last step of a fit (decided by the project lead, 2027-01-01)

**"Yes, take the last step automatically but record that it took the step."** On the new engine, without random effects, `opal_fit()` takes Newton steps by itself when the optimiser stops with a largest gradient above the limit of the check. This is the one change of a default in this pull request.

* *(my ruling)* `newton_steps = NULL` as the default: at most 5 steps, only if the gradient (without parameters held at a bound with the gradient pointing outwards, as in the check) is above the limit that applies to this fit (`check_args` included; 0.001 otherwise). A number is taken as it is today; 0 switches it off. 0.2.0's engine: `NULL` is 0. Random effects: none, without a warning (the warning stays for a number that the user gives); #314 later.
* In phases only after the last one, and with several passes after the last, as today. Profiles, grids, several starts and refits of the bias adjustment go the same way; look at each for a 0L or 5L of its own.
* **The record:** in the fit (steps taken, gradient before and after, and that opal did it, not the user), in `print()` and `summary()` in one line ("Newton steps: 1, taken by opal; largest gradient 0.0014 before, 1e-07 after"), in `opal_fit()`'s message, and in the column of `opal_compare()`; saved and read back.
* `check = FALSE`: the steps are taken all the same, because the fit should not depend on whether it is checked.
* A step that fails (Hessian not positive definite, objective not lower) leaves the fit as the optimiser left it; the check then fails as today and the message says that the step was tried.
* Tests: gradient above and below the limit, off, both engines, random effects, a parameter at a bound, a failed step, phases, a profile, the record after saving. Time of the whole suite before and after.
* Permanent home: the rule in `dev/CONFIG-SPEC.md` or `dev/ENGINE-SPEC.md`, where fits of the new engine are described, and the help of `opal_fit()`; NEWS in the draft.

## Added from the article (`../new-engine-article/findings.md`), 2027-01-01

* **`theta` of the Dirichlet-multinomial at its upper bound** gets a message of its own: these samples scatter no more than random samples of fish; fix it there (the call with the version), or use the multinomial (the call; for all fleets of the component, because the new engine takes one distribution each). Not "widen the bounds". No default changes.
* **A refused function that advises `engine = "0.2.0"`** says that this is another model under the default preset (its results differ), and does not promise that the configuration runs there unchanged (rows added to `outputs`).
* What else in the findings is small and only a text: as you see fit, listed in the notes.
