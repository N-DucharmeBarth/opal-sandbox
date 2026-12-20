# Phase 3 interface contract (`tmp-engine-proto`)

Worker K, 2026-12-20. Binding for A (state-space states), B (catch and cap), C (lean likelihoods and dynamics) and D (integration). Base: upstream `dev` b69f483b on the fork branch `tmp-engine-proto`; commit SHAs of the base assembly are in `k/base-commits.md`. Harness scripts in `k/`.

The rule behind every choice below: **each worker edits only its own files**; every shared function (`opal_model()`, `do_dynamics()`, `get_length_like()`, `get_weight_like()`, `.opal_runtime_data()`) is touched once, by K, to call a hook at a fixed place. A merge of A, B and C is then a union of new files plus the three workers' value lists.

## 1. Options

### Names, defaults, reading

All prototype options are R options named `opal.proto.<module>`. Every default is dev's behaviour.

| option | values (first = default = dev) | module / owner | in the base |
|---|---|---|---|
| `opal.proto.purpose` | `"estimation"`, `"full"` | build purpose (K) | yes |
| `opal.proto.zero_cells` | `FALSE`, `TRUE` | zero-count composition cells skipped (K; `dm-zero-cell.patch`) | yes |
| `opal.proto.rdev` | `"step"`, `"matrix"` | recruitment deviation map `rdev = M z` (K; `p1-basis.patch`) | yes |
| `opal.proto.bias_adj` | `"data"`, `"zero"`, `"one"` | bias adjustment by mode (K) | yes |
| `opal.proto.fixed` | `FALSE`, `TRUE` | mapped-out parameters as constants (K; `p3-pre`) | yes |
| `opal.proto.sel` | `"plain"`, `"batched"` | selectivity length-to-age in one product (K; `p3-sel`) | yes |
| `opal.proto.lik` | `"plain"`, `"lean"` | composition likelihood form (K: multinomial from `p3-lik`; **C** adds DM, Dirichlet, estimated key) | multinomial |
| `opal.proto.dyn` | `"loop"`, `"walk"`, `"lean"` | population loop: dev loop; the hooked event walk; the walk with tape-only outputs (`p3-dyn`) (K; **C** extends) | yes |
| `opal.proto.dyn_skip0` | `FALSE`, `TRUE` | lean walk drops the unfished trajectory while taping (`p3-dyn`'s `skip0`; drops its ADREPORTs) | yes |
| `opal.proto.state` | `"deterministic"`, (A: `"random"`, ...) | state mode (**A**) | reference only |
| `opal.proto.catch` | `"pope"`, (B: `"pope_cap_full"`, `"pope_cap_survivors"`, `"pope_cap_softmin"`, `"baranov_solve"`) | catch module and cap (**B**) | reference only |

* **Read once, at build time, recorded.** `.opal_proto_stamp(data, map, parameters)` (in `R/proto-options.R`) reads the options and, if any is not its default, writes the resolved list to `data$opal_proto` (with `version`, and for `fixed = TRUE` the constant values computed from the map). It is called by `.opal_runtime_data()`, through which every opal-object build passes (`opal_build()`, `opal_rtmb()`, phases, MCMC, OSA). Inside the model only `.opal_proto(data)` is called: it returns `data$opal_proto` if present, otherwise the options (fallback for direct `cmb(opal_model, d)` builds; the harness stamps explicitly with `opal_proto_stamp_data()` so reports re-evaluated later see the same options). The runtime carries the record as `obj$opal_proto`; `opal_obj` objects built with options carry it in the runtime data; the harness writes it into every CSV row (`proto` column).
* **All defaults → no stamp**: the data list, and so the tape, is dev's exactly.
* **Existing names**: `opal.skip_zero_cells` (engine-validation, Z, P1, P3) is honoured as an alias of `opal.proto.zero_cells` (read only when the new name is unset). P3's `opal.p3_fixed`, `opal.p3_fast_lik`, `opal.p3_sel`, `opal.p3_dyn`, `opal.p3_skip0` are **replaced** by `fixed`, `lik = "lean"`, `sel = "batched"`, `dyn = "lean"`, `dyn_skip0`; the old names are not read. P1's switch (presence of `data$rdev_basis`) is replaced by `rdev = "matrix"` with `data$rdev_map`.
* **Values are validated** at stamp time against `.opal_proto_values_<module>()`, one function per module, each in its owner's file. A, B and C add values only by editing their own function (no shared list).
* **Implications** (applied by `.opal_proto_resolve()`, K): `state != "deterministic"` or `catch != "pope"` forces `dyn = "walk"` if it was `"loop"` (the dev loop has no hooks). `purpose = "full"` turns `zero_cells` and `lik = "lean"` off for that build (they use unmarked observations; OSA and simulation need the full likelihood), keeps everything else.

### Build purpose

`"estimation"` (default): fits, profiles, MCMC. `"full"`: every observation cell in the likelihood, observations OBS-marked as dev does: OSA (`opal_osa()` → `.opal_residual_result()` builds with `purpose = "full"`, as Z's `osa-full-likelihood-scope.patch`), simulation (`obj$simulate()`), residuals. The zero-cell code also keeps the run-time guard of the engine-validation patch (`osa`/`simref` classes on the observation never take a shortcut). Every module must state what it does under `"full"` (A: states simulated with their process error; C: lean forms off or proven equal).

## 2. Slots and hooks

The model's call sequence with the hooks, in order. "Owner" = the only worker who edits that function's body; K put the call in the base.

| # | slot | function (file) | inputs → outputs | reference (base) | owner |
|---|---|---|---|---|---|
| 1 | options record | `.opal_proto(data)`, `.opal_proto_stamp()` (`R/proto-options.R`) | data → resolved list | as above | K |
| 2 | fixed parameters as constants | top of `opal_model()` (`R/model.R`) | `opal_proto$fixed_values` replace parameters before `getAll` | `p3-pre` | K |
| 3 | recruitment deviation map | `.opal_proto_rdev(proto, ...)` (`R/proto-rdev.R`), called in `opal_model()` after the defaults block | `rdev_z`, `data$rdev_map` (k x r) → `rdev_y = M z` written into `parameters`; prior on z with density N(0, sigma_r²) | `p1-basis` | K |
| 4 | bias adjustment by mode | `.opal_proto_bias_adj(proto, bias_adj_y, init_bias_adj_a)` (`R/proto-rdev.R`), in `opal_model()` | `"data"`: data's vectors (penalised Methot-Taylor); `"one"`: b = 1 (Laplace, MCMC); `"zero"`: b = 0 (fixed deviations) | yes | K |
| 5 | selectivity length-to-age | `get_selectivity()` (`R/selectivity.R`) | `sel = "batched"`: one product `t(pla) %*% S` when `pla` is constant | `p3-sel` | K |
| 6 | per-step selectivity | `.opal_proto_sel_step(ctx, y, s)` (`R/proto-sel.R`) | → `[n_fishery, n_age]` selectivity of the step; `ctx$sel_time_invariant` says whether the walk may hoist it | `sel_fya[, y, ]`; hoisted (year 1) only when time-invariant (no 3-D `sel_fa_external`) | **C** |
| 7 | dynamics dispatch | first lines of `do_dynamics()` (`R/dynamics.R`) | `dyn != "loop"` → `.opal_proto_walk()` | | K |
| 8 | event walk | `.opal_proto_walk()` (`R/proto-dynamics.R`) | per step (y, s): **(a)** fishing at the start of the step via the catch module (Pope instantaneous, or Baranov spread over the step), which also applies the step's M; steps before `first_yr_catch` apply M only; **(b)** at the end of the last season: ageing, plus group; **(c)** recruitment into age 1 at season 1 of the next year (dev's fraction; a recruitment fraction other than the year start is reserved, `ctx$rec_season = 1`); **(d)** after every transition the state hook. Output list as `do_dynamics()` plus `lp_state` | `p3-dyn` generalised | K (C edits only regions marked `C:`) |
| 9 | catch module and cap | `.opal_proto_catch(ctx, N_a, y, s, sel_fa, S_a)` (`R/proto-catch.R`) | numbers at the start of the step → `list(n_end_a` (numbers at the end of the step, before ageing), `catch_fa` (catch at age by fishery, rows for `ctx$need_f` only in lean mode), `hrate_a`, `F_f`, `penalty`, `catch_f` (catch in catch units, NULL in lean mode)) | dev's Pope known-catch: `F_f = C / (sum(sel N w) + 1e-6)`, `posfun(1 - sum F, 0.001)` penalty, `n_end = N (1 - h) S` | **B** |
| 10 | recruitment | `.opal_proto_recruit(ctx, sbio, y)` (`R/proto-state.R`) | → recruits (numbers) | `get_recruitment(sbio, rdev_y[y], ..., bias_adj_y[y])` | **A** |
| 11 | state | `.opal_proto_state(ctx, y, s, N_pred_a, what)` (`R/proto-state.R`); `what` is `"init"`, `"step"` or `"year"` | deterministic prediction → `list(N_a, nll)`; nll summed into `lp_state`, added to `nll` in `opal_model()` (only when non-zero by construction: deterministic adds nothing) | identity, nll 0 | **A** |
| 12 | initial state | `.opal_proto_state(..., what = "init")` on `get_initial_numbers()`'s `Ninit` | | identity | **A** |
| 13 | composition likelihood | `.opal_proto_comp(cc)` (`R/proto-lik.R`), called at the top of the per-fishery loop of `get_length_like()` and `get_weight_like()` | `cc`: list(kind `"lf"`/`"wf"`, switch, catch_ya `[n_obs x n_age]`, pla, R (rebin `[nb x n_len]`), X_flat, X_int `[n_obs x nb]` (unmarked), n_int, tau (log), addtocomp, inc (logical: removal fishery off and n > 0)) → `NULL` (not handled: dev code runs) or the vector of `-log p` per observation | multinomial lean form (`p3-lik`): only while taping (`catch_ya` AD), constant `pla`, single scheme per fishery, `zero_cells` on, purpose estimation | **C** (DM, Dirichlet, estimated key) |
| 14 | parameter plumbing | `opal_proto_setup(x, ...)` helpers, one per module (`R/proto-rdev.R`: `opal_proto_rdev_setup()`, K; `R/proto-state.R`: `opal_proto_state_setup()`, **A**; `R/proto-catch.R` if B needs parameters) | an `opal_obj` (or `list(data, parameters, map, random)`) → the same with the module's parameters added at the **position** of the parameter they replace, the map, bounds and `random` adjusted | `rdev_z` in the position of `rdev_y`, `map$rdev_y` dropped | per module |

`ctx` is built once per evaluation by `.opal_proto_ctx()` (`R/proto-dynamics.R`) and holds `proto`, the data and parameters (as an environment), `n_*`, `S_a`, `sel_time_invariant`, `need_f` / `need_fy` (cells a composition uses), `taping` (`inherits(sel_fya, "advector")`), `lean` (`dyn == "lean" && taping`), and `rec_season`. Modules may add fields to `ctx` only inside their own functions.

**Compression**: `TMB::config(tmbad.sparse_hessian_compress = 1)` on for the deterministic state, off for state-space (P2). It is global TMB state, not an option: the harness sets it from `state` (`k/models.R`, `proto_compress()`), and every CSV row records it.

**Selectivity constant or per step**: dev's `get_selectivity()` is time-invariant; per-step selectivity enters only as a 3-D `sel_fa_external` (`ctx$sel_time_invariant = FALSE`). C's per-step option goes in slot 6 only.

**What each worker may edit**:

* A: `R/proto-state.R` (slots 10-12, 14), new files `R/proto-state-*.R`; nothing else. If A needs something in the walk, ask K/D for a hook (state it in `a/results.md`); do not edit `R/proto-dynamics.R`.
* B: `R/proto-catch.R` (slot 9), new files `R/proto-catch-*.R`. `get_harvest_rate()` stays dev's (exported; not on the model path).
* C: `R/proto-lik.R` (slot 13), `R/proto-sel.R` (slot 6), new files `R/proto-lik-*.R`, and the regions of `R/proto-dynamics.R` marked `# C:` (vectorisation). C's per-step selectivity must not change slot 9's signature.
* Everyone: `opal_globals()` needs every new function used inside the model (MCMC's `sample_sparse_tmb` globals): add yours to `.opal_proto_globals_<module>()` in your own file; `opal_globals()` concatenates them (K).
* Tests and harness: `tests/testthat/test-proto-<module>.R` (own file); sandbox `phase3/<worker>/`.

## 3. Invariants

1. **Options off = dev, bit-identical**: objective and gradient of opakapaka, `io_yft_data` and `opal_baseline` equal (`identical()`, not `all.equal`) to the installed dev library (`k/identity.R`). Run before every push.
2. **AD-safe**: no `matrix()`, `as.numeric()`, `c()` on AD vectors without `ADoverload`; matrix products of AD matrices through `.opal_matmul()`; `RTMB::matrix()` where a class must survive (P1 lesson).
3. **No data-dependent branching on AD values** except through documented smooth forms (`posfun`, soft minimum with stated sharpness). Branching on data, options or `inherits(x, "advector")` is allowed; the `inherits` branch must give the same value both ways (numeric reports use the dev path where the lean one is tape-only).
4. **Markov when the state is random**: the state hook at (y, s) reads only the previous step's state and the step's inputs.
5. **Exact where meant to be**: zero-cell skip, lean forms, `fixed`, `sel = "batched"`, `dyn = "walk"/"lean"`, a cap when slack: objective and gradient within 1e-10 relative of options off (P3 measured 3e-12 / 3e-11 on WCPO).
6. **Purpose "full"** is a complete likelihood: OSA and simulation give dev's results with every K option on.

## 4. Tests every worker runs

1. Identity (`Rscript --no-init-file k/identity.R <dev-lib> <proto-lib>`): all options off, three models, objective and gradient identical. Prints `IDENTITY PASS` / `FAIL` and writes `k/output/identity-<sha>.csv`.
2. Exactness of each own option against options-off (`k/identity.R --exact opal.proto.<module>=<value> ...`): relative differences of objective and gradient; meant-to-be-exact options ≤ 1e-10.
3. Cost (`k/cost.R <model> <options...>`): one CSV row per call (columns in `k/README.md`).
4. Fit (`k/fit.R <model> <options...>`): Laplace fit with the study's driver.

## 5. What A-C must know

* The base's walk (`dyn = "walk"`) is exact against the dev loop and is where A's and B's modules run; with `dyn = "loop"` they force the walk. Under `dyn = "lean"` the catch module returns catch-at-age only for `ctx$need_f[y, ]` and `catch_f = NULL`.
* `p3-dyn` assumed time-invariant selectivity and weight; the base walk hoists only when `ctx$sel_time_invariant` (weight at age is always time-invariant in `opal_model()`).
* Lean multinomial and zero-cell skip are off under `purpose = "full"`; anything new must say the same or be exact with OBS-marked data.
* P1's lessons for parameter plumbing: priors index parameters by position, so the new parameter takes the replaced one's position; drop `map$<old>`; bounds and names of the old parameter do not apply.
* `opal_model()`'s text changed, so stored fits rebuilt with `rebuild_opal_object()` / `opal_read()` warn "implementation checksum differs" (a warning, not an error); B's stored-fit test should expect it.
* The state hook is called with `what = "init"` at (1, 1) on `get_initial_numbers()`'s `Ninit`; `lp_state` enters the objective only when `state != "deterministic"`, so the deterministic walk adds nothing to the tape.
* A module's own option values go in its `.opal_proto_values_<module>()`; its in-model functions in its `.opal_proto_globals_<module>()` (`opal_globals()` collects them).
* Under `dyn = "lean"` the catch hook is `.opal_proto_catch_pope_lean()` (hoists `sel * weight` when time-invariant); B's forms need a lean and a plain variant, or must say that they force the plain walk.
* `opal.proto.fixed` needs the map at stamp time: it works through opal objects and the harness (`proto_inputs()`), not when the option is set after the data were stamped.

## 6. Status of the base (K, 2026-12-20)

Fork `tmp-engine-proto` at d2306d9 (K5 6d6c653 plus the fork's documentation commit; commits and per-option exactness in `k/base-commits.md`). Identity: PASS after every commit. Every K option exact (≤ 3.3e-12 relative gradient, m). Baseline cost rows in `k/output/cost.csv` (summary in `k/results.md`).
