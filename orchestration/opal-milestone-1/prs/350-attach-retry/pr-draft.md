# opal_fit(): retry the final attach from the fitted random effects

Closes #350.

`opal_fit()` ends with `opal_attach_fit()`, which rebuilds the runtime at the configured random effects (rdev = 0, on purpose: #261, an attach does not depend on the earlier fit). On a large random-effect model that fresh inner optimisation can fail at the converged parameters even though the optimised runtime solved it: on the io-yft model at the Laplace optimum, from rdev = 0 the objective is NaN (inner Newton starts where harvest rates exceed 1), while from the conditional modes it is 12429.26447.

Now `opal_fit()`'s final attach, if (and only if) the fresh-start attach errors, retries once from the modes of the runtime it has just optimised, and says so with a message ("The final attach from the configured random effects failed (...); retrying from the fitted random effects."). Internal `.opal_attach_fit(random_start = )`; the public `opal_attach_fit()` is unchanged and never retries. A successful attach is unchanged to the last bit (`last_par_best` identical), so #261 holds. Simulation and OSA read the attached state, which is unchanged.

NEWS: `opal_fit()` retries its final attach from the fitted random effects if the attach from the configured start fails (#350).

## Verification (base upstream/dev 12864ad3)
* New `tests/testthat/test-attach-random-start.R` (10 expectations, small opaka random-effect model, fresh start forced to fail by a mock): fresh start first, then the modes only on failure, with the message; the public function never retries; a length mismatch is not retried; a successful attach does not depend on the offered start. Errors on `dev` (`.opal_attach_fit` missing).
* #261 test ("a refit optimises and attaches independently of the earlier fit") passes; full suite: 12628 expectations, 0 failures, 57 skips (opt-in gates and data skips as on dev).
* R CMD check (no tests/vignettes, offline): 0 errors, 0 warnings, 2 NOTEs (`.renvignore`; `head`/`tail` imports), both already on `dev`.
* io-yft (measured, not a test; too slow): study inputs `02b-re-warm.rds` / `02b-re-warm-sd.rds`, `.opal_attach_fit()` on the unfitted random-effect object at theta*: the fresh start fails ("non-finite objective ... inner optimisation failed"), the retry succeeds, and the Laplace objective of the attached runtime at theta* is 12429.26447272 (193 s in total, mostly the failed first attempt). Without the harvest-rate cap (#351) the fresh start gives NaN, as in the study.
* Small model with a forced retry: `last_par_best` identical to the plain attach (max abs difference 0, objective difference 0), so simulation and OSA, which read the attached state, are unaffected by construction. `opal_osa()` itself was started on both attached objects but stopped after >20 min (random-effect OSA is slow), so it was not compared.
