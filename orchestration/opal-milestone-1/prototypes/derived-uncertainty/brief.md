# Prototype: derived-quantity uncertainty on io-yft (brief, wave 3 orchestrator, 2026-12-17)

Sandbox-only prototype that informs #303 (post-fit reporting, stage 1b) and the later reference-point work. Never push to the opal fork. Any engine change stays in a local copy of opal.

## Context
* opal dev:
  * the `outputs` table (CONFIG-SPEC §5.11) sets which quantities are ADREPORTed; the default is 0.2.0's four series;
  * `R/dynamics.R` has the ADREPORT calls;
  * `R/opal-reference-points.R` has `opal_msy()`, a plain-R grid search over a harvest rate, per draw;
  * DESIGN §5.7: about 0.02-0.06 s of `sdreport` per reported value, and about 0.4 s per draw to rebuild the history in plain R.
* #303 now includes a post-fit function. It takes a fitted object plus extra `outputs` rows, rebuilds the model and runs `sdreport()` at the stored optimum without re-optimising. It refuses when the configuration differs in anything but `outputs`, or when the objective at the stored parameters differs.
* Model: the bundled io_yft fit (the 0.2.0-layout stored fit, or C2 from the bundled data). Use opal dev (5911102 or later). Run R with `--no-init-file`.

## Tasks
1. **Delta path (#303's post-fit route).**
   * From the fitted io_yft object, add extra reported quantities to a copy, then rebuild with MakeADFun at the stored parameters. Quantities: recruitment, numbers (all ages, then an age range), and, if cheap, vulnerable biomass by one fishery. Where `outputs` rows are still rejected in 1a, add ADREPORTs in a local engine copy.
   * Check the objective and gradient are identical at the stored parameters.
   * Run `sdreport()` two ways: reusing a stored Hessian (`hessian.fixed`), and recomputing it.
   * Report: time per reported value; total time for, e.g., numbers-at-age over all years; the cost of the Hessian against the cost of the report.
   * Check the estimates and SEs equal a build with those reports on from the start (same parameters).
   * Show a guard working: a configuration hash that excludes `outputs`, plus the objective check, catching a changed configuration (e.g. a changed prior).
2. **Draws path.**
   * Take 200 and 1000 parameter draws from the fixed-effect covariance, or the joint precision if random effects are present. Run `opal_msy()` per draw.
   * Report: time per draw and in total; the MSY, B_MSY, F_MSY (or U_MSY) and terminal B/B_MSY distributions; P(B < B_MSY).
   * Compare the delta-method SEs of the step 1 series with the draws' SDs for a few years.
3. **In-model MSY Newton solver (feasibility).**
   * In a local engine copy, behind a data switch, add an equilibrium yield function of a fishing multiplier (fleet weights fixed, as `opal_msy()` takes them) built from the model's own AD quantities: selectivity, M, weight, maturity and the stock-recruit relationship.
   * Solve dY/dF = 0 with a fixed number of Newton steps from a fixed start. Take the derivatives by AD where RTMB allows it, else by a central difference inside the tape, and say which.
   * ADREPORT MSY, F_MSY, B_MSY and terminal B/B_MSY.
   * Report:
     * agreement with `opal_msy()`'s grid at the MLE;
     * how many steps are needed and how sensitive it is to the start;
     * its delta-method SEs against the draws' SDs from step 2;
     * the added fn/gr cost per evaluation with the switch on and off;
     * how much code it is, and how readable (DESIGN principle 2; engine-readability matters to the user);
     * failure modes: an MSY at the F bound, a flat yield curve, a steepness near 1.
   * Say what a production version would need: multi-fleet allocation, seasons and partitions (DESIGN §6 and §7).

## Output
* Sandbox branch `claude/opal-milestone-1-derived-uncertainty`, folder `orchestration/opal-milestone-1/prototypes/derived-uncertainty/`:
  * the scripts;
  * `results.md`: a summary of 5-10 lines, a table per task, a recommendation for #303's design (Hessian storage, guard), and the in-model solver's feasibility verdict and rough size.
* Send the orchestrator one message with the summary. Don't quote external text. Then stay idle.
* Time budget: about 3-4 hours. If the solver is hard, report what blocks it rather than forcing it.
