# Worker C: lean likelihoods and dynamics (phase 3) — results

Fork branch `tmp-engine-proto-c` (from `tmp-engine-proto` d2306d9): 032fa70 (C1-C3), e100ab6 (C4). Libraries: dev b69f483 at `/home/user/lib-dev`, prototype from the branch. Machine: 4 cores, one job at a time, load 1.0-1.2 at the end of every row (one row of Dirichlet, `o1-lf2-lik`, ran at load 1.74 and was repeated: `o1-lf2-lik-rerun` is the figure used). Every number below is **measured** (single run per row; timing noise between repeated, equal-tape rows is about ±15-20 %, e.g. identical-tape rows differ by that much, so read tape lines and memory first, times second) unless marked estimated. Harness: `c/` (copies of K's scripts with variants: `K_LIK=lf=3` switches a model's length-composition likelihood, `K_GROWTH=free` frees the growth parameters, `K_SELMULT=1` gives per-step selectivity).

## What was built (lines changed vs d2306d9)

| file | lines | what |
|---|---|---|
| `R/proto-lik-forms.R` (new) | +112 | `.opal_proto_pm()` shared prediction (pm = c M' + eps, s = rowSums(pm), M = R pla constant or on the tape), `.opal_proto_dm_lean()`, `.opal_proto_dirichlet_lean()`, `.opal_proto_multinom_lean_key()` (estimated key); scatter + `RTMB::rowSums` replace one `sum()` per observation |
| `R/proto-lik.R` (slot 13) | +17 / -3 | dispatcher: DM (needs `zero_cells`), Dirichlet (no condition on zero cells), multinomial with AD key |
| `R/proto-sel.R` (slot 6) | +20 / -1 | per-step selectivity: `data$sel_mult_fya` (test input, a data multiplier on the AD selectivity), one elementwise product on first use; sets `ctx$sel_time_invariant <- FALSE` |
| `R/likelihoods.R` | +4 | **outside C's files**: the hook input gains `X_prop` (unmarked proportions; the Dirichlet form needs them, `cc` had counts only). Additive, K/D should adopt it into the contract (slot 13 input list) |
| `tests/testthat/test-proto-lik.R` | +20 | lean vs plain, three likelihoods x constant/free growth (slow; `OPAL_PROTO_SLOW=true`) |

`R/proto-dynamics.R` was not edited: the walk already calls the slot-6 hook per step and the lean catch (`.opal_proto_catch_pope_lean`) already rebuilds `sel x weight` every step when `ctx$sel_time_invariant` is FALSE. Options off = dev: identity PASS (`c/output/identity-c-final.csv`; opakapaka, io-yft, WCPO identical objective and gradient).

**Does the dynamics still read like the model?** Yes. The likelihood forms each carry their maths in a comment above the function and dev's per-observation loop is the reference (the test compares against it); e.g. the DM form reads `lgamma(n+1) - sum lgamma(x+1) + lgamma(A) - lgamma(n+A) + sum(lgamma(x + A pred) - lgamma(A pred))` almost line for line. The only non-obvious pieces are the scatter into a zero matrix (`W[lin] <- w; rowSums(W)`) and the cell index lists built in R; both are commented.

## Exactness (measured; objective and gradient against options off, 1e-10 relative threshold)

All pass, estimation and `purpose = "full"` (lean forms are switched off there by the record, so full is dev's): 

| case | purpose | fn rel | gradient rel (max) |
|---|---|---|---|
| io-yft multinomial / Dirichlet / DM, lean form alone, `fixed` or not | estimation | ≤ 3.5e-16 | ≤ 4.9e-16 |
| io-yft multinomial / Dirichlet / DM, all P3 + C options | estimation | ≤ 3.4e-16 | ≤ 4.8e-16 |
| io-yft growth free, multinomial / Dirichlet / DM, all options on | estimation | ≤ 3.4e-16 | ≤ 1.5e-15 |
| io-yft growth free, DM, all options on | full | 0 | 8.3e-16 |
| WCPO, all options on | estimation | 0 | 3.2e-12 |
| WCPO growth free, all options on | estimation | 2.2e-16 | 3.5e-14 |
| io-yft Dirichlet / DM, all options on | full | ≤ 1.1e-16 | ≤ 5.6e-16 |
| option 4: walk vs lean walk, per-step selectivity, io-yft DM | estimation | 0 | 3.5e-16 |
| option 4: WCPO | estimation | 2.2e-16 | 1.4e-12 |

(Exact figures per case are in `c/output/identity-*.csv`; every case printed `EXACT PASS`.) Option 4 cannot be compared with dev (dev has no per-step selectivity on the tape): its reference is the hooked plain walk (`dyn = walk`), which K proved equal to the dev loop.

## Option 1: Dirichlet-multinomial lean form

**Finding: exact, but it removes nothing from the tape that the zero-cell skip had not already removed.** DM lean vs the dev DM code with `zero_cells = TRUE`: tape lines identical (694,887 joint; 343,472 with the P3 set), memory and times equal within noise. Reason: after the skip, what remains per positive cell is `lgamma(x + a) - lgamma(a)` with `a = A pred`, two lgamma calls that no algebra removes; the saving a lean form can make (batching the rebin and the normalisation) is already done by TMB's tape optimiser. Terms that cannot be skipped: `lgamma(A)` and `lgamma(n_i + A)` (one pair per observation; they carry the concentration `A = exp(log_tau)`), and the normaliser `s_i` of the predicted proportions, which sums every bin including the empty ones. Zero-cell interaction: DM lean needs `zero_cells` (the dispatcher takes it only then, so the options meet in one place); with it off dev's code runs. The step is kept because it is exact and removes the per-observation R loop (build time) but it is not a tape gain; **D should not count it as one.**


**io-yft, DM (lf_switch 3): option 1** (measured; ratio to the first row; load at end of run in last column)

| row | tape lines (joint) | joint gradient s | tape lines (Laplace) | Laplace gradient s | inner Hessian s (steady) | peak MB | load |
|---|---|---|---|---|---|---|---|
| options off | 9.261e+05 (1.00x) | 0.017 (1.00x) | 9.279e+05 (1.00x) | 22.76 (1.00x) | 3.747 (1.00x) | 1314 (1.00x) | 1.04 |
| prerequisites (fixed, zero_cells) | 6.949e+05 (0.75x) | 0.012 (0.71x) | 6.949e+05 (0.75x) | 14.79 (0.65x) | 1.702 (0.45x) | 1115 (0.85x) | 1.00 |
| + lean form | 6.949e+05 (0.75x) | 0.012 (0.71x) | 6.949e+05 (0.75x) | 17.39 (0.76x) | 1.926 (0.51x) | 1120 (0.85x) | 1.00 |
| P3 set (+ sel batched, dyn lean skip0), plain likelihood | 3.435e+05 (0.37x) | 0.01 (0.59x) | 3.435e+05 (0.37x) | 14.16 (0.62x) | 1.73 (0.46x) | 781.3 (0.59x) | 1.08 |
| P3 set + lean form | 3.435e+05 (0.37x) | 0.011 (0.65x) | 3.435e+05 (0.37x) | 14.18 (0.62x) | 1.801 (0.48x) | 792.3 (0.60x) | 1.07 |


## Option 2: Dirichlet lean form

opal adds `addtocomp` to the proportions and renormalises in `prep_*_data()`, so no cell of a Dirichlet observation is zero: nothing to skip, and `log x` is data. The lean form uses `sum_b alpha = n tau` (pred sums to one; rounding only) so `lgamma(sum alpha)` is one lgamma of an AD scalar per observation. It is exact (3.4e-16). It is the one form with a real gain on the tape: joint tape 0.88x alone, P3 set + lean 0.54x of options off (P3 alone 0.66x), joint gradient 0.78x, inner Hessian 0.72x, memory 0.68x. Remaining cost is `lgamma(alpha)` over every cell (1114 observations x all bins).

**io-yft, Dirichlet (lf_switch 2): option 2** (measured; ratio to the first row; load at end of run in last column)

| row | tape lines (joint) | joint gradient s | tape lines (Laplace) | Laplace gradient s | inner Hessian s (steady) | peak MB | load |
|---|---|---|---|---|---|---|---|
| options off | 1.039e+06 (1.00x) | 0.018 (1.00x) | 1.041e+06 (1.00x) | 33.2 (1.00x) | 5.35 (1.00x) | 1523 (1.00x) | 1.00 |
| prerequisites (fixed, zero_cells) | 1.039e+06 (1.00x) | 0.017 (0.94x) | 1.039e+06 (1.00x) | 36.63 (1.10x) | 5.31 (0.99x) | 1578 (1.04x) | 1.05 |
| + lean form | 9.115e+05 (0.88x) | 0.017 (0.94x) | 9.115e+05 (0.88x) | 33.65 (1.01x) | 5.116 (0.96x) | 1297 (0.85x) | 1.74 |
| P3 set (+ sel batched, dyn lean skip0), plain likelihood | 6.874e+05 (0.66x) | 0.016 (0.89x) | 6.874e+05 (0.66x) | 28.39 (0.86x) | 4.962 (0.93x) | 1139 (0.75x) | 1.11 |
| P3 set + lean form | 5.601e+05 (0.54x) | 0.014 (0.78x) | 5.601e+05 (0.54x) | 26.99 (0.81x) | 3.856 (0.72x) | 1031 (0.68x) | 1.00 |


## P3 reference: multinomial (io-yft), for the combined comparison

**io-yft, multinomial (lf_switch 1): option (P3 reference)** (measured; ratio to the first row; load at end of run in last column)

| row | tape lines (joint) | joint gradient s | tape lines (Laplace) | Laplace gradient s | inner Hessian s (steady) | peak MB | load |
|---|---|---|---|---|---|---|---|
| options off | 9.545e+05 (1.00x) | 0.011 (1.00x) | 9.563e+05 (1.00x) | 17.43 (1.00x) | 3.247 (1.00x) | 1431 (1.00x) | 1.00 |
| prerequisites (fixed, zero_cells) | 8.23e+05 (0.86x) | 0.013 (1.18x) | 8.231e+05 (0.86x) | 14.21 (0.81x) | 1.897 (0.58x) | 1233 (0.86x) | 1.00 |
| + lean form | 6.984e+05 (0.73x) | 0.009 (0.82x) | 6.985e+05 (0.73x) | 17.38 (1.00x) | 1.431 (0.44x) | 1127 (0.79x) | 1.00 |
| P3 set (+ sel batched, dyn lean skip0), plain likelihood | 4.716e+05 (0.49x) | 0.01 (0.91x) | 4.716e+05 (0.49x) | 14.52 (0.83x) | 1.504 (0.46x) | 929.6 (0.65x) | 1.19 |
| P3 set + lean form | 3.47e+05 (0.36x) | 0.007 (0.64x) | 3.47e+05 (0.36x) | 7.406 (0.42x) | 0.7175 (0.22x) | 794.5 (0.56x) | 1.06 |


## Option 3: estimated length-at-age key (growth free)

The lean form keeps everything (exact incl. the growth-parameter gradient): `M = R pla` is one product of the constant rebinning matrix and the AD key on the tape (nb x n_len x n_age), then the same `pm = c M' + eps`. What it does not keep is P3's constant-key shortcut `M = R pla` in R before taping. Measured: multinomial joint tape 0.86x (prerequisites) → 0.82x (lean), i.e. a further 4.6 %; DM no change; WCPO 0.78x → 0.76x tape but the inner Hessian steady 10.1 → 6.1 s and peak memory 3131 → 2344 MB (single runs; a larger effect than the tape lines explain, probably because the batched product keeps the Hessian pattern smaller; not repeated). `sel = "batched"` stays off when growth is free (P3's hoisting needs a constant `pla`; `fixed` does not constant-fold the key then).

**Option 3, io-yft, growth free, multinomial** (measured; ratio to the first row; load at end of run in last column)

| row | tape lines (joint) | joint gradient s | tape lines (Laplace) | Laplace gradient s | inner Hessian s (steady) | peak MB | load |
|---|---|---|---|---|---|---|---|
| options off | 9.673e+05 (1.00x) | 0.012 (1.00x) | 9.675e+05 (1.00x) | 11.54 (1.00x) | 2.195 (1.00x) | 1527 (1.00x) | 1.00 |
| prerequisites | 8.359e+05 (0.86x) | 0.01 (0.83x) | 8.358e+05 (0.86x) | 9.96 (0.86x) | 2.422 (1.10x) | 1288 (0.84x) | 1.07 |
| + lean form (key on the tape) | 7.971e+05 (0.82x) | 0.012 (1.00x) | 8.123e+05 (0.84x) | 9.591 (0.83x) | 1.992 (0.91x) | 1172 (0.77x) | 1.08 |

**Option 3, io-yft, growth free, DM** (measured; ratio to the first row; load at end of run in last column)

| row | tape lines (joint) | joint gradient s | tape lines (Laplace) | Laplace gradient s | inner Hessian s (steady) | peak MB | load |
|---|---|---|---|---|---|---|---|
| options off | 9.39e+05 (1.00x) | 0.021 (1.00x) | 9.392e+05 (1.00x) | 24.15 (1.00x) | 2.828 (1.00x) | 1328 (1.00x) | 1.03 |
| prerequisites | 7.077e+05 (0.75x) | 0.012 (0.57x) | 7.077e+05 (0.75x) | 14.29 (0.59x) | 1.714 (0.61x) | 1124 (0.85x) | 1.22 |
| + lean form (key on the tape) | 7.088e+05 (0.75x) | 0.01 (0.48x) | 7.241e+05 (0.77x) | 18.76 (0.78x) | 2.483 (0.88x) | 1113 (0.84x) | 1.02 |

**WCPO (length and weight compositions, multinomial): P3 and C** (measured; ratio to the first row; load at end of run in last column)

| row | tape lines (joint) | joint gradient s | tape lines (Laplace) | Laplace gradient s | inner Hessian s (steady) | peak MB | load |
|---|---|---|---|---|---|---|---|
| options off | 3.704e+06 (1.00x) | 0.043 (1.00x) | 3.704e+06 (1.00x) | 107.3 (1.00x) | 12.97 (1.00x) | 3906 (1.00x) | 1.00 |
| prerequisites | 2.864e+06 (0.77x) | 0.034 (0.79x) | 2.864e+06 (0.77x) | 71.33 (0.66x) | 9.894 (0.76x) | 2991 (0.77x) | 1.00 |
| + lean | 2.16e+06 (0.58x) | 0.031 (0.72x) | 2.16e+06 (0.58x) | 51.38 (0.48x) | 6.542 (0.50x) | 1971 (0.50x) | 1.00 |
| P3 set + lean | 1.603e+06 (0.43x) | 0.027 (0.63x) | 1.603e+06 (0.43x) | 41.58 (0.39x) | 4.143 (0.32x) | 1539 (0.39x) | 1.09 |

**Option 3, WCPO, growth free** (measured; ratio to the first row; load at end of run in last column)

| row | tape lines (joint) | joint gradient s | tape lines (Laplace) | Laplace gradient s | inner Hessian s (steady) | peak MB | load |
|---|---|---|---|---|---|---|---|
| options off | 3.753e+06 (1.00x) | 0.047 (1.00x) | 3.754e+06 (1.00x) | 106.4 (1.00x) | 12.48 (1.00x) | 3986 (1.00x) | 1.00 |
| prerequisites | 2.914e+06 (0.78x) | 0.032 (0.68x) | 2.914e+06 (0.78x) | 81.94 (0.77x) | 10.09 (0.81x) | 3131 (0.79x) | 1.00 |
| + lean (key on the tape) | 2.87e+06 (0.76x) | 0.041 (0.87x) | 2.87e+06 (0.76x) | 66.06 (0.62x) | 6.086 (0.49x) | 2344 (0.59x) | 1.00 |


## Option 4: vectorised update with per-step selectivity

Dev has no parameter-driven per-step selectivity; its only time-varying form is a 3-D **data** array `sel_fa_external`. Two findings for D:

1. **Guard, not a limit.** The walk's selectivity hook (slot 6) and the lean catch already handle a per-step selectivity: with `ctx$sel_time_invariant = FALSE` the catch rebuilds `sel x weight` and its transpose each step (two small ops), so P3's time-invariance assumption is removed by guard, exactly. My hook adds one elementwise product for the whole array on first use. Test input `data$sel_mult_fya` (a data multiplier on the AD selectivity); exact (3.5e-16 io-yft DM, 1.4e-12 WCPO) against the plain walk.
2. **Hazard in the base:** `ctx$taping` is derived from `inherits(sel_fya, "advector")`. With a 3-D *data* `sel_fa_external` the selectivity is not AD, so `taping` is FALSE and the lean walk silently falls back to the plain walk (correct, but no tape diet). D should derive `taping` from a parameter-dependent quantity (e.g. `B0`); that line is in `.opal_proto_ctx()` (K's region), so I did not change it.

Gain measured on io-yft DM with per-step selectivity: lean (P3 set + lean forms) vs the plain walk: tape 0.56x, joint gradient 0.92x, Laplace gradient 0.62x, inner Hessian 0.55x, memory 0.68x. (WCPO: exactness only; cost rows not run for time.) Composition with A's random states: **not run**; by reading `tmp-engine-proto-a`'s state hook (reads only the previous step's `N_pred_a` and parameters) the per-step selectivity enters through `sel_fa` in the catch module, not through the state, so the Markov structure is untouched; a numerical check is for D.

**Option 4 (measured; ratio to the first row; load at end of run in last column)

| row | tape lines (joint) | joint gradient s | tape lines (Laplace) | Laplace gradient s | inner Hessian s (steady) | peak MB | load |
|---|---|---|---|---|---|---|---|
| walk (plain), per-step selectivity | 8.008e+05 (1.00x) | 0.012 (1.00x) | 8.008e+05 (1.00x) | 20.71 (1.00x) | 2.545 (1.00x) | 1209 (1.00x) | 1.04 |
| P3 set + lean form, per-step | 4.448e+05 (0.56x) | 0.011 (0.92x) | 4.448e+05 (0.56x) | 12.74 (0.62x) | 1.407 (0.55x) | 817.8 (0.68x) | 1.09 |


## Option 5: per-step tape reuse (`RTMB::MakeTape(step)$atomic()` called each step), measured once

Standalone model at io-yft size (256 steps, 28 ages, io-yft catch scaled; Pope harvest, Beverton-Holt recruitment with 256 random deviations, lognormal index on spawning biomass; `c/option5-tape-reuse.R`). `plain` = the update written as one vector expression per step (the base walk's form); `tape` = the same update as a tape called through `$atomic()` each step. Objective equal (-62.2021881019 both). Measured (load ~1.0):

| form | tape lines | build s | Laplace fn s | Laplace gradient s | inner Hessian s (steady) | nnz(H) |
|---|---|---|---|---|---|---|
| plain vector step | 83,890 | 0.22 | 0.235 | 0.427 | 0.128 | 32,641 |
| MakeTape atomic per step | 32,606 (0.39x) | 0.05 | 0.494 (2.1x) | 0.943 (2.2x) | 0.240 (1.9x) | 32,641 |

Tape reuse cuts tape lines and build time to 0.39x / 0.23x, but gradient and inner Hessian get about 2x **slower** (each call replays the inner tape and its derivative tapes; nesting costs more than the lines saved). A third form, ageing as a shift-matrix product, was killed by the memory limit and is not reported. Verdict: not worth it for the Laplace path; its only use is a small tape for a very large state vector with cheap derivatives. Single run, standalone (not integrated in opal).

## Combined (do the gains add up?)

**P3 + C options vs options off (measured; ratios to options off):**

| model | tape lines | joint gradient | Laplace gradient | inner Hessian (steady) | peak memory |
|---|---|---|---|---|---|
| io-yft multinomial (fixed growth) | 0.36x | 0.64x | 0.42x | 0.22x | 0.56x |
| io-yft Dirichlet | 0.54x | 0.78x | 0.81x | 0.72x | 0.68x |
| io-yft DM (fixed growth) | 0.37x | 0.65x | 0.62x | 0.48x | 0.60x |
| io-yft DM, growth free (estimated key) | 0.41x | 0.43x | 0.51x | 0.47x | 0.62x |
| WCPO (fixed growth) | 0.43x | 0.63x | 0.39x | 0.32x | 0.39x |
| io-yft DM, per-step selectivity (vs plain walk) | 0.56x | 0.92x | 0.62x | 0.55x | 0.68x |

Additivity: yes for multinomial and Dirichlet (P3's dynamics/selectivity gains and the lean likelihood multiply: Dirichlet 0.66x → 0.54x, multinomial 0.49x → 0.36x); no for DM (the lean form adds nothing, P3 alone is 0.37x). Growth free costs little: tape 0.41x vs 0.37x fixed.

## What D must know (assumptions and guards)

* Lean forms are tape-only (AD catch at age) and estimation-only: `purpose = "full"` turns `lik = lean` and `zero_cells` off in the record, so OSA and simulation are dev's. DM needs `zero_cells = TRUE` (else dev code, exact anyway); Dirichlet needs neither; multinomial as K's.
* The slot-13 input `cc` gains `X_prop` (edit in `R/likelihoods.R`, two lines per function): merge with A and B is a union, no overlap.
* DM lean must check the counts sum to `n_int` (it does, with dev's message).
* Per-step selectivity relies on `ctx$sel_time_invariant = FALSE` before the catch module; B's lean catch must keep rebuilding `sel x weight` when it is FALSE (a regression there silently reuses step-one selectivity; the walk-vs-lean test catches it).
* `ctx$taping` hazard above (data-only per-step selectivity silently disables the lean walk).
* Not done: cost rows for per-step selectivity on WCPO, a repeat of single-run timings, the check with A's random state, the shift-matrix variant in option 5. Everything not in a table above was not measured.
