# Phase 3 F: lean Baranov, unfished trajectory kept, per-step selectivity

Worker F, 2026-12-20. R 4.6.2, RTMB 2.0, TMB 1.9.25; one 4-core container (15 GB). Fork branch `tmp-engine-proto-f` (8b1f565, on `tmp-engine-proto-int` b3b4047). All numbers **measured (m)** unless marked **estimated (e)**. Tape lines are exact counts; timings are single runs with the load average recorded (one R job at a time; load 1.0-1.1 unless a row says otherwise). Scripts and raw output: `f/` (`cost.R`, `exact.R`, `eval.R`, `fit.R`, `micro*.R`, `queue*.sh`, `tables.py`, `output/`). The study's recommended combination ("rec" below): `fixed`, `sel = batched`, `zero_cells`, `lik = lean`, `dyn = ops`, `catch = pope_cap_scalar`, deterministic state, `purpose = "estimation"` unless stated.

## Result

1. **The unfished trajectory costs nothing on the objective tape.** With `dyn_skip0 = FALSE` the joint tape of rec is 360,178 lines on io-yft (constant selectivity) with and without it, 1,614,794 against 1,614,786 on WCPO (+8 lines); the Laplace gradient, inner Hessian and memory are within the run-to-run noise (io-yft 18.6 against 17.6 s, WCPO 62.6 against 62.6 s; +10-30 MB). The unfished numbers only feed the ADREPORTs, which are built when `sdreport()` asks for them. Dynamic depletion and its ADREPORT are present (257 values on io-yft, 269 on WCPO) and equal to dev's to 1.8e-14 (io-yft) and 1.7e-15 (WCPO), all ADREPORT quantities compared. So `dyn_skip0` is not needed for the production loop; the saving D and P3 measured was the ADREPORT tape (see the sdreport timing below). It **kept one bug**: see "Found and fixed" (D3 skipped M on the unfished trajectory).
2. **Lean Baranov exists** (`catch = "baranov_lean"`, `R/proto-catch-baranov-lean.R`, 102 lines with the header) and is the same function as B's plain form: objective and gradient agree (objective ≤ 3.7e-16, gradient ≤ 5.8e-15 relative) under `walk` and `ops`, both purposes, constant and per-step selectivity, opakapaka, io-yft and WCPO, with the unfished trajectory kept. Finite objective and gradient at an infeasible point (`log_B0 - 1.5`; no non-finite gradient entry in any of the 30 cells); `simulate()` runs.
3. **Cost.** On io-yft the lean form cuts Baranov's tape from 1,015,977 to 816,129 lines (-20 %; the Baranov part alone, over lean Pope's 360,178: 655,799 → 455,951, -30 %) and the Laplace gradient from 47.2 to 35.7 s (-24 %), memory from 2,240 to 1,857 MB. Against lean Pope (rec) it is still **2.3 times the tape, 1.9 times the Laplace gradient and 5.1 times the inner Hessian time** (9.6 against 1.9 s). The inner Hessian, not the tape, is what makes a Baranov Laplace fit slow: see the fits.
4. **The cap with per-step selectivity**: the data bound removes 11.7 % of the tape on io-yft (523,730 → 462,622 lines; uncapped lean Pope 448,321, so the cap's own cost falls from +16.8 % to +3.2 %) and 4.3 % on WCPO (1,834,899 → 1,755,287; uncapped 1,742,802: +5.3 % → +0.7 %); exact when slack.
5. **A Laplace fit with Baranov is out of reach at this inner-Hessian cost**: warm-started from the Pope optimum, 36 gradient calls took 2,646 s (73 s each; Pope: 14.4 s each, 85 calls, 1,226 s) and the fit was not converged at the 45-minute cap (objective 14,391.57, maximum gradient 1.9). Joint (penalised) fits are fine.

## Found and fixed (a conflict the earlier exactness tests could not see)

**D3 x unfished trajectory.** D3 made a continuous removal (Baranov) own the interval to the next event and skip that gap's survival operator. `.opal_ops_survival()` applied the skip to both the fished numbers `N` and the unfished numbers `N0`; the unfished trajectory has no removal, so it lost the M of every step in which a removal ran. Opakapaka, plain walk against `ops`, both with Baranov: `spawning_biomass0_y` (year 2) 7,908 against 9,051, year 3 7,891 against 10,337; ADREPORT `dynamic_depletion_y` off by up to 96 %, `spawning_biomass0_y` by up to a factor 23 (opakapaka; io-yft 449 times, WCPO not run before the fix). **The objective and gradient do not read `N0`, so every exactness test on the objective (D's, B's, mine before the ADREPORT comparison) passed.** It was found by the ADREPORT comparison of the first check (the dynamic depletion is a quantity of interest the study keeps). Fix (+3/-3 lines in `R/proto-ops.R`): the survival operator takes `fished = !absorbed`, so an absorbed gap still ages `N0`. After it, plain walk and `ops` agree on every ADREPORT value to 5.3e-16 (opakapaka, Baranov plain and lean). Test: `test-proto-baranov-lean.R`, "the unfished trajectory stays".

## Exactness (task 3)

Identity (all options off against dev b69f483): see the section "Identity" below. Reference for the lean form: B's plain Baranov under the plain walk (`dyn = walk`, `catch = baranov_solve`), unfished trajectory kept (`dyn_skip0 = FALSE`, the default). Tests: `walk` + `baranov_lean` (the plain form, a dispatch check), `ops` + `baranov_solve` (D3), `ops` + `baranov_lean` (lean, with `lik = lean` under estimation). `opal.proto.baranov_steps` = 4 throughout. Relative differences (objective; gradient: max abs difference over max(1, max abs gradient)), every row `EXACT PASS (≤ 1e-10)`; full table `output/exact-*.csv`:

| model | selectivity | purpose | `walk` + lean | `ops` + plain | `ops` + lean | non-finite gradient entries at `log_B0 - 1.5` |
|---|---|---|---|---|---|---|
| opakapaka | constant | estimation | 0 / 0 | 2.2e-16 / 2.4e-17 | 0 / 3.7e-17 | 0 |
| opakapaka | constant | full | 0 / 0 | 0 / 0 | 2.2e-16 / 4.7e-17 | 0 |
| io-yft | constant | estimation | 0 / 0 | 3.7e-16 / 2.1e-16 | 1.2e-16 / 2.7e-16 | 0 |
| io-yft | constant | full | 0 / 0 | 0 / 0 | 2.4e-16 / 1.5e-16 | 0 |
| io-yft | per step | estimation | 0 / 0 | 1.2e-16 / 1.5e-16 | 1.2e-16 / 3.0e-16 | 0 |
| io-yft | per step | full | 0 / 0 | 0 / 0 | 0 / 3.0e-16 | 0 |
| WCPO | constant | estimation | 0 / 0 | 2.2e-16 / 1.0e-15 | 2.2e-16 / 5.0e-15 | 0 |
| WCPO | constant | full | 0 / 0 | 0 / 2.5e-19 | 2.2e-16 / 4.0e-15 | 0 |
| WCPO | per step | estimation | 0 / 0 | 2.2e-16 / 1.2e-15 | 2.2e-16 / 5.8e-15 | 0 |
| WCPO | per step | full | 0 / 0 | 0 / 6.7e-19 | 0 / 5.0e-15 | 0 |

(Per-step selectivity is C's `sel_mult_fya`; opakapaka per step is in the test file, not the table.) At the infeasible point the lean objective differs from the plain one by up to 9e-8 relative (1.784421e36 against 1.784421e36 to the printed digits on io-yft; the penalty is `sum(excess^2) / 0.001` of order 1e36 and the two forms round the cap differently): the same function in the binding region to 1e-7, not to 1e-10.

* **ADREPORT and dynamic depletion** (`exact-adrep-*.csv`): rec against dev, `dyn_skip0 = FALSE`: 1,028 ADREPORT values on io-yft, 257 of them dynamic depletion, maximum relative difference 1.8e-14; WCPO 1,076 values, 269 of dynamic depletion, 1.7e-15; opakapaka 304 values, 76 of depletion, 1.9e-15. With `dyn_skip0 = TRUE`: 257 / 269 values and no dynamic depletion (it and the unfished SSB are dropped). Lean Baranov against plain Baranov after the fix: opakapaka 5.3e-16 (all four ADREPORT quantities); io-yft and WCPO were run before the fix (`adrep-baranov-*`: 449-fold differences in `spawning_biomass0_y`) and re-checked by the test on opakapaka only.
* `testthat` (`test-proto-baranov-lean.R`, 49 expectations, 25 s; `test-proto-int.R` 5 pass, `test-proto-catch.R`, `test-proto-ops.R`, `test-proto-options.R` pass): the four tests of the table, the unfished trajectory (including `sdreport` ADREPORT values), finiteness at `log_B0 - 1.5` with `simulate()`, and the cap.

## Readability (the lean removal)

`R/proto-catch-baranov-lean.R` is 102 lines (35 of header: the maths, the Newton count and what is left off), B's plain form 83 lines. The removal reads like the maths:

```r
for (k in seq_len(ctx$bar_steps)) {
  nZ <- nM - .opal_matmul(Tm, RTMB::matrix(F_f, ncol = 1))[, 1]   # -Z = -M_step - t(sel) F
  e_a <- exp(nZ)
  g_a <- expm1(nZ) / nZ                                           # (1 - exp(-Z)) / Z
  q_a <- (g_a - e_a) / nZ                                         # g' = (e - g) / Z
  S1 <- prod(sel, g_a); FS2 <- F_f * prod(sel2, q_a)
  # F + (C - F S1) / (S1 + F S2) = (C + F F S2) / (S1 + F S2)
  F_new <- (c_a + F_f * FS2) / (S1 + FS2 + 1e-12)
  ex <- ctx$bar_k * logspace_add((F_new - ctx$bar_Fmax) / ctx$bar_k, 0)
  F_f <- F_new - ex                                               # smooth minimum with Fmax
  if (k == ctx$bar_steps) pen_f <- sum(ex * ex) / 0.001
}
```

(`prod(M, x)` is the exploitable biomass `M (w N x)` of the fisheries with catch as one matrix product, `w` the weight at age for weight units.) What differs from B's plain form, all of it off the tape or cheaper, none of it a change of function: **the fisheries with catch in the step** (data) are the rows of the matrices, the others have F = 0 exactly and their rows were dead operations (the rows of an active set are built once per set when the selectivity is time-invariant: 13 sets on io-yft, 14 on WCPO; every step otherwise); **the weight is applied to the age vector** (`w N g`), so with per-step selectivity the two `n_fishery x n_age` products B forms every step (`sel * w`, `sel * w * sel`) are not needed (`sel^2` is); g' as `(e - g) / Z` (two operations instead of five); `-Z` formed as one subtraction; no harvest rate at age and no catch by fishery on the tape (reports use B's plain form, which the dispatch calls whenever the walk is not `ops` while taping). One count for the one-step tape, `n_fishery = 20`, `n_age = 28`, 14 active fisheries (`micro7.R`): plain 5,400 lines per step, lean 3,880 (-28 %); with 4 active, 4,118 against 2,070 (-50 %). io-yft has 9-16 active fisheries per step (mean 14.2 of 20), WCPO 5-14 (11.4 of 15), hence the -30 % on the Baranov part.

**Hooks outside the new file** (state them): `R/proto-catch.R` +1 value (`"baranov_lean"` in `.opal_proto_values_catch()`), 3 lines in the dispatcher (`.opal_proto_catch()`: lean under `dyn = "ops"` while taping, B's plain form for `baranov_lean` otherwise), `.opal_proto_cap()` and the globals list; `R/proto-ops.R` the `cont` test (+ `baranov_lean`) and the D3-fix above. `baranov_lean` is a separate value, not a replacement of `baranov_solve`, because the plain form has to remain available under `ops` as the exactness reference. Lean Baranov is not used under `dyn = "lean"` (K's lean walk keeps B's form, which has its own `ctx$lean` branch).

## What conflicts with what

* **D3 x unfished trajectory**: above (fixed). The same skip would have wrong-footed any future operator that takes over an interval; the survival operator now says which trajectory it acts on (`fished = `).
* **`opal.proto.baranov_steps` and `baranov_Fmax` are read at run time and not stamped** (B's design, unchanged). A runtime built under one value reports under another unless the option is held; the lean form reads them once per evaluation, as B's. Not a new conflict, but it matters for the fits: hold the option.
* **Weight at age must be the same for every fishery** in the lean form (it uses `weight_fya[1, 1, ]`); true in `opal_model()` (contract 5). A fishery-specific weight needs one `w` per active-set pattern.
* **Per-step selectivity with `catch = baranov_lean`**: tape +14 % (816,129 → 931,674 on io-yft) for the `sel^2` matrix and the selection of active rows every step, against +15 % for plain Baranov and +45 % for rec with per-step selectivity before the cap fix.
* **Lean Baranov x Laplace**: the tape is 2.3 times lean Pope's but the inner Hessian takes 5.1 times as long (9.6 against 1.9 s on io-yft, 9.5 s plain): see "Where the Baranov time goes".
* No conflict with `dyn_skip0`, `purpose = "full"`, `zero_cells`, `lik = lean`, the unfished trajectory, or A's state (not run: the lean form touches only the removal).

## Cap with per-step selectivity (task 5)

`pope_cap_scalar` took `max_a sel_fa[f, ]` per fishery per step when the selectivity varies by step (n_fishery x n_age operations per step: +15-17 % tape, D). Fix, in `.opal_proto_cap_scalar()` (B's file, +14 lines, called with `y = y` from both Pope forms): with C's per-step input `sel_fa(y) = sel_fya(y) * mult(y)`, `max_a (sel * mult) <= max_a sel_fya * max_a mult`; the first factor is formed once per evaluation (`sel_fya` is the same in every year in dev), the second is data computed in R (`apply(mult, c(1, 2), max)`). A step then costs n_fishery operations. It is a bound, not the maximum (the cap acts a little earlier where the two maxima are at different ages), so it is exact when slack, as the unbounded form: objective and gradient equal to `catch = pope` to 1e-10 under `walk`, `lean` and `ops` (opakapaka, per-step selectivity; the test) and finite at `log_B0 - 1.5`. D's second suggestion, selectivity normalised to a maximum of 1, changes the model (dev's selectivity is not normalised: length-based curves average to values below 1) and was not tried.

| io-yft, per-step selectivity, rec | joint tape lines | Laplace gradient (s) | inner Hessian (s) | peak memory (MB) |
|---|---|---|---|---|
| before the fix (`max` per step; queue 1, `rec-skip0FALSE-sel1`) | 523,730 | 21.7 | 1.99 | 983 |
| after the fix (`cap-after-sel1`) | 462,622 (-11.7 %) | 20.3 | 2.47 | 902 |
| uncapped lean Pope, same settings (`pope-sel1-joint`, joint only) | 448,321 (the cap is now +3.2 %; it was +16.8 %) | | | 559 |

## Costs (tasks 1, 4)

Settings of every row: rec (`fixed`, `sel = batched`, `zero_cells`, `lik = lean`, `dyn = ops`, `dyn_skip0 = FALSE`), `catch` as named, `K_SIGMA=map` (sigma_R at the model's map, deviations random in the Laplace columns). Constant selectivity unless "per step". Full table from `python3 tables.py`; the first block of rows is queue 1 (lib `lib-proto`, same Pope code), the Baranov rows are lib `lib-proto3`. WCPO Baranov rows are joint only (no Laplace: a WCPO Laplace gradient row with Baranov would take about 10 minutes each and the time box was spent on the fits).

**io-yft (20 fisheries, 28 ages, 256 steps)**

| catch | selectivity | joint tape | joint gradient (s) | Laplace gradient (s) | inner Hessian (s) | peak memory (MB) |
|---|---|---|---|---|---|---|
| dev (loop, plain) | constant | 954,475 | 0.012 | 25.3 (33.8 sigma map) | 4.67 | 1,415 |
| lean Pope + scalar cap (rec), `dyn_skip0 = TRUE` | constant | 360,178 | 0.010 | 17.6 | 1.68 | 878 |
| lean Pope + scalar cap (rec), `dyn_skip0 = FALSE` | constant | 360,178 | 0.012 | 18.6 | 1.86 | 887 |
| plain Baranov (`baranov_solve`) | constant | 1,015,977 | 0.032 | 47.2 | 9.52 | 2,240 |
| **lean Baranov** | constant | **816,129** | 0.026 | **35.7** | 9.57 | 1,857 |
| rec, `dyn_skip0 = TRUE` / `FALSE` | per step | 523,876 / 523,730 | 0.012 / 0.014 | 21.5 / 21.7 | 2.16 / 1.99 | 941 / 983 |
| plain Baranov | per step | 1,167,332 | 0.050 | 51.4 | 11.44 | 2,318 |
| **lean Baranov** | per step | **931,674** | 0.031 | **38.6** | 9.35 | 1,910 |

**WCPO bigeye (15 fisheries, 40 ages, 268 steps)**

| catch | selectivity | joint tape | joint gradient (s) | Laplace gradient (s) | inner Hessian (s) | peak memory (MB) |
|---|---|---|---|---|---|---|
| dev | constant | 3,703,938 | 0.064 | 137.4 | 16.9 | 4,068 |
| rec, `dyn_skip0 = TRUE` / `FALSE` | constant | 1,614,786 / 1,614,794 | 0.034 / 0.033 | 62.6 / 62.6 | 6.29 / 7.09 | 1,659 / 1,679 |
| rec, `dyn_skip0 = TRUE` / `FALSE` | per step | 1,834,857 / 1,834,899 | 0.050 / 0.035 | 72.8 / 76.3 | 8.67 / 8.63 | 1,755 / 1,760 |
| plain Baranov (joint only) | constant | 2,426,338 | 0.057 | | | 1,028 (joint build) |
| **lean Baranov** (joint only) | constant | **2,301,557** | 0.054 | | | 988 |
| plain Baranov / **lean** (joint only) | per step | 2,622,043 / **2,446,340** | 0.085 / 0.064 | | | 1,090 / 1,021 |

(Memory of the joint-only rows is of a joint build, not comparable with the Laplace rows.) WCPO has 14 of 15 fisheries active in most steps, so the lean form saves less there: -5 % of the total tape, -15 % of the Baranov part (686,763 against 811,544 lines over the cap), against -20 % and -30 % on io-yft.

**The unfished trajectory (task 1)**: `dyn_skip0 = FALSE` against `TRUE` changes nothing measurable: tape +0 / +8 / +42 lines (io-yft / WCPO constant / WCPO per step), Laplace gradient 18.6 against 17.6 s and 62.6 against 62.6 s (noise ±1 s at load 1.0-1.1), inner Hessian 1.86 against 1.68 s and 7.09 against 6.29 s (first-call-sized noise), memory +10-30 MB. `sdreport()` on the joint objective takes 14.2 s with the unfished trajectory (1,028 ADREPORT rows) and 14.3 s without (257 rows): `adrep-time.log`. Rec against dev for the same options: 0.38 of the tape and 0.55 of the Laplace gradient time on io-yft (33.8 s with sigma_R mapped, the same setting; 0.74 against the sigma-free row), 0.44 and 0.46 on WCPO, unchanged by the trajectory.

### Fits (task 4; io-yft bundled data, deviations random, sigma_R estimated in [0.1, 2], `fit.R` = D's driver with `D_SKIP_SD`, no polish; load 0.9-1.3 throughout, nothing else running)

| | lean Pope + scalar cap (rec) | lean Baranov (`baranov_lean`) |
|---|---|---|
| penalised stage | 14,406.58, 241 iterations, 18 s | 14,405.12, 267 iterations, 27 s |
| Laplace stage start | from the penalised optimum | warm start: Pope's Laplace optimum (a cold start was run 6 min and abandoned: 3 min per gradient call) |
| gradient calls, function calls | 85, 91 (84 iterations, relative convergence) | 36, 46 (stopped by the 45-minute cap) |
| wall time, per gradient call | 1,226 s, 14.4 s | 2,646 s, 73 s |
| objective | **14,393.1497** | 14,391.5734 (not converged: maximum gradient 1.95; after 15 calls 14,391.64 and 2.9) |
| max gradient at the end | 8.4e-3 | 1.95 |
| B0, final depletion, sigma_R | 3,685,924, 0.3263, 0.2485 | 3,958,583, 0.3272, 0.2476 |

The two catch equations are different models and the objectives are not comparable (Baranov's is 1.6 lower, with B0 7 % higher and the same depletion). Pope's optimum equals D's (14,393.1497, B0 3,685,922; D's 1,131 s at load 4.5-6, mine 1,226 s at load 1.0-1.3: this container is slower). **Per gradient call the Baranov Laplace fit costs 5 times Pope's** (73 against 14.4 s), more than its Laplace-gradient row (35.7 against 18.6 s, 1.9 times) says: the fit's cost is the inner optimisation, a sparse inner Hessian per Newton step at 9.6 against 1.9 s. Traces: `fit-summary.R`.

### Where the Baranov time goes (a hypothesis, not tested)

Lean and plain Baranov have the same inner-Hessian time (9.6 and 9.5 s) although the lean tape is 20 % smaller, so it is not the line count. Each Newton step ends in 4 atomic matrix products per iteration (`.opal_matmul`) and the second-order reverse sweep of an atomic product is expensive; the `opal.atomic_matmul = FALSE` row (`F_ATOMIC=0` in `cost.R`) was written and not run. The next thing to try before choosing Baranov for the Laplace path: that row, then fewer iterations (3 or a better start) if the catch residual allows.

## Identity

`k/identity.R` (dev b69f483 against `tmp-engine-proto-f` 8b1f565, all options off): **IDENTITY PASS**, objective and gradient `identical()` on opakapaka (67665.4722335359), io-yft (14920.5693622637) and WCPO (4087.16408339187); `output/identity-f-off.csv`.

## Not done / limits

* A Baranov Laplace fit from a cold start, to convergence (and a pdHess for either fit: `D_SKIP_SD`); WCPO Laplace rows with Baranov (joint only); the `F_ATOMIC=0` row; WCPO per-step selectivity with the lean Baranov Laplace; io-yft/WCPO ADREPORT comparison of lean against plain Baranov after the D3 fix (opakapaka, `test-proto-baranov-lean.R`, only).
* Newton steps stay at 4 (B's choice); I did not re-derive the 1e-8 residual here beyond B's test (`test-proto-catch.R` passes).
* The penalty's scale at infeasible states (1e32-1e37 here) is unchanged B design.
* A's state-space mode with the lean Baranov was not run (the lean form touches only the removal).
