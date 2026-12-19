# opal_fit(): retry the final attach from the fitted random effects

Closes #350.

`opal_fit()` ends with `opal_attach_fit()`, which rebuilds the runtime at the configured random effects (rdev = 0, on purpose: #261, an attach does not depend on the earlier fit). On a large random-effect model that fresh inner optimisation can fail at the converged parameters even though the optimised runtime solved it: on the io-yft model at the Laplace optimum, from rdev = 0 the objective is NaN (inner Newton starts where harvest rates exceed 1), while from the conditional modes it is 12429.26447.

Now `opal_fit()`'s final attach, only if the fresh-start attach errors, retries once from the modes of the runtime it has just optimised and says so with a message ("The final attach from the configured random effects failed: ... Retrying from the fitted random effects."). If the retry fails too, the error names both attempts. The retry is recorded in `fit$diagnostics$optimisation$attach` (`retried`, `error`); this also covers each fit of `opal_multistart()`, `opal_profile()` and phased fits. Documented in `opal_fit()` and `opal_attach_fit()`.

* Internal `.opal_attach_fit(random_start = )`; the public `opal_attach_fit()` is unchanged and never retries. An attach that succeeds is unchanged to the last bit (`last_par_best` identical to dev), so #261 holds.
* After a retry `last_par_best` is path-dependent: it differs from a plain fit's in about the ninth digit (reviewer measured 1.7e-9 on both the small model and opakapaka; `fit$opt` identical; OSA residuals equal to print precision, report within relative 1.7e-9). Such a fit may not re-attach from the configured random effects with the public `opal_attach_fit()` (it fails as the fit did on dev); `opal_read()` rebuilds it from the stored modes.
* The retry rebuilds a whole runtime, so it costs the failed first attempt plus a full attach (io-yft: failure at about 57 s, total 114-193 s depending on the machine).
* Any error of the first attempt is retried (not only inner-optimisation failures); a retry of a deterministic error fails again and reports both.

NEWS: `opal_fit()` retries its final attach from the fitted random effects if the attach from the configured start fails, with a message and a record in `diagnostics$optimisation$attach` (#350).

## Verification (base upstream/dev b69f483b)
* `tests/testthat/test-attach-random-start.R` (19 expectations): the direct tests of `.opal_attach_fit()` with a mocked failure (fresh start first, modes only after an error, both-failed message, public function never retries, a wrong-length start errors from the retry, a successful attach ignores the offered start) and a test through `opal_fit()` on `small_opal_object(TRUE)` whose mock fails only the first attempt: the retry starts from the optimised modes, `fit$opt` is identical to the plain fit's, `last_par_best` agrees to 1e-6, the record is stored. Without the wiring (`random_start = NULL`) it fails.
* #261 test passes. Full suite (13236 expectations, 0 failures, 58 skips) and R CMD check (no tests or vignettes: 0 errors, 0 warnings, the 2 NOTEs already on dev).
* io-yft (measured, not a test; too slow): study inputs `02b-re-warm.rds` / `02b-re-warm-sd.rds`, `.opal_attach_fit()` on the unfitted random-effect object at theta*: the fresh start fails ("non-finite objective ... inner optimisation failed"), the retry succeeds, Laplace objective at theta* 12429.26447272. Without the harvest-rate cap (#351) the fresh start gives NaN.
* Simulation of an opakapaka random-effect fit errors on dev too ("number of items to replace is not a multiple of replacement length" in `do_dynamics`); pre-existing, not part of this PR.
