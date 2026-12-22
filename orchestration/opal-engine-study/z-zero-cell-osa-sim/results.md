# Worker Z: zero-count cells, OSA and simulation through opal's own functions

All numbers **measured** in this container (1 core), opal 361e3e9 (`R/` from `git clone` of upstream, checked out at 361e3e9), R 4.6.2.
Libraries: `z-lib-base` (361e3e9 unpatched), `z-lib-patched` (361e3e9 + `dm-zero-cell.patch`, applied with `patch -p1`; the shortcut is switched on **by `options(opal.skip_zero_cells = TRUE)`, not forced in code**). `z-lib-patched2` = patched + `osa-full-likelihood-scope.patch` (prototype, below).
Model: bundled `io_yft_data` (C2, 1114 composition rows x 39 bins, `lf_switch` 1 = multinomial). Three cases, each fitted once with the unpatched library (`scripts/01-fit.R`, `opal_fit(newton_steps = 0)`, ~85-90 s each; optima in `output/opt-*.rds`):

| case | data | objective at optimum |
| --- | --- | --- |
| `DM` | `lf_switch <- 3` (Dirichlet-multinomial on `lf_obs_ints`; 36403 of 43446 cells are exact 0) | 34739.13 |
| `MN` | bundled, `lf_switch = 1` | 14406.58 |
| `MN0` | `MN` with the 1e-10-scale cells (`prep_lf_data()` pseudocounts, `lf_addtocomp`) set to exact 0 in `lf_obs_flat` (33392 cells) | 14406.58 |

Note: in the bundled multinomial data **no cell of `lf_obs_flat` is exactly zero** (smallest 1.66e-10), so the patch's `x > 0` test finds nothing to skip for `MN`; `MN0` is the case that exercises the multinomial shortcut. The DM integer counts are exact zeros.

## 0. What opal 361e3e9 offers (differs from the brief's wording)

* There is **no `opal_residuals()`**; the OSA function is `opal_osa(x, seed, conf, name)` (`R/opal-residuals.R:222`, `@export`). Fixed-effect fits get "exact conditional CDF" residuals (`.opal_composition_pit`, no tape, no method choice); fits with random effects call `RTMB::oneStepPredict` with `method = "oneStepGeneric"` hard-coded (`R/opal-residuals.R:271` CPUE, `:325` compositions). **No other OSA method is selectable through opal.**
* There is **no exported observation simulator** (`grep` of NAMESPACE and `R/`: `simulate` is only `stats::simulate` of an ARIMA fit in `R/projections.R:376`; `simref` appears only in the `.opal_dmultinom` guard, `R/osa-distributions.R:34`). The only simulation path is the RTMB object `opal_rtmb(x)$simulate()`. Task 1's simulation comparison therefore uses `opal_rtmb(fit, fresh = TRUE)$simulate(par)`; this is the deviation from "opal's own functions only" and is forced by the absence of one.

## 1. Patch vs no patch at the optimum (`scripts/02-compare.R`, `03-diff.R`; `output/02-compare-*.rds`, `output/03-diff.csv`, `output/03.log`)

Fit attached at the stored optimum with `opal_attach_fit()` in each setting (no re-optimisation). Settings: base, patched with option off, patched with option on.

| case | base vs patched-on: objective rel. diff (opt / perturbed) | gradient rel. diff, max abs/max abs (opt / perturbed) | `opal_osa` max abs diff (finite residuals) | `simulate` same seed |
| --- | --- | --- | --- | --- |
| DM | 0 / 0 | 1.6e-11 / 4.7e-16 | 0 (24793) | identical (`identical()` TRUE) |
| MN | 1.3e-16 / 3.8e-16 | 6.0e-11 / 5.4e-16 | 0 (24963) | identical |
| MN0 | 2.5e-16 / 0 | 2.6e-11 / 1.4e-16 | 0 (24963) | identical |

* Base vs patched-with-option-off: every difference is exactly 0 (gradient, objective, OSA, simulation).
* "perturbed" = optimum + N(0, 0.02) (seed 2). The optimum-gradient relative difference (1e-11) is relative to a gradient that is itself ~2e-3 (`gr_max_abs_opt` in the csv): absolute differences ~1e-13.
* OSA for these fixed-effect fits (`source` = "exact conditional CDF") reads only `obj$report()`, so the likelihood never enters; identical residuals here do not test the guard (section 3 does).
* Simulation compared: `lf_obs_ints` / `lf_obs_flat` and `cpue_log_obs` from `obj$simulate(par)` with `set.seed(7)`.

## 2. OSA methods opal permits for compositions (361e3e9)

* `opal_osa`: fixed effects, no method (closed-form PIT; `R/opal-residuals.R:304`, `.opal_composition_pit`). Random effects: `oneStepGeneric` only, hard-coded (`R/opal-residuals.R:325`, `discrete = family != 2L`). Opal does not expose `method`, so it neither refuses nor allows `fullGaussian` / `oneStepGaussian` for any family.
* The only refusal in opal's code: Dirichlet-multinomial, `R/osa-distributions.R:9` `if (ncol(x@keep) != 1L) stop("Dirichlet-multinomial OSA requires method = 'oneStepGeneric'.")` (`.opal_ddirmult`, osa branch). The multinomial has **no refusal**: `.opal_dmultinom` (`R/osa-distributions.R:33-36`) hands osa input straight to `RTMB::dmultinom`.
* Forcing each method on the built object (`scripts/04-guard-probe.R`, `RTMB::oneStepPredict(opal_rtmb(fit, fresh = TRUE), observation.name = lf_obs_ints | lf_obs_flat, subset = first two rows (78 cells), seed fixed)`, `output/04-guard-probe-*.rds`, logs `output/04-DM.log`, `04-MN0.log`):

| method | DM | MN0 (multinomial) |
| --- | --- | --- |
| `oneStepGeneric` (discrete, range c(0,Inf)) | runs | runs |
| `oneStepGaussian`, `discrete = FALSE` | runs | fails: "NA/NaN gradient evaluation" (also with option off) |
| `oneStepGaussianOffMode`, `discrete = FALSE` | runs | runs |
| `fullGaussian`, `discrete = FALSE` | fails: "dgesv: system is exactly singular" (also with option off) | runs |
| `cdf` | **refused by opal**, `R/osa-distributions.R:9` | runs, all 78 residuals non-finite |
| Gaussian methods with `discrete = TRUE` | refused by RTMB ("not for discrete observations"), before opal's code | same |

So with the patch forced on, the multinomial accepts the tape-based Gaussian methods exactly as without the patch (no new refusal, no new failure); the failures above occur with the option off too.

## 3. (a) Does the guard see the class during tape-based OSA? (`scripts/04-guard-probe.R`)

`.opal_skip_zero_cells` was wrapped to log `class(obs_i)` and its result, with the option off and on, same parameters, same seed, per method.

* In every method that builds a tape (all rows of the table above that got that far) the likelihood is evaluated 2228 times: 1114 with class `integer`/`numeric` (the initial plain build in `opal_rtmb`, shortcut taken = estimation tape, as intended) and **1114 with class `osa`** where the guard returned FALSE (the zero cells stay on the OSA tape). The `osa` calls are those RTMB makes when it re-tapes with `obs` replaced; `[` of the osa object keeps its class.
* Residuals option on vs off: max abs diff **0** for `oneStepGeneric`, `oneStepGaussian` (DM), `oneStepGaussianOffMode`, `fullGaussian` (MN0) in both cases; `cdf` on MN0 has no finite residual to compare. (Output lines in `04-*.log`.)
* The class guard therefore covered every method that runs here. It is not a guarantee for methods or builds that do not pass an `osa`/`simref` object through the same code path (see 4).
* Limit: only two composition rows (78 cells, 70/68 empty) were run through the tape methods (a full-data run per method is ~1114x longer); no random-effect fit was run (no RE model with compositions was fitted), so `opal_osa`'s latent branch was exercised only through its building block `oneStepPredict(opal_rtmb(x, fresh = TRUE))`, not end to end.

## 4. Coordinator's questions (build path, guarantee, rebuild, cost)

1. **How the objects are built at 361e3e9.** `opal_osa` -> `.opal_residual_result` -> `opal_rtmb(x, fresh = TRUE)` at `R/opal-residuals.R:256` (report/predictions) and again `:324` (inside the `oneStepPredict` args, composition OSA), `:271` is the CPUE `oneStepPredict`. `fresh = TRUE` bypasses the runtime cache (`R/opal-object.R:859-862`) and calls `.opal_obj_make_runtime` (`R/opal-object.R:455-468`), which **rebuilds `RTMB::MakeADFun(func = cmb(opal_model, data), ...)` from `x$data`**, then checks the objective at the stored optimum against the stored objective (tolerance 1e-6, `:471-478`). The fitted runtime is never reused; OBS-marking happens inside the likelihood (`R/likelihoods.R:176-180`, `:329-333`), and `oneStepPredict` re-tapes the function with the observation replaced by an `osa` object. The simulation path is `obj$simulate()` on the same kind of object (no opal function).
2. **Does the guard alone give the full likelihood?** For the methods run here, yes (section 3). It is a property of RTMB's re-taping, not of opal: it fails for any future build that evaluates the likelihood on plain numeric data, e.g. a tape-based method that differentiates the build made at `:256`, or an opal simulator that calls `get_length_like()` with simulated plain counts. In 361e3e9 the builds at `:256`/`:324` take the shortcut whenever the option is on (measured: 2228/2228 guard calls returned TRUE inside `opal_osa()` with the patched library and the option on).
3. **Explicit switch-off (prototype, measured).** `osa-full-likelihood-scope.patch` (2 lines in `.opal_residual_result`, `R/opal-residuals.R:255`): `old_skip <- options(opal.skip_zero_cells = FALSE); on.exit(options(old_skip), add = TRUE)`. All builds in `opal_osa()`, including the re-tapes inside `oneStepPredict`, then see the option off. `scripts/06-scope-prototype.R`: inside `opal_osa()` with the option set TRUE by the user, shortcut taken in 2228 of 2228 guard calls without the patch, **0 of 2228 with it**; option restored afterwards (`output/06.log`). Same pattern for a future simulator. For a permanent design, replace the option by a data-list flag (e.g. `data$skip_zero_cells`, default FALSE, set TRUE only by the estimation builds through `.opal_runtime_data(data, map, parameters)` in `R/lambdas.R:136` or an argument `purpose = c("estimate", "diagnose")` of `.opal_obj_make_runtime`, with `opal_osa` and the simulator passing `"diagnose"`), read in `get_length_like`/`get_weight_like` next to the class guard; keep the guard as a second line of defence. No re-optimisation and no extra user step: `opal_osa` already rebuilds.
4. **Cost of one full-likelihood build** (`scripts/05-build-cost.R`, `output/05.log`, `output/05-build-cost.rds`; median of 3 on a shared container, so +-1 s): `MakeADFun(cmb(opal_model, data))`:

| model | full build (s) | zero-skipping build (s) | tape ops full / skip |
| --- | --- | --- | --- |
| `io_yft_data` MN | 16.9 | 13.2 | 954475 / 823023 |
| `io_yft_data` DM | 12.7 | 12.9 | 926098 / 694869 |
| study io-yft (`model_inputs('io-yft')` data from `/home/user/work-a/cache/io-yft-pen.rds`; DM, 1241 rows, 387 params, 39518 zero cells) | 12.7 | 11.2 | 1021465 / 773448 |

   `opal_rtmb(x, fresh = TRUE)` (what `opal_osa` calls, includes the objective check): 12.8 s full / 12.6 s skip (MN), 13.5 / 14.0 (DM), 12.5 / 11.5 (study io-yft). A full build costs about the same wall time as a skipping build and **adds no cost to `opal_osa`, which rebuilds anyway**; the shortcut cuts the tape by 14-25% (23-25% for DM), which is what matters for gradient time, not for build time. (The MN skip build is smaller although bundled MN has no exact zeros because the patched row formula drops the `dmultinom` rounding/branching ops.)

## 5. Test file (task 3)

`test-zero-cell-likelihood.R` (drop-in for `tests/testthat/`): the patched row log-likelihood **through `get_length_like()`** (one row, `pla = diag`) with `options(opal.skip_zero_cells = TRUE)`, versus `stats::dmultinom()` and `RTMBdist::ddirmult()` (reference predictions built exactly as `get_length_like` does, `+ lf_addtocomp`, renormalised), `tolerance = 1e-12`: 18 rows (totals 5/40/300, 6 or 15 bins, each with empty cells, one row with all but two cells empty) x 4 `log_lf_tau` (alpha sums 0.37 ... 20). Also: shortcut vs full evaluation, and the guard function for `osa` / `simref` classes and option unset. Run on the patched library: all pass (`/tmp` run; `scripts/07-test-maxdiff.R`: max relative difference 1.3e-14 DM vs `ddirmult`, 1.9e-15 multinomial vs `dmultinom`). On the unpatched library the file skips (`skip_if_not` on `.opal_skip_zero_cells`). Needs `withr`.

## Files

`scripts/00-common.R` (set-up), `01-fit.R`, `02-compare.R`, `03-diff.R`, `04-guard-probe.R`, `05-build-cost.R`, `06-scope-prototype.R`, `07-test-maxdiff.R`, `run-all-02-05.sh`; `output/` (rds, csv, logs); `osa-full-likelihood-scope.patch`; `test-zero-cell-likelihood.R`.
