# Check MCMC draws by the recommended limits, also for spawning biomass and depletion

Both engines. Stands on pull request 450 (`301-followups`), which is merged first.

## What this changes

* **The limit on the effective sample size is 400 by default, before 100.** It applies to the bulk and the tail. This is what Vehtari et al. (2021) and Monnahan (2024) recommend for results that are reported. A smaller one is still possible while you explore a model: `opal_check(x, "mcmc", min_ess = 100)`, or `check_args = list(min_ess = 100)` in `opal_mcmc()`.
* **R-hat and effective sample size are judged for quantities of interest too:** spawning biomass and both depletions, at every time step, by the limits for the parameters. They can mix worse than every parameter. The numbers are in `x$validation$mcmc$metrics$quantities`. The warning of a failed check names the worst one, parameter or quantity.
* **`summary()` and the print of a sampled model show how well the chains sampled,** also when the check passed:

```
Smallest effective sample size: 1703 ('dynamic_depletion[2004]'), limit 400
Largest R-hat: 1.004 ('recruitment_deviation[2004]'), limit 1.01
Divergences: 0; iterations at the largest tree depth: 0
```

* **Earlier draws stay in place of a failed run only if they pass its limits too.** Before, a short run that had passed loose limits kept out every later run that failed the default ones, also a better one, and nothing said so. When a run fails or is not checked, a warning now says which draws the object has, and that the others are in `mcmc_history`.
* **A failed check gives every reason and what to do next,** by what failed: longer chains, a higher `adapt_delta` for divergences, a larger `max_treedepth`. `?opal_check` has a part on it. Chains that do not move, chains that stand at different values, and too few iterations each have their own reason.
* **`opal_grid_draws()` stops for a grid whose draws an earlier version checked,** since that check had the old limit and no quantities. The error has the line that checks them again. It is not done inside the function, because it takes long and the function does not return the grid: for four Opakapaka models with 2,000 draws each about 70 s on the new engine and 5 minutes on 0.2.0's, at every call.

* **With `stop_on_failure = TRUE` the draws are not lost.** The error of a failed check has the object with the new draws, and says how to get it: `rlang::last_error()$object`, or `e$object` in a `tryCatch()`. Before, hours of sampling were gone.
* **`opal_mcmc(adapt_delta = 0.95)` has an effect now.** SparseNUTS takes `adapt_delta` and `max_treedepth` in `control` only, and drops any argument that it does not have without a message. So these two, given directly, did nothing, and the chains ran with Stan's default of 0.8. They are passed on now. If both forms are given with different values, that is an error.
* **A setting that would have no effect is an error that names it,** on both engines: an argument that the sampler does not have, an element of `control` that it does not read, and `warmup` alone (the argument is `num_warmup`). A sampler of the user still gets everything.

No value of spawning biomass or depletion is shown by the check, its warning or its print. That is a decision of the project lead, added to `dev/DESIGN.md`: models are judged on their statistical performance first. The value of a parameter at its bound is still shown, also when that is B0: it is a diagnostic of the estimate.

### Rules for the quantities *(proposed)*

* They are always the same three, whatever the table `outputs` asks for. Otherwise the outcome of a check would change with what is reported.
* A series that is the same in every draw is left out, such as static depletion before any fishing. It was not sampled. One that is constant within the chains and differs between them fails the check.
* A series that is not finite in some draw fails the check. The column `finite` says which.
* Draws of `laplace = TRUE` lack the random effects, so the quantities are not judged. Such a check fails already, as before. The print says that its numbers are of the parameters only.

## Numerical impact

- [ ] No change to model output
- [x] Changes model output (described above): no estimate changes, and no draws change but those of a call that gives `adapt_delta` or `max_treedepth` directly, which had no effect before. The outcome of `opal_check(scope = "mcmc")` can: a run with an effective sample size from 100 to 399, or with a poorly sampled quantity, passed before and fails now

## What could go wrong

* A script that gave `adapt_delta` or `max_treedepth` directly samples differently now, and slower with a higher value. One with a misspelled setting stops.
* After a failed run an object can have the new draws where it kept the earlier ones before: when these passed only with looser limits, such as the former 100. They are in `mcmc_history`, and the warning says so.
* To find out, draws whose stored check has no quantities, or other tolerances, are checked again after a failed run, and keep that check. That takes as long as a check, and is done only when the stored numbers do not rule the draws out already.
* `opal_grid_mcmc()` uses the new limit too. `opal_grid_draws()` takes only members whose check passed. Give `check_args` while you explore.
* A check that is stored keeps the limits it was made with, and its print shows them. It is not made again when the object is read.
* The check takes longer, because of the R-hat of many series. With 4,000 draws: IO yellowfin (771 series) 92 s, before 87; Opakapaka (228 series) 20 s, before 18. The values come from the evaluation of the draws that the check makes anyway.

The bundled `assessment_example.rds` passes with the new limits: its smallest effective sample size is 2,585. The two older sets of draws, `mcmc_fit.rds` and `opaka_mcmc_fit.rds`, have divergences and would fail with either limit.

### NEWS entry

Go under `# opal 0.2.9002 (development version)`:

> - `opal_check(scope = "mcmc")` asks for an effective sample size of 400 by default, before 100, and judges R-hat and effective sample size also for spawning biomass and both depletions. A run that passed before can fail now; `min_ess = 100` is still possible while you explore a model. `summary()` of a sampled model shows the smallest effective sample size, the largest R-hat and the divergences.
> - After a run of `opal_mcmc()` that fails its check or is not checked, earlier draws that passed theirs stay in the object only if they also pass the limits of the new run, and a warning says which draws the object has. A failed check of draws says what to do next.
> - `opal_mcmc()` passes `adapt_delta` and `max_treedepth` on to the sampler. Given directly and not in `control`, they had no effect before, without a message, so a script that set them samples differently now. A setting that the sampler does not have is an error.
> - `opal_grid_draws()` stops for a grid whose draws were checked by an earlier version; check them again with `grid$models <- lapply(grid$models, opal_check, scope = "mcmc")`.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes, tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (above)
- [x] Roxygen documentation regenerated if signatures changed

## Tests

The whole suite with `NOT_CRAN=true`: 222 files, 56,079 expectations passed, none failed, 42 skipped. After the last points of the review the 15 files concerned were run again, none failed.

New:

* `test-mcmc-check.R` (49 s) compares the table with R-hat and effective sample sizes worked out from the model's report of every draw on 0.2.0's engine, and the new engine with that. It also has the limits, what is left out, and `summary()`.
* `test-mcmc-draws-chosen.R` (26 s): which draws an object has after a failed or unchecked run, the reasons of a failed check, and what it says to do next.
* `test-mcmc-arguments.R` (8 s): what reaches the sampler, and a short run in which a higher `adapt_delta` makes smaller steps.

Changed: a test with 150 iterations gives the limit of 100 itself, two expect the new warning, one expects "1 iteration", and one compares the diagnosis of a draw without the new element `pass`. 64 mistakes made on purpose are all noticed, some only after additions to the tests.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HpcoiHBws3qZUnSRk
