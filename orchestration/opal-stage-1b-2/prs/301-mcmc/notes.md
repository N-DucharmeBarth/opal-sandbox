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
