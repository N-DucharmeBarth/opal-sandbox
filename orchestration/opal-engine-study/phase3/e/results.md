# Phase 3 E: operator walk `opal.proto.dyn = "ops"` (2026-12-20)

Fork branch `tmp-engine-proto-e` (from `tmp-engine-proto` d2306d9). New file `R/proto-ops.R` (copy here), `tests/testthat/test-proto-ops.R`, and hook edits outside it, marked `# E:`: `R/proto-options.R` (default `ops_schedule = "default"`, value list union with `.opal_proto_values_ops()`, which extends `dyn` with `"ops"`, a resolve line forcing `dyn = "ops"` when `ops_schedule` is not default, globals) and `R/proto-dynamics.R` (a 4-line dispatch at the top of `.opal_proto_walk()`). I made these without waiting for an answer from the engine-study orchestrator. A, B, C files are untouched.

## What was built
* **Schedule** (`.opal_ops_schedule(data, schedule)`, plain R before taping): a table, one row per event with step, year, season, fraction `t` in [0,1], operator, state-hook mode and `gap` (fraction of the step since the previous event). Default = 0.2.0: `record` and `removal` at t = 0; at the last season `transition`, `record_sbio`, `inflow`, `state("year")` at t = 1; `state("step")` at t = 1 otherwise; no removal before `first_yr_catch`. `ops_schedule = "mid"`: removal at t = 0.5.
* **Walk** (`.opal_proto_ops_walk()`): the working state is one `N[age]` (and `N0`, the unfished state, through the same operators minus removal). Operators: survival (M over a gap, `exp(-M gap / n_season)`, one vector per distinct gap computed before the loop), removal (B's `.opal_proto_catch()` called unchanged with `S = 1`, so the hook applies no M and survival does), state (A's `.opal_proto_state()`), transition, record_sbio, inflow (A's `.opal_proto_recruit()`), record. Slot 6 (`.opal_proto_sel_step`, C) is called inside removal. Every contract hook is called with its signature unchanged; **no hook failed to fit**. Passing `S = ones` also keeps floating-point order identical to dev (`N*(1-h)*1*S`).
* **No time-indexed array on the tape**: `record` writes `number_ysa[y, s, ]` only where an observation reads it while taping (CPUE steps; first season for fisheries without catch, as `opal_model()` uses it), and every cell when not taping (reports; `purpose = "full"` also writes all). `number0_ysa`, `hrate_*`, `catch_pred_ysf` are written only when not taping (same values as `walk`'s reports). `catch_pred_fya` (composition input) and `spawning_biomass_y` are always written.

## Tests
* Identity, options off (`identity.R`): **IDENTITY PASS** (`k/output/identity-e-off.csv`).
* Exactness `dyn=ops` vs dev (`walk` is exact vs dev): opakapaka / io_yft / WCPO objective relative difference 0 / 0 / 0, gradient 0 / 0 / 2.7e-14. With K's options on (`fixed sel=batched lik=lean zero_cells`): objective 2e-16 / 0 / 0, gradient 2.9e-16 / 2.0e-16 / 3.2e-12. **EXACT PASS** both (`identity-e-ops.csv`, `identity-e-ops-allon.csv`).
* `test-proto-ops.R` (schedule table for default and mid; ops = walk objective and gradient on opakapaka): 9 expectations pass.
* **The schedule drives it** (`ops_schedule=mid`; not an identity test; `identity-e-ops-mid.csv`, `schedule-direction.R`). With catch taken after half the step's M, the same catch leaves less at the end of the step: higher harvest rates, lower spawning biomass expected. Objective at the dev optimum (not refitted): opakapaka 67665.47 -> 67671.94 (+6.5); io-yft 14920.57 -> 14893.50 (-27.1); WCPO 4087.16 -> 4472.83 (+385.7). Terminal dynamic depletion io-yft 0.488 -> 0.448, WCPO 0.182 -> 0.098; max harvest rate io-yft 0.128 -> 0.143, WCPO 0.419 -> 0.504; WCPO catch-cap penalty 0 -> 319. Direction as expected.

## Cost (`k/cost.R`, rows `e-*` in `k/output/cost.csv`; load 0.9-1.0 at starts, one R job at a time)
| model | dyn | joint tape lines | joint gradient (s) | Laplace gradient (s) | inner Hessian steady (s) | Laplace tape lines | peak MB |
|---|---|---|---|---|---|---|---|
| io-yft | walk | 954,475 | 0.013 | 21.5 | 3.78 | 956,264 | 1479 |
| io-yft | lean | 628,208 | 0.011 | 18.3 | 2.94 | 628,450 | 1165 |
| io-yft | ops | 954,475 | 0.013 | 21.6 | 3.74 | 956,264 | 1480 |
| WCPO | walk | 3,703,938 | 0.047 | 110.4 | 14.4 | 3,704,281 | 4159 |
| WCPO | lean | 3,245,323 | 0.045 | 103.1 | 13.2 | 3,245,228 | 3616 |
| WCPO | ops | 3,703,938 | 0.060 | 117.9 | 15.9 | 3,704,281 | 4034 |

* `ops` has **exactly `walk`'s tape** (identical line counts). The operator form costs nothing on the tape, and dropping the time-indexed numbers array does **not** change tape lines (assignments into a constant-padded array are not tape operations) or, within noise, memory. The gap to `lean` is the catch hook's plain form, which `ops` uses because the brief asks for the hook unchanged.
* WCPO timings for `ops` are 6-27% above `walk` (joint gradient 0.060 vs 0.047 s at ms resolution, Laplace gradient 7%, inner Hessian 10%); io-yft is equal. I did not repeat the WCPO rows, so I cannot separate overhead from noise.
* To get `lean`'s saving, `ops` must call B's lean catch variant under taping (`ctx$lean`, `ctx$need_fy`, which `.opal_proto_ctx()` sets from `dyn == "lean"`). That needs a one-line change in `.opal_proto_ctx()` (K), not a signature change. Not done.

## Readability
`R/proto-ops.R` is 258 lines (51 comment lines, mostly the header table of operators and events). The walk:
```r
for (ev_k in steps) {
  y <- ev_k$y[1]; s <- ev_k$s[1]
  for (i in seq_len(nrow(ev_k))) {
    if (ev_k$gap[i] > 0) .opal_ops_survival(st, S_gap[[format(ev_k$gap[i], digits = 15)]])
    switch(ev_k$op[i],
      record = ..., removal = .opal_ops_removal(ctx, st, rc, y, s), state = ...,
      transition = ..., record_sbio = ..., inflow = ...)
  }
}
```
Each operator is a 3-14 line function and the table is the model's timeline (`.opal_ops_schedule(data)` prints it). No parameter-dependent branching (branches are on the schedule, data and `ctx$taping`); fixed iteration counts; schedule and gap survivals built before taping. No optimisation was added, so there is only the plain form.

## Not done / caveats
* `mid` is evaluated at the dev optimum, not refitted. The table supports a `record` at another fraction (e.g. CPUE mid-step) but no schedule builds one.
* A, B and C not merged: hook calls were tested with the base's reference hooks. D should add `ops` and the new option `ops_schedule` to the merged matrix.
