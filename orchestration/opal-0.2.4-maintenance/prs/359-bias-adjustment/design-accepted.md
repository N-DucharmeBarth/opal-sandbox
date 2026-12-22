# PR C: accepted design (orchestrator, 2026-12-22)

`design.md` is accepted, with its defaults for questions 1 to 5, and these changes:

* **Question 6, parameters at a bound.** Use the rule of `opal_check()`: a parameter it finds *strongly active* at a bound (`.opal_kkt_held()` and |gradient| above the tolerance, `R/opal-lifecycle.R`; a weakly active one stays in) is left out of the Hessian, both for the positive-definite test and for the SEs. A fit that `opal_check()` passes as converged at bounds must not fail here with `bias_adjust_hessian`. Share the code that finds them. A deviation that is itself at a bound has no usable SE: `NA`, and b = 0 as for a fixed one, with a note in the result. The help page says that the SEs are conditional on the parameters at bounds.
* **First fit not converged.** Say what happens when the first fit has not passed its check: an SE from a point that is not the optimum is not valid. Default: a classed error, `bias_adjust_not_converged`, when the first fit's KKT gradient (`max_gradient_kkt`, not the raw one, so a fit at bounds is not refused) fails the tolerance `opal_check()` uses.
* **Correctness.** `max_change` stays in the result, and the help page says what it means and that a second call iterates. The PR text gives the measured size of (a) stopping after one refit and (b) `"ramp"` against `"values"`, in B0, on opakapaka and io-yft.

## Rulings on the spec-test author's questions (2026-12-22)
1. **Who is warned.** `bias_adjust_below_one` counts integrated deviations (in `random`) and, in `opal_mcmc()`, sampled ones. In a random-effect fit, initial deviations that are estimated as penalised fixed effects do not count: b = 1 is not right for them.
2. `bias_adjust_not_converged` is raised by both exports.
3. **Deviation at a bound.** The result of `methot_taylor_ramp()` and the provenance have `at_bound`, a list with the indices per block (`rdev_y`, `init_rdev_a`; `integer(0)` for none). Such a deviation has SE `NA`, b = 0, `ramp_y` = 0 and is left out of the ramp fit, as a fixed one.
4. **`max_change`** compares like with like: the values that the same `form` gives at the refit against those used, over steps and, where adjusted, initial ages. So under `"ramp"` it is ramp against ramp for the steps, and does not include the ramp's lack of fit (`rmse` holds that).
5. **One refit or more: OPEN.** The issue says b moves by at most 0.002 after one refit; the test author saw 0.06 on opakapaka from b = 1. Measure `max_change` and B0 after 1, 2, 3 ... refits until b settles, on opakapaka and io-yft. The user's principle (statistical correctness first) applies: the user decides the default from these numbers. Until then keep one refit, with the loop written so that iterating to a tolerance is a small change.

### Ruling 5, continued: the interface
Numbers in `refit-table.md`. `opal_bias_adjust(fit, form, max_refits = <default>, tolerance = 1e-3, ...)`: refit until `max_change <= tolerance` or `max_refits` is reached. `max_refits = 1` is the single refit. The provenance records the number of refits, `max_change` and whether the tolerance was met; not meeting it with `max_refits` above 1 is a message, not an error. **Only the default of `max_refits` is open (1 or 5): the user decides.** Use 5 until then (the orchestrator's recommendation, by the correctness principle).

## Rulings after the reconciliation (2026-12-22)
* **#368, fields.** A sample counts if the likelihood uses it, so the helper reads what the likelihood reads (`lf_n_fi`, `lf_n_int_fi`, `lf_year_fi` and the `wf_` ones), and the flat fields only where `opal_model()` itself falls back to them.
* **#368, refits.** `opal_bias_adjust()` raises `composition_no_catch` at most once per call: the refits do not change the compositions or the catch.
