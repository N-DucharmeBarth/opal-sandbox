# Part C3 of #301: MCMC on the new engine, trial (worker, 2026-12-31)

Local branch `301-mcmc` at 4802247b: C2 (077c860d) with C1 (36caeebe) merged; both lists of rows kept in the gate's table, the catalogue and
`test-opal-gate.R`. Pushed as `tmp-301-mcmc`; nothing built. SparseNUTS 1.0.2, which runs parallel chains through StanEstimators and callr.

## 1. Do the chains' processes find the engine?

Small model (B0, q, 5 deviations), `sample_snuts()` as `opal_mcmc()` calls it, joint density, 2 chains.

| opal | cores | `globals` | Result |
|---|---|---|---|
| installed, this branch | 1 and 2 | none, `list()`, `opal_globals()` | the same means |
| `load_all()`, another opal installed | 1 | `list()` | the same means |
| `load_all()`, another opal installed | 2 | `list()`, or the functions of `.opal_reached_code()` | "Failed to run parallel chains" |

The engine's function belongs to opal, so a process loads the **installed** opal. No list of globals is needed. After `load_all()` it is another
version: without the new engine it fails; with an older version of it it would run that code without a word. (From reading, not tried.)

A process starts in the working folder and reads its `.Rprofile`: in this repository's root, with renv, no process starts.

## 2. Memory with `laplace = TRUE` (#411)

Opakapaka with random recruitment deviations, 2 chains in 2 processes, 6 + 6 iterations, tree depth 3. Largest process:

| | Memory of one process | Time | Means of the draws |
|---|---|---|---|
| as the object is today | 1,865 MB | 172 s | 8.3686, -0.1781, -0.3353 |
| option set in the function that is taped | 479 MB | 182 s | the same to the 4 digits printed |

The function given to `RTMB::MakeADFun()` first calls `TMB::config(tmbad.sparse_hessian_compress = 1, DLL = "RTMB")`. A process evaluates it when it
tapes the model again, before the Hessian of the random effects is taped. So Laplace sampling need not be refused. One run each, with
the test suite running beside them.

## 3. Found on the way: `laplace = TRUE` fails on both engines

`opal_mcmc(x, laplace = TRUE, metric = "unit")`, the call that the help gives, keeps no draws. `opal_mcmc()` passes `skip_optimization = TRUE`;
SparseNUTS 1.0.2 then has no estimates to name ("is.character(x) is not TRUE"). With `skip_optimization = FALSE` it samples. SparseNUTS then
optimises again from the start of the object. Tried on 0.2.0's engine through `opal_mcmc()`, and on the new one through `sample_snuts()`.

## For the session that builds C3

* The test author's tests: `orchestration/opal-stage-1b-2/prs/301-object-workflow/spec-tests/test-spec-301-mcmc.R` on `claude/opal-1b-orchestrator-2`.
  The deviations are `rdev_est` now where it says `rdev_y` of the new engine, and `expect_equal(scale = 1)` is `expect_within()` in opal.
* Plan and rulings: `../301-profiles-mcmc/plan.md`, `decisions.md` (the latter on the orchestrator's branch).
* Where to begin: `R/opal-mcmc.R`; `.opal_check_draws()` in `R/opal-validation.R` (reads the data list; on the new engine through
  `.opal_model_diagnosis()`), and `.opal_check_engine_inputs()` before it; `.opal_make_tape_v7()` for the function that is taped.
* A point of a profile holds elements through `x$map`, so the tape for the joint density has to take that map (review B, D3); test it.
* The two on grids: `opal_grid_mcmc()`, `opal_grid_draws()`; the example of a refused function in the tests of the gate is `plot_cpue()`.
* Run trials outside this repository's root: a chain's process reads the `.Rprofile` of the working folder.

# Part C3: what was built (worker of C3, 2026-12-31)

Branch `tmp-301-mcmc`, from 4802247b. Everything here is *(proposed)* unless a decision is named.

## Where things are

| File | Content |
|---|---|
| `R/opal-mcmc.R` | `opal_mcmc()`, `opal_attach_mcmc()`; `.opal_sampler_args()` (defaults), `.opal_laplace_run()` (what SparseNUTS gets with `laplace = TRUE`), `.opal_compressed()` (#411), `.opal_check_installed()`; for draws on the new engine: `.opal_draw_inputs()`, `.opal_draw_layout()`, `.opal_draw_parameters()`, `.opal_taped_walk()`, `.opal_draw_labels()`, `.opal_check_draws_owner()` |
| `R/opal-validation.R` | `.opal_posterior_context()` gives `report()` and `diagnose()` of a draw for both engines; `.opal_check_draws()` |
| `R/lambdas.R` | `.opal_warn_tempered()` for both engines (#410) |
| `R/engine-walk.R` | `.opal_walk_history()` also works on the tape. No value changes |

## Measured

| | |
|---|---|
| Check of one draw, `io_yft` | 12 ms; in plain numbers 180 ms. The tape takes 1.3 s to make |
| Largest process of 2 Laplace chains, Opakapaka | 517 MB (1,865 MB without the option, worker's trial); 6 + 6 iterations at tree depth 3 took 121 s in all |
| `TMB::config()` read, set and put back | 0.09 ms |
| 0.2.0's engine with the option, Opakapaka, objective and gradient at 4 points | 170 of 212 numbers differ in the last digits, at most 8e-15 relative; build 1.4 s instead of 10.3 s |

**So today's engine does not get the option:** the brief asks for the same numbers to the last bit. The project lead decides.

## Why not as in the trial (#411)

The trial set the option inside the taped function. RTMB runs that function at each `report()` and `simulate()` too, and would leave the option on in the user's session. Here it is set and put back around each value and gradient, also after an error.

## `laplace = TRUE, metric = "unit"`

SparseNUTS gets the marginal objective as a model without random effects. For such a model its metrics "unit" and "stan" are one: the same functions, and Stan adapts the same diagonal metric. "stan" asks for no optimisation and no standard errors. Its own optimisation (`skip_optimization = FALSE`) uses `nlminb()` without the bounds, so with bounds it can end outside them.
The draws have no recruitment deviations, as on 0.2.0's engine. The biological part of the check then fails and `opal_posterior()` stops; the help says so.

## The starts of the chains (#406), not touched

With finite bounds StanEstimators reads the starts on the logit scale. Opakapaka: the fit has log B0 = 8.4 to 9.0, the chain begins at 21.99, and 54 of 120 short iterations reached tree depth 10. A way out without a change in those packages, not tried: opal gives the sampler the objective on the unbounded scale, with the Jacobian, and transforms the draws back.

## Found on the way

* SparseNUTS leaves TMB's trace settings changed. `opal_mcmc()` puts them back, on both engines.
* 0.2.0's engine: a vector in which some elements have a prior and an *estimated* one has none still gives the warning of #410. In the data list that looks like a weight of 0 set by the user. The new engine tells them apart.
* `opal_grid_mcmc()` has no checkpoints; the help says what an interrupted run loses.

## Verified at 91f34d61

| | |
|---|---|
| Whole suite, `NOT_CRAN=true` | 209 files, 54,473 passed, 0 failed, 43 skipped |
| Extended: engine-equality, -objective, -predict, values-v7, names-models-v7, io-yft-matches-0.2.0, io-yft-random-effects, opal-baseline | 2,267 passed, 0 failed |
| Extended: Opakapaka against 0.2.0's engine, 2 chains of 400 + 400 each | log B0, the first index's q and the first initial deviation agree within 4 standard errors; 5 min |
| `R CMD check`, no vignettes, no tests | 2 notes: `.renvignore`; `head` and `tail` in code of others |
| Mistakes on purpose | 24, all noticed in the end. Two were not at first (the joint tape without the map of random deviations; TMB's settings not put back): seen only because an old test failed for another reason. Each has a test now |

The first run of the suite found one error of mine: `test-lambdas.R` calls `.opal_warn_tempered()` with a data list, which now takes the object. The test makes that object now, and also expects silence without a weight.

**Not checked:** a full-length posterior of a large model on the new engine; `io_yft` with random effects sampled; Windows; that `opal_update(x, outputs = )` keeps the draws (#303 is not in this branch; the outputs are not in the identity that the draws are matched by).

**Merging with `tmp-303-outputs`** conflicts in `R/opal-gate.R`, `R/opal-lifecycle.R` and `dev/ENGINE-SPEC.md`. In the gate `opal_posterior` stays "works". `opal_posterior()` can then also take the rows of the `outputs` table.

**For `OPEN-ITEMS.md`:** checkpoints for `opal_grid_mcmc()`; #411 for today's engine (project lead); the starts of the chains, #406.

# After the two reviews (worker of C3, 2026-12-31)

Merged: 36caeebe (was in already), e74f125d, a2588be9. Conflicts in the gate, `opal_update()`, both specifications: both sides kept.

| Finding | Done |
|---|---|
| B S1, chain process that fails | Warning `mcmc_chains_failed`, both engines. SparseNUTS returns nothing of the other chains, so all draws are lost and the text says so |
| B S2, `opal_posterior()` | Rows of the table `outputs` through `.opal_output_table()` and `.opal_output_value()`; `.opal_report_times()` is gone. Rows with `adreport = FALSE` can be named |
| B S3, S4 | `.opal_snuts_counts()`, error `mcmc_argument`, both engines. A sampler of the user gets the numbers as given |
| B S5 | `grid_mcmc_scenario`; the error of `opal_grid_draws()` names the member |
| A2, B N1 | Error `mcmc_laplace_metric` before sampling. Without bounds and with `skip_optimization = FALSE` the other metrics work as before |
| A1 and F1 of the second look | No refusal (the error `mcmc_one_bound` of fe397bf9 is gone): a parameter near 0 samples correctly. When a run fails and a sampled parameter has a bound on one side only, the warning names it and the way out, both engines. Starts given with `init` do not always help: StanEstimators also evaluates the model at these values as they are |
| F1, grids | An error in a member is a warning (`grid_mcmc_failed`) once an earlier member was sampled, so its draws are kept; before that it stops, as for a wrong argument |
| A3 | A test for each of the five |
| A4 | Number of failing draws and the first reason in the warning |
| A5 | 0.2.0's engine refuses draws of the new one; help of `opal_as_tmbfit()` |
| B D1 | Biology of Laplace draws: `scope = "not checked"`, convergence is checked, on both engines. The check as a whole stays "failed", because `summary()` knows only passed and failed |
| B C3 | The grid catches the class `mcmc_nothing_estimated` |

**Found with the merge of #303**

* The runtime of #303 puts the reported quantities on every later tape of the objective. The processes of the chains tape it again, so `opal_mcmc()` switches them off for its own runtime (`object$env$opal_report_outputs(FALSE)`).
* `opal_multistart()`: outputs for the returned fit only. A point of a profile takes `outputs_id` from the fit already, with `configuration`. A test each.
* A model in which nothing is estimated got texts about its Hessian. It now says that nothing is estimated, and a grid calculates its outputs.
* Tests of #303 and of the grid that used `rdev_y`, or an `outputs_id` changed by hand, are adapted: the grid test now has a real other table.

**Starts, #406, from review A:** starts given on the sampler's scale (`qlogis((x - l) / (u - l))`, `log(x - l)`, `log(u - x)`) put Opakapaka's chain at log B0 = 8.41 instead of 21.995. Review B: chains are back within 150 warm-up iterations and the posterior is the same; the repair would rest on how StanEstimators 0.4.0 reads starts.

**Verified at fe397bf9:** whole suite 212 files, 54,874 passed, 0 failed, 42 skipped; extended tests of nine files (the eight above and `test-mcmc-v7.R`) 2,434 passed, 0 failed; `R CMD check` without vignettes and tests: the same 2 notes; 11 further mistakes on purpose, all noticed, among them review A's five.

**After reviewer B's second look:** W1, sampling and attaching keep the records of `derived` whose scope is "fit", on both engines and in grids; `.opal_draw_outputs()` gives keys and the matrix of draws by values (for #311); SparseNUTS's text on `globals` is left out; the largest number is in the text of `mcmc_argument`.

**Verified at ea1e15b6 (frozen for Gemini):** whole suite 213 files, 54,900 passed, 0 failed, 42 skipped; extended tests of nine files 2,440 passed, 0 failed; `R CMD check` without vignettes and tests: the same 2 notes; 4 further mistakes on purpose, all noticed (39 in all).
