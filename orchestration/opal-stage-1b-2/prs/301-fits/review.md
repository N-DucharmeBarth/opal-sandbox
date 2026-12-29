# Review of part B2 of #301 (fits), usual reviewer

Head a857378b against 103bd2cf. Own installs of both commits. "Run" unless marked "read".

**Result: nothing blocking, one should-fix (a test), six nits. I found no wrong number.**

## Blocking

None.

## Should fix

**S1. No test notices when `opal_check()` judges the start and not the fit.** In
`.opal_model_diagnosis()` (R/opal-validation.R) I changed `.opal_numeric_pass(parameters, inputs)` to
`.opal_numeric_pass(x$parameters, inputs)`, so the population is that of the start. `test-values-v7.R` and
`test-spec-301-{check,fit,order,phases-profile,settings}.R` all pass.
*Effect*: the code is right today. With the mistake, a model that starts at a B0 of 120 (`engine_config()`), where
the catches cannot be taken, and ends in a sound fit fails its check; the reverse, a bad fit from a good start,
would pass.
*Fix*: one test with that model: `opal_diagnose()` of the unfitted object fails, the check of the fit passes and its
`max_harvest` is that of `opal_report(fit)$largest_harvest_rate`.

## Nits

* **N1. `scale = 1` does nothing in the spec tests.** Under testthat edition 3 (DESCRIPTION) `expect_equal()` ignores it
  and warns "Unused arguments (scale = 1)", 53 times over `-fit`, `-order`, `-phases-profile` and `-save`. The
  tolerances are relative, not absolute as written. I ran the 53 comparisons with absolute differences: all are
  within the written tolerance. Fix: `expect_lt(abs(a - b), tol)` through a small helper.
* **N2. Two more mistakes that these files do not notice.** (a) `of_biology()` in `.opal_check_values_v7()` reading only
  the *last* version (the first only is noticed, by the author's mutation; I did not repeat it): put the bad value in version 1
  once. (b) `settled` in `.opal_bias_engine_inputs()` in reverse order: use unequal bias values where one of them is
  named by its deviation. A third, a steepness limit of 0 instead of 0.2, was not noticed in these files either.
* **N3. Stale name.** The comment above `.opal_check_values_v7()` (R/opal-values-v7.R:64) names
  `.opal_biology_checks()`, which does not exist; it is `.opal_diagnosis()`.
* **N4. A fleet that finds little stock warns although its fit is sound.** All catches and B0 of `engine_config()` times 0.001
  (vulnerable stock below 1 unit, largest rate 0.21): the fit passes and warns "0.0001% of the catch"; times 0.0001 it fails
  `harvest_penalty`, where 0.2.0 passes. This is the 1e-6 in the denominator and is as decided (R29, R53). But
  the message then gives advice that does not help (units, lower bound of B0), and the help of `opal_diagnose()` only
  says "a fleet with almost no fish". Suggest a phrase in the help: less than about 1 unit of vulnerable stock.
* **N5. Attaching a wrong point** says "`obj` does not reproduce `opt$objective`": `obj` is not an argument of
  `opal_attach_fit(x, opt)`. The same on 0.2.0, so only if the texts are touched anyway.
* **N6. The warning on a weight of 0** ends "fix the corresponding parameters with parameter_values(estimate =
  FALSE)", which does not run as copied. It could name the parameter, e.g. `parameter_values(cfg,
  "length_comp_theta", estimate = FALSE, ...)`.

## Confirmed

* **The fit is right.** Own plain-loop model with index, compositions, priors, recruitment density and own Laplace
  approximation (Newton for the modes, half the log determinant), on the made-up `engine_config()`:

  | Case | Objective, own minus opal | Gradient | Estimates (own optimiser) | Standard errors |
  |---|---|---|---|---|
  | default preset, Dirichlet-multinomial | 0 | 6e-9 relative, away from the optimum | 1e-5 SE | all but two within 1e-3 relative (*) |
  | legacy preset, Dirichlet-multinomial | 5e-6 | 3e-6 | 2e-5 SE | within 3% by a coarser finite difference, not looked into further |
  | default, recruitment random | 3e-9; modes 1e-10 | 1e-5 relative | not run | opal's own Hessian of the marginal, 3e-12 |

  (*) My standard errors come from finite differences. The two are q (0.6%) and the last deviation (7%), whose exact value
  is 0.6, the prior's SD, because no data inform it; opal gives 0.6. The first version of my model had the
  concentration as n x theta; opal's is theta (the saturating form, as its source says). I corrected mine.
  Multinomial fits of this model end where the cap acts and fail their check, as they should; there my model has
  no cap, and I draw nothing from the comparison. Legacy preset with random effects: started, stopped, not compared.
* **Phases.** Two phases with B0 and the deviations held, `prior_mapped_only` on and off, penalised and random, legacy preset:
  each phase's objective equals that of 0.2.0 to the 9 decimals printed (one last digit apart). So the corrected sentence
  on R9 and #281 is true of 0.2.0.
* **Default engine unchanged.** 30 calls on base and head (fit, no check, check, report, diagnosis, start diagnosis,
  random effects, weight 0, catches times 8, 13 attachments, of which 11 are refused): identical values, messages, warnings,
  errors and printed output; only times and record ids differ. Files saved by one commit are read and checked by the other.
  The base reads a fitted file of the new engine with a warning and refuses to check it.
* **Checks.** B0 fixed at 400 to 40 on both engines: verdicts agree while the catch can be taken. At 165 0.2.0 fails (rates
  summed over fleets just above 1) and the new engine passes (largest rate at age 0.976), as decided. Below that the new
  engine fits, warns and fails where 0.2.0 stops at the start. No bad fit passed. A catch below 1 cannot slip through
  the `pmax(1, catch)` of `catch_reconstruction`: where the cap cuts it, the penalty fails first (read, by its formula).
* **Attachment.** Wrong objective, parameter, length, names, NA, bound and a foreign fit are refused with the text of 0.2.0.
* **Compression and settings.** User's compression 0 and 1: identical estimates and objective. All 12 settings of TMB are
  back after a fit, a failed set-up and an error inside; I did not interrupt a fit by signal.
* **R 4.5.3 and 4.6.2.** Fits (penalised and random) saved on each are read on the other: same report (1e-12), same checks,
  refit within 4e-10, attachment works.
* **Messages.** The advice on `initial_bias_adjustment` and on `recruitment_bias_adjustment` works when copied. Two indices
  that share one q, one with weight 0: rightly no warning.
* **The four corrected spec tests.** All four corrections are right (3.29e-7 recomputed; the other three read against
  code and ENGINE-SPEC), and `-fit` and `-check` still notice my mistakes in what they test.
* **Tests.** The files on objects, fits, phases, bias, bounds, lambdas, starts, `spec-301-*` and `values-v7`: 5,901 checks,
  0 failures, 2 skipped.
* **Mistakes on purpose.** 21 applied, 17 noticed; not noticed: S1, and the three of N2. Two more did not match the
  code text and were not applied.
* Help, NEWS text, ENGINE-SPEC and CONFIG-SPEC changes read against the code: they agree, apart from N4.

## Not checked

The large models and all times and memory in the PR text (Opakapaka, `io_yft`, `wcpo_bet`, case studies); extended
tests and those against 0.2.1; the whole suite; `R CMD check`; fits with partitions; interruption by signal; own
calculation of catch in numbers or `initial_f` in a fit.

Scratch: `/tmp/claude-0/s/001378285473/scratchpad/r301-or/b2*` (not deleted).
