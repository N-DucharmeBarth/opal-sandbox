# Part C of #301: plan (worker, 2026-12-31; from the code at ec643924, nothing built or run yet)

**Three pull requests,** each on its own base, in this order. All proposals.

| | Functions | Size and why alone |
|---|---|---|
| **C1** `301-starts-profile` | `opal_jitter`, `opal_multistart`, `opal_profile`, `plot_opal_profile` | the two on starts need little: they work through `opal_rtmb()`, `opal_fit(start = )` and `x$bounds`. The profile needs the internal change of a map |
| **C2** `301-grid` | `opal_grid`; scenarios are configurations; the benchmark harness on the new engine | a new form of an argument and its help; needs nothing of C1 |
| **C3** `301-mcmc` | `opal_mcmc`, `opal_attach_mcmc`, `opal_grid_mcmc`, `opal_grid_draws`, `opal_check(scope = "mcmc")` | processes, memory (#411) and draws; needs C2 for the two on grids |

**Starts and maps changed by hand today.** Only `opal_profile()` changes a stored object: it gives `opal_update()` other `parameters`, `map` and `bounds`, which v7 refuses.
`opal_jitter()` and `opal_multistart()` change only the start of the optimiser; `opal_mcmc()` tapes the joint density itself with `random = NULL` (`.opal_make_tape()`).
* Internal `.opal_pin(x, parameter, members, value)` for v7: values, map and bounds at the top of the object, `engine_inputs` untouched (R9: prior, density and b of the pinned element stay), `phases` dropped, new identity.

**What it changes in a stored object.** Profile points are in `derived$<name>$fits`, whole objects that no longer follow from their configuration.
* `.opal_check_engine_inputs()` would refuse them after any change of the engine, with the wrong advice (G1). Proposal: a point keeps a field `pinned` (parameter, elements, value), inside the identity;
  the check applies it to the inputs that it makes again and then compares. `opal_update()` and `init_from()` of a point keep it or say so.
* Such a point has the prior of a fixed `sigma_r` switched off for `opal_tune_sigma_r()` (Gemini on #377): with the field that can be said.
* Size: a v7 object of `opal_baseline` is 32 MB, so 20 points are 640 MB, and each validation hashes them. Proposal: a point is stored without `config` and `engine_inputs`, and `opal_derived()` puts them back.
* The terms of a profile take the names of `objective_terms`; the grid's checkpoint files keep their key, which has the identity. Multistart must not calculate outputs of every start (#303).
* Points with nothing free are evaluated, not fitted, as today.

**What MCMC on the new engine needs.**
1. `opal_check_draws()` through the numeric pass for each draw (0.29 s on `io_yft`: 2,000 draws are 10 minutes, 0.2.0 6), and `.opal_check_engine_inputs()` first (Gemini on #304).
2. The chains' processes: does the engine's function find opal there by itself, or does it need `globals`? `.opal_reached_code()` can list them. To try with an installed opal and with `load_all()`.
3. #411: with `laplace = TRUE` each process tapes the Hessian again without the memory option (2.08 GB against 0.62 on Opakapaka). First try to set it in what the process evaluates; if that fails, refuse Laplace sampling with a clear message.
4. Bounds in the joint density: fixed effects their own, deviations none, matched by name. Draws are stored as `rdev_est`. The test author's `test-spec-301-mcmc.R` applies.
5. Until #361, b stays that of the `parameters` rows: the warning on b below 1 for sampled deviations works on v7 now. A record of the b used goes with the draws, so that #361 can tell old draws.

**Questions.**
1. Does C3 wait for #361, or come before it with the warning? I propose before: under the default rows b is 1 already.
2. Store profile points without the two large tables, as above? It changes the stored form on v7 only.
3. `opal_grid()` on v7: may a scenario be a function of `cfg` as well as a configuration (`list(low_h = function(cfg) parameter_values(...))`)? I propose configurations only.
4. Is the benchmark harness part of C2, or a pull request of its own? It touches workflows and the baselines of `benchmark.yaml`.
