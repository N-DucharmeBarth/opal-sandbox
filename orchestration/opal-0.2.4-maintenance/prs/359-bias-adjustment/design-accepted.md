# PR C: accepted design (orchestrator, 2026-12-22)

`design.md` is accepted, with its defaults for questions 1 to 5, and these changes:

* **Question 6, parameters at a bound.** Use the rule of `opal_check()`: a parameter it finds *strongly active* at a bound (`.opal_kkt_held()` and |gradient| above the tolerance, `R/opal-lifecycle.R`; a weakly active one stays in) is left out of the Hessian, both for the positive-definite test and for the SEs. A fit that `opal_check()` passes as converged at bounds must not fail here with `bias_adjust_hessian`. Share the code that finds them. A deviation that is itself at a bound has no usable SE: `NA`, and b = 0 as for a fixed one, with a note in the result. The help page says that the SEs are conditional on the parameters at bounds.
* **First fit not converged.** Say what happens when the first fit has not passed its check: an SE from a point that is not the optimum is not valid. Default: a classed error, `bias_adjust_not_converged`, when the first fit's KKT gradient (`max_gradient_kkt`, not the raw one, so a fit at bounds is not refused) fails the tolerance `opal_check()` uses.
* **Correctness.** `max_change` stays in the result, and the help page says what it means and that a second call iterates. The PR text gives the measured size of (a) stopping after one refit and (b) `"ramp"` against `"values"`, in B0, on opakapaka and io-yft.
