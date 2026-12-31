# #301 C3 (MCMC on the new engine): review B, design and breaking (2026-12-31)

Fork branch `tmp-301-mcmc` at 91f34d61 against 4802247b. Report only: no code of opal changed, nothing pushed to its repositories.

**Result: nothing blocking. Five points that should be fixed, four nits, three questions of design, three cuts.** The processes, the memory, TMB's settings and the check of draws held against everything tried.

## How it was run

R 4.6.2, SparseNUTS 1.0.2, StanEstimators 0.4.0, RTMB 2.0, callr 3.8.0, 4 cores, at most 3 processes side by side. The branch was installed into a library of its own; the main library has opal 0.2.0, so "another installed version" was the normal state. For `load_all()` the branch was loaded with `pkgload::load_all()` beside the installed 0.2.0. Every R process was started outside the repository root with `--no-init-file`. Models: the small ones of `helper-mcmc-v7.R` (`mcmc_config()`, `mcmc_models()`) and Opakapaka (`setup_legacy_config("opakapaka")`, 127 estimates) on both engines. For #303 the branch `tmp-303-outputs` (a2588be9) was merged into 91f34d61 in a scratch tree, the three conflicts resolved and the result installed into a third library.

## 1. Processes and memory

| Tried | Result |
|---|---|
| Installed branch, 2 chains in 2 processes | same means as in 1 process (7.0152, -0.0376) |
| `load_all()`, 0.2.0 installed, `cores = 2`; also `chains = 1` with the default `cores` | `opal_mcmc_installed_opal`, before anything is sampled; the text is plain and its advice works |
| `load_all()`, `cores = 1` | samples |
| `.Rprofile` in the working folder that prints and sets options | same draws |
| `.Rprofile` that sets `.libPaths()` to the library with 0.2.0 only | same draws: callr sets the library paths after the profile, so the profile cannot send a chain to another opal |
| `.Rprofile` that stops | no draws; see S1 |
| 400 MB vector in the calling function, then in the global environment | what each process is sent stays 9.3 MB; same draws |
| One of 3 chain processes killed (`kill -9`, as the system does when memory runs out) | see S1 |
| Interrupt (SIGINT) with 3 processes and with `cores = 1` | returns within 2.5 s; TMB's settings as before; no draws kept; see N2 |
| `cores` above `chains` | `min(cores, chains)` processes |
| `cores = NULL`, `NA`, `c(2, 2)` | see S3 |
| TMB's settings changed by the user before (`trace.optimize = 1`, compression 0), with the user's own RTMB model with random effects in the session | identical after a fit, after Laplace sampling in the session, after a sampler that changes them and stops, and after an interrupt; the user's model gives the same value |
| Laplace chains of Opakapaka with random recruitment deviations, 2 processes | largest process 506 MB (the worker: 517); parent 630 MB |

Not caught, from reading only: opal installed again at the same path after it was loaded. The check compares paths, so the chains would run the newer code without a word. A stamp of the build compared in the process would close it; I did not try one.

## Findings

### Should fix

**S1. When a chain's process fails, the user is told the wrong thing, late.** Both engines; the code that fails is in SparseNUTS and StanEstimators, but this change documents the parallel chains and can replace the text.
* A `.Rprofile` that stops (`stop("boom in profile")` in the working folder, `opal_mcmc(fit, chains = 2, cores = 2)`): the warning is "MCMC failed; previous results retained: Failed to run parallel chains. Did you forget to specify all global objects needed to execute parallel chains? Inspect 'globals' or set cores=1". `opal_mcmc()` refuses `globals`, so the advice cannot be followed.
* One of three processes killed after 10 s (3 chains of 60,000 iterations): the other two ran to their end, 4.5 minutes later, and then all draws were dropped with "MCMC failed; previous results retained: number of items to replace is not a multiple of replacement length". With #411 in mind this is the likely failure of a large model.
* Proposed: when the sampler stops and `cores > 1`, opal's own warning with an id (say `mcmc_chains_failed`): a chain's R process did not start or ended early; the causes seen (memory, a `.Rprofile` in the working folder); that all draws of the run are lost; try `cores = 1`. Keeping the chains that finished needs a change upstream: an entry for `OPEN-ITEMS.md`.

**S2. `opal_posterior()` on the new engine has no depletion, and its names and columns will not survive #303.** By default it gives `spawning_output` and `spawning_output_unfished`; 0.2.0's default has both depletions. A depletion cannot be worked out from the two summaries, and `opal_posterior(x, "static_depletion")` stops with "All requested quantities must be numeric model reports". After the merge with `tmp-303-outputs` there are two vocabularies (names of `opal_report()` here; `spawning_biomass`, `static_depletion`, `dynamic_depletion` in the `outputs` table) and two functions for the times: `.opal_report_times()` here gives `step`, `year`, `step_in_year`; `.opal_output_times()` of #303 gives `year`, `step`, `t`, the columns of R44.
Prototype on the merged tree: `.opal_output_value(row, walk, inputs)` of #303 fed with the taped walk of this change gives the four default rows of `outputs` for 30 draws within 3.9e-16 of the plain walk. So the tape and the draw record need no change; only the interface does. Proposed: decide now whether the names of `opal_report()` stay an interface of `opal_posterior()`; if not, do not announce them in NEWS and the help, and at the merge take the rows of `outputs` (cut C1).

**S3. `cores` is not checked on the new engine.** `opal_mcmc(fit, chains = 2, cores = NULL)`: "argument is of length zero"; `cores = NA`: "missing value where TRUE/FALSE needed"; `cores = c(2, 2)`: "the condition has length > 1". All from `.opal_check_installed()`. On 0.2.0's engine `cores = NULL` still means SparseNUTS's default. Three lines: one whole number of at least 1, or NULL read as `chains`.

**S4. Counts written as `1e5` (both engines, there before this change).** `opal_mcmc(fit, num_samples = 1e5, ...)` fails after sampling with "Don't know how to transform an object of class 'numeric' to any supported draws format". `seed = 1e5` gives the same draws as `seed = 1`, without a word (compared with `identical()`). StanEstimators writes the number as "1e+05". `as.integer()` on `seed`, `num_samples`, `num_warmup`, `thin`, `chains` and `cores` in `.opal_sampler_args()` repairs both; the seed matters because it is silent.

**S5. `opal_grid_mcmc()` does not say which scenario it is at.** A grid of two with the real sampler says twice "Starting MCMC sampling..." and twice "The mcmc check failed; results are retained.", never the name of a scenario. `opal_grid_draws()` then stops with "Every grid member requires a current passing posterior check." and names none either. Proposed: one message per member before it is sampled (name, k of n), and the name in the error.

### Nits

* **N1.** The help says that with `laplace = TRUE` the other metrics make SparseNUTS optimise first. With any finite bound SparseNUTS refuses them: `laplace = TRUE, metric = "diag"` and `"auto"` on `mcmc_config(random = TRUE)` both end in "Bounds are only allowed for 'unit' or 'stan' metrics". The paragraph describes a path that only a model without bounds can take (cut C2).
* **N2.** After an interrupt the chains' processes are still running when `opal_mcmc()` has returned (3 seen); they end at the next garbage collection. One sentence in the help under "Parallel chains" would do.
* **N3.** The error for an unknown quantity of `opal_posterior()` does not list the names that exist. A user of 0.2.0 who asks for `"spawning_biomass_y"` gets no hint.
* **N4.** `.opal_draw_functions_v7()` says the tape gives "the same values but for rounding". Over 700 draws up to 2 SD units from the start (five models, Opakapaka among them) the largest relative difference of a reported value was 2.8e-6, no verdict of the check differed, and no NaN or Inf pattern differed. Good enough for the check; the comment could give the size.

### Questions of design

* **D1. Laplace draws always fail the check.** `opal_mcmc(laplace = TRUE, metric = "unit")` ends with "The mcmc check failed; results are retained. Biological posterior analysis requires complete joint draws", `summary()` says "failed", a grid has `mcmc_passes = FALSE`. The help says so, but "failed" for something that cannot be judged reads as an error of the user. A status of its own, or the convergence part of the check alone? For the project lead.
* **D2. #406** (below): no repair in this change.
* **D3.** The stamp for the installed opal (section 1), if a silent run with other code is thought worth closing.

## 2. A user's way through

Fit, sample (2 processes), check, `opal_posterior()`, `opal_derived()`, grid, draws of a grid were run on the small model and on Opakapaka. Plain and right: the error for another opal, the warning on bias adjustment (long, but its two lines can be copied), "Invalid report at retained draw 33: spawning_output", the refusal of draws of another model. Never-fitted objects sample from their start; `thin = 4` gives the right draw table. A draw that fails placed first does not make the check tape again for every draw (1 tape, 2 walks).
What a beginner meets: S1, S2, S5, N3, D1. Nothing says how long the check or `opal_posterior()` will take, but at 12 ms a draw that is seconds. There is no plot of a posterior on the new engine yet (`plot_prior_posterior` #312, the others #311): the pull request text could say so. What is lost when it stops: every draw of the run, in each case tried (interrupt, a dead process, a failing profile); for a grid every member's, as the help says.

## 3. What comes next: nothing has to be undone but S2

* **#303.** The merge has the three conflicts of the notes and no other; each takes both sides (gate: `opal_posterior = "works"`; `opal_update()`: `.opal_update_check_v7(names(supplied), x)` and the line on `outputs`; ENGINE-SPEC: both paragraphs). On the merged tree `opal_update(x, outputs = )` keeps the draws (`identical()`), the target and the stored summary of the posterior, and `opal_attach_mcmc()` takes the draws again. Posterior of the rows of `outputs`: S2.
* **#361.** The record holds b by settlement event and by initial age, not by estimate, so fewer estimates than steps change nothing in it. b by estimation mode needs `opal_mcmc()` to tape with the b of the mode and to store that; `.opal_draw_inputs()` already evaluates with the stored one. Draws without `bias_adjustment` cannot exist on the new engine before this change.
* **#310, #311, #351.** `context$report(p, "numbers")` gives the state at the end for each draw, and `cap` and `largest_harvest_rate` come from the same walk; Laplace draws cannot be projected (D1). For R44 only the columns of S2 have to agree.
* **#365, #406.** If opal later samples on its own unbounded scale, the stored draws stay on the engine's scale and `lp__` has the same Jacobian. Nothing stored changes.

## 4. #406: how bad is the default call

Opakapaka, 3 chains in 3 processes, 150 + 100 iterations, seed 11, one run each. All 127 estimates have two bounds, so every start is moved: log B0 from 8.41 to 21.995 (bounds 0 and 22), the q by up to a quarter of their range, the selectivity parameters likewise. The objective there is 27,142 against 1,832 at the fit, and finite with a finite gradient, on both engines.

| | First iteration, log B0 | Tree depth 10, warm-up / sampling | Divergences | Largest Rhat | Smallest ESS | Mean, SD of log B0 | Time |
|---|---|---|---|---|---|---|---|
| new engine, as it is | 21.99, 22, 22 | 99 of 450 / 3 of 300 | 7 | 1.31 | 9 | 8.361, 0.068 | 79 s |
| new engine, start given on the sampler's scale | 8.36, 8.43, 8.42 | 148 of 450 / 0 of 300 | 24 | 1.08 | 31 | 8.359, 0.069 | 78 s |
| 0.2.0's engine, as it is | 21.99, 22, 22 | 42 of 450 / 0 of 300 | 28 | 1.12 | 21 | 8.381, 0.073 | 59 s |

So on this model the chains are back within 150 iterations, the draws are the same, and the default 1,000 iterations of warm-up cover it on both engines. The long trajectories of the warm-up do not come from the start: they are as many with the start at the fit (scales, #365). It would be bad where the objective is not finite at the moved start (the sampler then refuses the start, and the user gets the text of S1), or where an estimate is above about 36 in size on the engine's scale, which puts the start on the bound to the last digit. I found no such model.

A repair exists and is small: `init = qlogis((p - lower) / (upper - lower))`, which a user can already pass (the second row). I would **not** put it in now: it rests on how StanEstimators 0.4.0 reads starts, which looks like a fault there and would turn into a double transformation the day it is repaired; StanEstimators also tests the function at the values as given, so with the repair it is tested at the wrong point. If it is wanted later, then with a test that the first iteration is near the fit, so that a change upstream is noticed. The sentence in the help ("Use a long warm-up") is right.

## 5. Simpler: three cuts

* **C1.** `.opal_report_times()` (`R/opal-values-v7.R` 62 to 81) with its use in `R/opal-posterior.R` (97 to 102) and its test: #303 brings `.opal_output_times()` for the same job with the columns of R44. About 30 lines with the test; see S2.
* **C2.** In `.opal_sampler_args()` the lines for Laplace sampling with other metrics (`R/opal-mcmc.R` 221 to 223), the paragraph of the help (114 to 116) and two expectations: unreachable with a bound (N1). In their place one error that names `metric = "unit"`, beside the one for "stan" that is already there.
* **C3.** `opal_grid_mcmc()` has its own test for "nothing estimated" (`R/opal-sensitivity.R` 466 to 472, on `bounds` and `random`), and `opal_mcmc()` another (on the tape's `par`, `mcmc_nothing_estimated`). The grid could catch that class and say its message, so that there is one criterion.

I looked for more in `.opal_laplace_run()` (the stand-in for `env`), `.opal_taped_values()` and `.opal_with_values()`, and the plain second pass of the check, and found nothing shorter that is as safe. The stand-in for `env` depends on which fields SparseNUTS 1.0.2 reads; the tests would notice a change there.

## Not checked

Windows. A full-length posterior. IO yellowfin. A project with renv (here no process starts, as the notes say). Another installed opal that has the new engine with other code, and a reinstall at the same path (reasoned from the path check only). The memory without the compression (the worker's number taken). Reviewer A's points (density, Jacobian, bias adjustment, same draws as `dev`), apart from tape against plain walk in N4. The numbers of section 4 are one seed each.

---

# Check of the fixes and of the merged whole (fe397bf9, 2026-12-31)

`tmp-301-mcmc` at fe397bf9, with profiles (36caeebe), grid (e74f125d) and #303 (a2588be9) merged, installed into a library of its own; set-up as above.

**Result: every finding of mine is repaired. The merged whole holds together in every order tried, but for one thing that should be fixed: sampling throws away the stored outputs and the stored profile (W1).**

## The fixes

| Finding | Seen at fe397bf9 |
|---|---|
| S1 | A stopping `.Rprofile`, and one of 3 processes killed: warning `opal_mcmc_chains_failed`, with the working folder, the causes and `cores = 1`. With a killed process the others still run to their end first (127 s here) and all draws are lost, which the text says. SparseNUTS's own text, with its "Inspect 'globals'", is still appended in brackets: a nit |
| S2 | `opal_posterior()` gives the rows of `outputs`: by default spawning biomass, the unfished one and both depletions, 6 times each, with `year`, `step`, `t`, `partition`, `sex`, `area`, `morph`, `quantity`, `target`, `age_lower`, `age_upper`, `units`, then mean, SD and quantiles. `c("numbers", "recruitment")`, rows with `adreport = FALSE`, work. `.opal_report_times()` is gone |
| S3 | `cores = NULL` is read as `chains`; `NA`, `c(2, 2)`, 0, 1.5, "2": `opal_mcmc_argument` |
| S4 | `num_samples = 1e5` with `thin = 1e4` keeps 11 draws; `seed = 1e5` differs from `seed = 1` and is identical to `100000L`; `seed = 2^31` and `thin = 0` are refused. The text for the seed says "from 0 up" and not the largest: a nit |
| S5 | "opal_grid_mcmc(): scenario 'base' (1 of 2)"; the error of `opal_grid_draws()` ends "'base' has none" |
| N1, C2 | `laplace = TRUE, metric = "diag"`: `opal_mcmc_laplace_metric` before sampling |
| N3 | The error lists the six names of the table and names the wrong one |
| D1 | Laplace draws: the warning says why the biology was not checked; its `scope` is "not checked"; the whole stays "failed" |
| Review A's A1 | One bound only: `opal_mcmc_one_bound` names 'B0' and the way out |

## The merged whole

One fit of `mcmc_config()` (and once with random deviations), then the steps in four orders; after each step: `validate_opal_obj(results = TRUE)`, both identities, the Hessian record and whether it is current, `opal_derived()` of outputs, profile and posterior, the draws with their target, fit and check. `outputs` is `opal_update(x, outputs = )` with `numbers` reported too; `mcmc` is 2 chains of 150 + 150.

* A: profile, multistart, outputs, mcmc, posterior, save and read, check
* B: mcmc, posterior, outputs, profile, multistart, save and read, posterior
* C: outputs, save and read, mcmc, multistart, profile, posterior, refit
* D: multistart, mcmc, profile, save and read, posterior, outputs, save and read (also with random deviations)
* Grid: outputs, mcmc, outputs, profile, then `opal_grid()` of two scenarios from that fit, `opal_grid_mcmc()`, and on a member posterior, save and read, profile, outputs

Held everywhere: the object is valid after every step; the target never changes; the Hessian record is current after every step, after save and read too, and is another one exactly when the fit is another one (multistart); the draws stay through outputs, profile, multistart, refit and save and read, and are marked as of the same target; `opal_update(outputs = )` keeps draws, profile and the stored posterior; save and read changes nothing. A stored point after all of D is a whole object (valid, report, estimates, check, save and read, sampled and summarised); it refuses the draws of its fit and has no outputs until asked, with the right advice. A grid leaves its fit as it was; its base member has the fit's target and fit, without the fit's draws or profile.

**W1, should fix. `opal_mcmc()` and `opal_attach_mcmc()` empty `x$derived` (`R/opal-mcmc.R` 51), so the outputs with their standard errors and a profile are gone after sampling.** Orders A and C: 30 rows of outputs with 28 standard errors before `mcmc`, after it `opal_derived(x, "outputs")` stops with "The reported quantities of this fit were not calculated: a fit does it only with check = TRUE and a table `outputs` that is not the default one", which is not what happened. Order A without the multistart: the 2 points of the profile are gone after `mcmc` ("No stored analysis named 'profile'"). `opal_grid_mcmc()` does the same to the outputs of every member. The line is older than this change and fitted 0.2.0, but a profile is hours of fits, and with #303 the outputs go too; neither depends on the draws. The records say what they depend on (`scope`: "fit" for outputs, profile and residuals, "mcmc" for a posterior), so one line keeps those of the fit: `x$derived <- Filter(function(r) identical(r$scope, "fit"), x$derived)`. Not tried in opal.

Seen, and right as it is, but worth a line in the help: a multistart or a refit that ends at the same estimates still drops the profile and the stored posterior (the draws stay); the stored posterior made before `opal_update(outputs = )` keeps its old rows (24) until `opal_posterior()` is run again (30).

## The form of `opal_posterior()` for #311 and #310

* **#311** (tables with `draw`, R44): the keys are now those of the table of a fit, so a table by draw is the same keys with `draw` and `value`. `.opal_posterior_v7()` already makes that matrix (draws by rows) and keeps only its summary. Splitting it into one function that gives keys and values and one that summarises would give #311 its table without a second loop over the draws. Nothing to undo. Two rows of one quantity (say `numbers` of ages 2 to 5 and of all ages) can only be asked for together, by name; #311 may want a choice by row.
* **#310** (projections): needs numbers at age by partition at the end of each draw. The `numbers` row of `outputs` is a sum over age classes, so projections read the walk of the draw (`context$walk()`), not `opal_posterior()`. That is there. Laplace draws cannot be projected, as before.

## Not checked this time

The fixes for review A's findings other than A1. Parallel chains after the merge beyond the two failures above. A full-length posterior, IO yellowfin, Windows. W1's one-line repair.

---

# Last look before the pull request: the whole after the rename (8f3582cd, 2026-12-31)

`tmp-301-mcmc` at 8f3582cd (profiles, grid, MCMC, #303 and the rename to `rdev_est` merged), installed into a library of its own. Beside it, each in its own library: ea1e15b6, 36caeebe and `dev` 925b6f48, to make what is read below.

**Result: nothing blocking and nothing that should be fixed before the pull request. Five nits.**

## Saved before the rename, read, used and saved again at 8f3582cd

Made with each older version from one small model (B0, q, 5 deviations; the legacy preset for 0.2.0's engine) and saved with `opal_save()`: a fit, the fit with a profile, a point of it, the fit with draws, with a summary of the posterior, with outputs; the value of `opal_multistart()` and a grid with `saveRDS()`; the checkpoints of a grid.

| Saved by | New engine | 0.2.0's engine |
|---|---|---|
| `dev` 925b6f48 (`rdev_y` on both engines; profiles, grid and MCMC still stopped on the new one) | the fit | fit, profile, point, draws, posterior, multistart, 2 checkpoints |
| 36caeebe (`rdev_est`) | fit, profile, point, multistart | the same six |
| ea1e15b6 (`rdev_est`) | fit, profile, point, draws, posterior, outputs, multistart, grid, 2 + 1 checkpoints | the same six |

Every file reads. The fit of `dev` has `rdev_est` after `opal_read()`; those of 0.2.0's engine keep `rdev_y`. After reading, each object is valid with its results, and `opal_report()`, `opal_estimates()` and `opal_check()` work. Where they apply: the stored profile gives whole points (report, estimates, `opal_compare()` with the fit, `plot_opal_profile()`); the draws are of the object's target, pass `opal_check(scope = "mcmc")` again, give `opal_posterior()`, and attach to their own object; the stored posterior and outputs read. The fits were then profiled, sampled, refitted and given outputs. Saved again and read again, each object is identical to the one read, identity included. Objects of the new engine say once "The model implementation checksum differs from the saved object", which is true.

* **Checkpoints.** Those of 0.2.0's engine written by `dev` are taken again (2 files before and after, no fit made). Those of the new engine written by ea1e15b6 are not: both scenarios are fitted again and 2 files are added. Right, since the engine's code is in the key, but nothing says that files in the directory were passed over (nit 4).
* **Former names without `opal_read()`.** The fit of `dev`, written with `saveRDS()` and read with `readRDS()`, has `rdev_y`. `validate_opal_obj()`, report, fit, MCMC, profile, compare, estimates, `summary()` and `print()` all stop with `opal_engine_inputs_changed`, and the advice works as written: `opal_save()` takes it, `opal_read()` gives `rdev_est`, then report and profile work. Put into a grid as a member, `opal_grid_mcmc()` and `opal_compare()` stop with the same text, which does not name the member (nit 2).
* **Could not be made:** an object of the new engine with `rdev_y` *and* stored points or draws. No version had both; `dev` stops profiles and MCMC there. The migration of `pinned` is covered by the worker's test only.

## The four orders again

A, B and C as before, on one fit: valid after every step, the target the same, the Hessian record current and another one exactly when the fit is. **W1 is repaired:** after `opal_mcmc()` the 30 rows of outputs with 28 standard errors are still read (A, C). Profile, outputs, then sampling twice: `derived` holds profile, outputs and posterior after the first, profile and outputs after the second, both read. A sampler that fails keeps them and the draws. On 0.2.0's engine a profile also stays through sampling, as the draft says.

## Stored points, `fit_args`, `directory`, scenario names

* A stored point: `opal_compare(point)`, with its fit, and of two points work. `opal_project()`, `opal_catchability()`, `plot_cpue()`, `opal_osa()`, `opal_msy()`, `get_par_table()`, `opal_bias_adjust()`, `plot_prior_posterior()` stop with the text of the gate, `opal_as_tmbfit()` with its own, `opal_grid(point, ...)` with `opal_grid_point` and a way out. `opal_multistart()`, `opal_profile()`, `opal_update(outputs = )` and `summary()` of a point work.
* `fit_args`: an unknown name, no names, `x`, `check = FALSE` and a text in place of the list are errors before the first scenario. A `start` of the wrong length is the error of each row of the table, with no word at the end that every scenario failed (nit 3).
* `directory`: `NA`, two paths, a number, "", `character()`, `TRUE` and the path of a file are `opal_grid_directory` before the first fit; a nested directory that does not exist is made, with 2 files.
* Names of scenarios: `NA`, twice the same, "" and none are errors; "a/b" and ".." are fine, the files being named by the key.

## The draft as a user reads it

The example at the top runs as written on the small model (with 3 chains for my limit of processes): profile, grid, sampling, 24 rows of the posterior. Its last step then says only "The mcmc check failed; results are retained."; the cause was 35 divergences (Rhat 1.01, smallest ESS 245, no failing draw), and the warning gives a reason only for failing draws (nit 1). The lists match what I saw at each point above, 0.2.0's engine included. Two things a reader may miss: that objects saved by earlier versions read as they are (one sentence would do, with the warning on the checksum), and that the rename is another pull request that this one stands on.

## Nits

1. The warning of a failed MCMC check names no reason when it is convergence (divergences, Rhat, ESS).
2. An object with former names inside a grid or a list: the error does not say which member.
3. `fit_args = list(start = <wrong length>)`: all scenarios fail, seen only in the table.
4. Checkpoints of the new engine from other code are fitted again without a word, and the old files stay.
5. Older, from `dev`: the warning on penalised deviations advises `opal_bias_adjust()`, which stops on the new engine (#361).

**Not checked:** IO yellowfin and Opakapaka at this head; parallel chains beyond the draft's example; order D and the grid sequence again; Windows.
