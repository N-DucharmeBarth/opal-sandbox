# #411: notes

Branch `411-memory-setting` (fork: `tmp-411-memory-setting`) eaeaf5bf, on f45de1b1 with dev 0e9e676f.

* **Place of the setting:** an R option. `control` is replaced as a whole by `opal_fit(control = )`, goes to `nlminb()` and is in the key of the
  grid's checkpoints; `makeadfun_args` is part of the identity.
* **Value for chains:** taken when the functions for the sampler are made and carried with them; tested in a process of its own.
* **Key of the runtimes kept in the session:** has the option when it is off and there are random effects. A start is then checked once more.
* **Limit of the message** *(proposed)*: 8 GB for a fit = 3 x 250 bytes x operations x random effects. The operations are counted on the
  objective's tape (0.05 s on IO yellowfin), 5% more than the operation stack that the measurements used.
* **0.2.0's engine:** only the text and class of the error when the Hessian cannot be taped (decided 2026-12-31). When the system ends R there is no
  message. Tried in a real shortage, IO yellowfin with 256 random deviations and 5 GB: both engines give their text.
* **Checks:** whole suite 216 files, 55,202 checks, 0 failures, 42 skipped; `R CMD check` without vignettes and tests, 0 errors, 0 warnings, 2
  known notes. 18 mistakes on purpose, all noticed. Extended tests not run. `test-save-memory.R` takes 17 s.

## After the review (head below)

* Advice corrected: I had given the time of a gradient, not of a fit, although the hosted runs had both.
* **Long chain** (`long-chain.R`): `opal_mcmc(laplace = TRUE, metric = "unit")`, one chain, 150 iterations, tree depth at most 5, without bounds
  (#406), both ways at the same time on 4 cores. With saving 4,317 s, 4,371 gradients, 699 MB; without 3,503 s, 4,409 gradients, 3,217 MB: 19%
  less time. One pair; a second seed was stopped at two hours before it ended.
* The limit of the message is 4 GB for a fit *(proposed)*; it comes once for each model and session and names starts, profiles, grids and the models the session
  keeps. The key holds the value itself. A wrong value of the option stops only models with random effects.
* Whether the setting stays is asked of the project lead.

**Checks of e86f91af:** whole suite 216 files, 55,222 checks (from the results, one line for each file), 0 failures, 42 skipped; `R CMD check`
without vignettes and tests, 0 errors, 0 warnings, 2 known notes. Extended tests not run. The library was compared with the head before and after the run
(1,408 functions, none differs): a first run had used the code of 7cde8563, because the install had stopped, and is not counted.

## After Gemini (rulings at the end of `triage.md`)

* 1: in `opal_mcmc()` and `opal_attach_mcmc()` everything but the density that `laplace = TRUE` samples saves memory, whatever the option says; also the
  gradient at bounds. `opal_attach_mcmc()` was not in the report: it built the model again after sampling.
* 2: `.opal_any_random()`; 3: once in a session, again from 10% more on; 4: checked before the check; 5: tests of phases and profile, of reused
  checkpoints, no silent `try()`, and of what a sampler gets after it was written and read, under the opposite settings; 6: one wrapper, also for a
  sampler of the user, named `.opal_in_tape_settings()`; 7, 8 and question 1: texts.
* 9: to OPEN-ITEMS (#312): residual helpers make tapes outside the tape settings.
* Memory of a chain measured again: 2.7 GB without saving (was 3.2), 0.7 with. The times, 58 and 72 min, are those of 7cde8563's engine code.

**Checks of c04c5c1b** (with 0d78cec3 merged): whole suite 216 files, 55,325 checks, 0 failures, 42 skipped (from the results); `R CMD check` without vignettes
and tests, 0 errors, 0 warnings, 2 known notes; the library was the same as the head before and after. 14 mistakes on purpose, 13 noticed; the other one
(the message counts the operations of a model with 0 random effects) changes nothing that a user could see. Extended tests not run.

## After Copilot on pull request 446 (head d3b08846, with upstream's `dev` 864ed2ce merged)

* 4: `opal_mcmc()` makes the runtime after the checks of numbers, loaded opal, packages, effects, metric and portable settings; their order is as before.
* 5: a stored fit with random effects gets its Hessian taped, checked, before its objective is compared. On the new engine it already was. `rebuild_opal_object()`
  for the old class `opal_fit` still says that the objective differs; left as it is.
* 9: the test of both ways compares the standard errors of estimates and outputs; residuals come with #312.
* The new tests of 4 and 5 fail on the code before (7b3b17a2).

**Checks of d3b08846:** whole suite 216 files, 55,349 checks, 0 failures, 42 skipped (from the results); `R CMD check` without vignettes and tests, 0 errors,
0 warnings, 2 known notes; the library was the same as the head before and after. Extended tests not run.
