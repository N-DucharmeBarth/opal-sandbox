# Check MCMC draws by the recommended limits, also for spawning biomass and depletion

Stands on pull request 441. Both engines.

## What this changes

* **The limit on the effective sample size is 400 by default, before 100.** It applies to the bulk and the tail. This is what Vehtari et al. (2021) and Monnahan (2024) recommend for results that are reported. A smaller one is still possible while you explore a model: `opal_check(x, "mcmc", min_ess = 100)`, or `check_args = list(min_ess = 100)` in `opal_mcmc()`.
* **R-hat and effective sample size are judged for quantities of interest too:** spawning biomass and both depletions, at every time step, by the limits for the parameters. They can mix worse than every parameter. The numbers are in `x$validation$mcmc$metrics$quantities`. The warning of a failed check names the worst one, parameter or quantity.
* **`summary()` and the print of a sampled model show how well the chains sampled,** also when the check passed:

```
Smallest effective sample size: 1703 ('dynamic_depletion[2004]'), limit 400
Largest R-hat: 1.004 ('recruitment_deviation[2004]'), limit 1.01
Divergences: 0; iterations at the largest tree depth: 0
```

No value of spawning biomass or depletion is shown by the check, its warning or its print. That is a decision of the project lead, added to `dev/DESIGN.md`: models are judged on their statistical performance first.

### Rules for the quantities *(proposed)*

* They are always the same three, whatever the table `outputs` asks for. Otherwise the outcome of a check would change with what is reported.
* A series that is the same in every draw is left out, such as static depletion before any fishing. It was not sampled. One that is constant within the chains and differs between them fails the check.
* A series that is not finite in some draw fails the check.
* Draws of `laplace = TRUE` lack the random effects, so the quantities are not judged. Such a check fails already, as before. The print says that its numbers are of the parameters only.

## Numerical impact

- [ ] No change to model output
- [x] Changes model output (described above): no draw and no estimate changes. The outcome of `opal_check(scope = "mcmc")` can: a run with an effective sample size from 100 to 399, or with a poorly sampled quantity, passed before and fails now

## What could go wrong

* A failed run does not replace draws that passed. So a second, shorter run that passed with 100 is now kept in `mcmc_history` and not used.
* `opal_grid_mcmc()` uses the new limit too. `opal_grid_draws()` takes only members whose check passed. Give `check_args` while you explore.
* A check that is stored keeps the limits it was made with, and its print shows them. It is not made again when the object is read.
* The check takes longer, because of the R-hat of many series. With 4,000 draws: IO yellowfin (771 series) 92 s, before 87; Opakapaka (228 series) 20 s, before 18. The values come from the evaluation of the draws that the check makes anyway.

The bundled `assessment_example.rds` passes with the new limits: its smallest effective sample size is 2,585. The two older sets of draws, `mcmc_fit.rds` and `opaka_mcmc_fit.rds`, have divergences and would fail with either limit.

### NEWS entry

Go under `# opal 0.2.9002 (development version)`:

> - `opal_check(scope = "mcmc")` asks for an effective sample size of 400 by default, before 100, and judges R-hat and effective sample size also for spawning biomass and both depletions. A run that passed before can fail now; `min_ess = 100` is still possible while you explore a model. `summary()` of a sampled model shows the smallest effective sample size, the largest R-hat and the divergences.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes, tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (above)
- [x] Roxygen documentation regenerated if signatures changed

## Tests

The whole suite with `NOT_CRAN=true`: 216 files, 55,274 expectations passed, none failed, 42 skipped. New: `test-mcmc-check.R` (48 s). It compares the table with R-hat and effective sample sizes worked out from the model's report of every draw, on 0.2.0's engine, and the new engine with that. Two tests changed: one with 150 iterations gives the limit of 100 itself, and one compares the diagnosis of a draw without the new element `pass`. 18 mistakes made on purpose are all noticed, three of them after additions to the tests.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HpcoiHBws3qZUnSRk
