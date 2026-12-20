# B: catch module and harvest cap in opal (phase 3)

Worker B, 2026-12-20. R 4.6.2, one 4-core container. Fork branch `tmp-engine-proto-b` (from `tmp-engine-proto` d2306d9; commits B1-B4, last d9e9bfe). Sandbox: `orchestration/opal-engine-study/phase3/b/` (scripts `01`-`11`, `output/`). All numbers **measured (m)** unless marked **estimated (e)**. Load average is in the tables where timing matters; it was 1.0 for the joint tape rows, 1.0-1.2 for the Laplace cost rows, and 2-3 while the three fits and the shifted-catch runs shared the machine (those times are not comparable between rows).

## Result

**Recommendation for stage 1b: `pope_cap_scalar`** (a cap on F, one scalar per step). Tape +0.5 % (WCPO), +1.8 % (opakapaka), +2.6 % (io-yft) over the same lean dynamics without a cap (m); objective bit-identical when slack (m: `identical()` on the objective, three models, walk and lean; gradient identical or within 3e-15 relative); finite objective and gradient, maximum harvest rate 0.9993 and no negative number when the catch is infeasible (m). The per-age forms (`pope_cap_full`, `_softmin`, `_survivors`) are exact too but cost more (+3 to +57 % tape); `baranov_solve` costs 2.4x the tape of lean Pope (io-yft, 4 steps) and is a different catch equation.

Caveat that matters: the scalar cap bounds the *largest* per-age rate, so where it binds it also scales ages whose own rate is below the bound. It is a cap on F, not the per-age cap of the issue's design choice 1. The penalty scale under infeasible catch is a separate design item for all forms (below).

Dev's Pope line is reproduced: opakapaka `log_B0` lowered by 1, 1.5, 3 gives NaN with maximum rate 3.97 / 1.80 / 19.9 and 360 / 864 / 1373 negative numbers (m, same as the issue). Every cap form makes these finite.

## What was built (fork `tmp-engine-proto-b`)

All behind `opal.proto.catch` (slot 9), default `"pope"` = dev. Options off: `IDENTITY PASS` (objective and gradient `identical()` to dev b69f483b on opakapaka, `io_yft_data`, `opal_baseline`) after the last code commit (m, `k/output/identity-b-final-off.csv`).

| value | what it does | lines |
|---|---|---|
| `pope_cap_full` | B's earlier fix on the Pope step: `excess = eps*log(1 + exp(log(1+1) - (1-h)/eps))` per age, fishery rates scaled by `1 - excess/h`, survivors `(1-h)+excess` (>= 7e-4) | helper `.opal_proto_cap()` |
| `pope_cap_survivors` | the same excess, applied to the survivors only; predicted catch stays uncapped | same helper |
| `pope_cap_softmin` | `h_eff = softmin(h, c)`, `c = 1 - 1e-3`, sharpness `k = 1e-3` (transition about 40 k = 0.04 wide); catch scaled like `full` | same helper |
| `pope_cap_scalar` (new, the cheaper cap of the issue's design choice 3) | `hbar = sum_f F_f max_a sel_fa`; all `F_f` times `1 - excess(hbar)/hbar`; penalty stays on the uncapped `sum F` | `.opal_proto_cap_scalar()` |
| `baranov_solve` | catch-conditioned Baranov: F per fishery from observed catch, fixed Newton steps (option `opal.proto.baranov_steps`, default 4; read at run time, not stamped), start at Pope's F, smooth cap `F <= 8` (k = 0.05), penalty `sum(excess^2)/0.001` | `R/proto-catch-baranov.R` |

Lines (git diff d2306d9..HEAD): `R/proto-catch.R` +74 -5 (about half comments), `R/proto-catch-baranov.R` +81 (new; 35 lines of maths comments), `tests/testthat/test-proto-catch.R` +57. Nothing else touched (contract: only B's files). Plain and lean variants both take the cap (lean: only `catch_fa` rows for `need_fy`).

**Does it still read like the model?** Yes for the caps: each Pope variant gained 5-8 lines at one place (`cap <- .opal_proto_cap(...)`; `if (!is.null(cap)) ...`), the plain Pope form is unchanged beside it, and each excess is written once with its maths in the comment. Example, the scalar cap in the lean step: `sc <- .opal_proto_cap_scalar(ctx, F_f, sel_fa); if (!is.null(sc)) F_f <- F_f * sc` followed by the unchanged `hrate_a <- t(sel) %*% F_f`. Baranov reads like the textbook (Z, g(Z), Newton on F) but it is 80 lines, a per-step vector Newton, and its own catch equation; it does not read like a patch.

## 1. Exact when slack (objective and gradient against the same options with `catch = pope`)

(m, `01-exact.R`, `output/exact-*.csv`; lean = `dyn=lean lik=lean zero_cells=TRUE sel=batched`.) Fitted-parameter evaluation on the bundled models (these are at their stored/default optimum parameters: largest harvest rate 0.04 on opakapaka).

| form | opakapaka | io-yft | WCPO |
|---|---|---|---|
| all four, walk | objective identical, gradient identical | identical, identical | objective identical, gradient <= 3.1e-15 relative |
| all four, lean | identical, identical | identical, identical | identical, identical (`survivors` 4.8e-17) |

The cap is the identity in double precision while `1 - h` exceeds about 0.04 (excess/h < 1e-16). Against dev itself the walk and lean forms differ by K's measured 3e-12 (lean forms; K's table), not by the cap. Stored fits: not rerun here; B's earlier test (25 fits, difference exactly 0) used the same excess; the lean-fits below match the baseline to the printed digits.

## 2. Tape and gradient cost

(m, `02-cost-batch.sh`, `output/cost-b-all.csv`; `K_LAPLACE=0`, load 0.9-1.0. "vs pope" = against the same dynamics with `catch = pope`.) Tape lines are exact; gradient times of 1-2 ms (opakapaka) are quantised and not meaningful.

| model | dynamics | pope tape | full | softmin | survivors | **scalar** |
|---|---|---|---|---|---|---|
| opakapaka | lean | 57,474 | +57.4 % | +51.7 % | +34.0 % | **+1.8 %** |
| io-yft | lean | 496,756 | +18.7 % | +17.2 % | +8.6 % | **+2.6 %** |
| WCPO | lean | 2,405,649 | +6.5 % | +6.0 % | +2.7 % | **+0.5 %** |
| opakapaka | walk (plain) | 75,401 | +48.1 % | +43.8 % | +25.9 % | +9.8 % |
| io-yft | walk | 954,475 | +26.6 % | +25.9 % | +4.5 % | +11.7 % |
| WCPO | walk | 3,703,938 | +8.6 % | +8.3 % | +1.7 % | +3.5 % |

Against options off (dev loop, 75,401 / 954,475 / 3,703,938): lean + scalar cap is -22 % / -47 % / -35 % (m), so the cap fits easily inside K's tape diet. In the plain walk (the reporting path) the scalar cap also scales the `[n_fishery, n_age]` rate array (+10-12 % on the small models); under `dyn = "lean"` that array does not exist. The earlier fix's numbers (+49 / +28 / +9.6 %) are reproduced by `pope_cap_full` in the walk (+48 / +27 / +9).

Joint gradient time (median of 5, load about 1): io-yft lean 10.0 ms pope, 10.0 ms scalar, 9.0 ms survivors, 11.0 ms softmin and full; WCPO lean 31 ms pope, 33 ms scalar, 34 ms survivors, 33 softmin, 35 ms full (m; resolution 1 ms, +-10 %).

Laplace (deviations random, sigma_R free, compression on; `05-cost-laplace.sh`; single runs, load 1.0-1.2, so +-10 % noise):

| model | form | joint tape | Laplace objective | objective call s | gradient s | inner Hessian s |
|---|---|---|---|---|---|---|
| io-yft | off (dev loop) | 954,475 | 14866.538970 | 13.6 | 18.1 | 3.38 |
| io-yft | lean pope | 496,756 | 14866.538970 | 5.2 | 10.2 | 1.32 |
| io-yft | lean + scalar | 509,845 | 14866.538970 | 5.9 | 11.2 | 1.33 |
| io-yft | lean + survivors | 539,597 | 14866.538970 | 6.1 | 12.5 | 1.52 |
| io-yft | lean + softmin | 582,354 | 14866.538970 | 7.0 | 13.7 | 2.15 |
| io-yft | lean + full | 589,527 | 14866.538970 | 10.3 | 16.5 | 2.40 |
| io-yft | lean + baranov (4 steps) | 1,165,493 | 14864.011749 | 32.0 | 36.8 | 8.34 |
| WCPO | lean pope | 2,405,649 | 4029.144263 | 32.6 | 64.0 | 7.60 |
| WCPO | lean + scalar | 2,417,209 | 4029.144263 | 34.5 | 64.8 | 8.45 |

Laplace gradient against lean pope (io-yft): scalar +10 %, survivors +23 %, softmin +34 %, full +61 %, Baranov x3.6; WCPO scalar +1 % (m, noisy). All cap forms return the Laplace objective of lean pope to every printed digit. The scalar run's +10 % on io-yft is above its tape change (+2.6 %) and was taken at load up to 1.24; I did not repeat it (time box), so read it as "within noise of a few percent". Peak memory (build, objective, 2 gradients; `09-memory.R`, `output/09-memory.csv`; the `peak_mb` column of `cost.csv` includes the tape print and is not used): io-yft lean 501 MB pope, 487 scalar, 497 survivors, 498 softmin, 507 full, 582 baranov; WCPO lean 717, 717, 724, 708, 727, baranov 831 (m).

## 3. Gradient smoothness (opakapaka, along `log_B0 + d`, `03-smooth-infeasible.R`)

(m; plain walk; central finite difference with h = 1e-5 on `log_B0`; grid d = 0 to -3 by 0.25 and -0.6 to -1.2 by 0.05.)
* Slack region (d >= -0.8, largest rate 0.40): all five Pope variants equal dev to the printed digits.
* Where finite and the objective is below 1e10, the analytic gradient matches the finite difference to 3.5e-6 relative (the same figure as dev, so the finite difference's own error) for all forms; Baranov 3.4e-8.
* No kink and no jump in the objective's order of magnitude between grid points except one: the cap switches on between d = -0.8 (objective 7.8e4, rate 0.40) and d = -0.85 (2e20 for full / survivors / softmin; 4e10 for scalar). That is not a kink of the cap, it is the penalty (next section): once the cap binds in a year the stock is held at the survivor floor, every later year's catch is then demanded from a stock of about 1e-3 of what it was, `F = C/N` explodes and `posfun`'s `(sum F - 1)^2/eps` grows with it.
* Slopes: gradient finite everywhere; the tests (`test-proto-catch.R`) check gradient against finite differences at d = -0.9 for all four forms.

## 4. Infeasible catch

Opakapaka, `log_B0` lowered by d (m, plain walk):

| d | dev | full | survivors | softmin | scalar | baranov (4 steps) |
|---|---|---|---|---|---|---|
| -1 | NaN; max rate 3.97; 360 negative | 4.8e20; 0.99931; 0 neg; min number 5e-120 | 4.8e20; 0.99931; 0 | 4.8e20; 0.99900; 0 | 2.5e13; 0.99931; 0 | 1.1e32; 0.9916; 0 |
| -1.5 | NaN; 1.80; 864 | 9.4e20; 0.99931; 0 | 9.4e20; 0.99931; 0 | 9.3e20; 0.99900; 0 | 1.7e17; 0.99931; 0 | 2.6e32; 0.9916; 0 |
| -3 | NaN; 19.9; 1373 | 1.5e21; 0.99931; 0 | 1.5e21; 0.99931; 0 | 1.5e21; 0.99900; 0 | 9.2e19; 0.99931; 0 | 6.8e32; 0.9916; 0 |

(objective; largest harvest rate; negative numbers at age.) Baranov's lowest d with a feasible catch is higher: at d = -0.75 its objective is already 9e30 (the Pope catch at d = -0.8 takes a rate of 0.4 from a stock at 2e-6 of its start; Baranov's concurrent natural mortality makes that catch infeasible a step earlier); its numbers underflow to 0 at d <= -0.8 (min number 9e-204 at -0.8, 5e-272 at -1).

io-yft, Laplace optimum of the baseline lean fit (`theta*`; B0 3.686e6), recruitment deviations 0 (`06b-infeasible-ioyft-shift-joint.csv`; `06-infeasible-ioyft.csv`):
* At `theta*` itself with deviations 0 the catch is feasible for the bundled io-yft model (largest rate 0.092, objective 18946.71 identical for all forms and dev, Laplace from the deviation-0 start 14393.15 for all forms). The issue's #350 case (rate 6.66) is the study's io-yft set-up, whose optimum file is not on any sandbox branch; I could not reproduce it exactly, so I lowered `log_B0` by d at `theta*`.
* d = -0.3: all forms equal dev (19591.64, rate 0.154).
* d = -0.6 / -0.9 / -1.2: dev NaN (rate 2.91 / 3.95 / 2.91; 105 / 574 / 835 negative numbers; 309 non-finite gradient entries). Caps: finite objective, finite gradient, rate 0.9993, no negatives. Penalty at d = -0.6: full 1.7e23, survivors 1.7e23, softmin 1.5e23, scalar 1.4e7, baranov 7.6e35; at -0.9: 4.6e24, 4.6e24, 4.6e24, 3.0e24, 1.4e36.
* Laplace objective from the deviation-0 inner start at d = -0.9: dev NaN (44 s); scalar finite, 14794.27, 321 s (load 1); survivors: no result, the run was stopped at its 600 s limit (scalar needed 321 s). The inner solve is the slow part (about 5 min against 1-1.5 min for a feasible start).

**Finite yes; "sensible" only partly.** The objective is finite and the gradient finite and informative (it points to larger B0), but the penalty is 1e13-1e24 on opakapaka and 1e7-1e24 on io-yft because the posfun argument is `sum F` of the *uncapped* demand and the capped stock shrinks by about 7e-4 each binding step. For the 1b design: either keep the penalty on `sum F` and bound F (Baranov does with its F cap, but its excess then explodes through the Newton step on a vanishing stock), or compress the penalty (e.g. on `log1p` of the demand). Not implemented; this is the main open design question for the cap.

## 5. Fits (io-yft, `k/fit.R`, lean options, `07-fits.sh`; load 2-3 while three ran at once, so the times are not a cost comparison)

| catch | penalised objective (iterations) | Laplace objective (iterations) | Laplace time | final max gradient | pdHess | B0 | final depletion |
|---|---|---|---|---|---|---|---|
| pope | 14406.58 (247) | 14393.15 (85) | 1088 s | 5.5e-3 | TRUE | 3,685,922 | 0.3263 |
| pope_cap_scalar | 14406.58 (247) | 14393.15 (85) | 1315 s | 5.5e-3 | TRUE | 3,685,922 | 0.3263 |
| pope_cap_survivors | 14406.58 (247) | 14393.15 (84) | 1644 s | 5.6e-3 | TRUE | 3,685,922 | 0.3263 |

The caps do not change the fit (objective to the printed digits, same optimum). The Laplace stage stopped at max gradient 5.5e-3, above the harness's 1e-3 "converged" threshold, for all three (the harness's `converged` is FALSE for all; pdHess TRUE); the baseline shows the same, so it is the driver, not the cap. The attach from deviations at 0 (the #350 start): Laplace from rdev = 0 at `theta*` gives 14393.15 for dev, pope and every cap form (63-95 s, load 3, `06-infeasible-ioyft.csv`; baranov 14393.95, 150 s). A penalised fit with `baranov_solve` (4 steps): objective 14405.12, 266 iterations, B0 4.38e6, depletion 0.3283 (`11-baranov-pen-fit.R`); it is a different model (catch equation), so B0 moves by 19 %. No Laplace fit with Baranov (cost x3.6, time box).

## 6. `baranov_solve`: Newton steps and cost

(m, `04-baranov-steps.R`; relative catch residual `|Chat - C|/C` over cells with catch, K Newton steps from Pope's F; K = 0 is Pope's F in the Baranov equation.)

| K | opakapaka max (median) | io-yft max (median) | tape opakapaka | tape io-yft | joint gradient io-yft |
|---|---|---|---|---|---|
| 0 | 8.2e-2 (7.3e-2) | 1.1e-1 (8.0e-2) | 75,412 | 672,974 | 6 ms |
| 1 | 1.1e-3 | 5.6e-3 | 117,849 | 822,377 | 10 ms |
| 2 | 1.0e-5 | 2.1e-4 | 160,674 | 981,556 | 11 ms |
| 3 | 1.2e-7 | 7.8e-6 | 203,423 | 1,139,261 | 16 ms |
| 4 | **1.2e-9** | 2.9e-7 (1.2e-10) | 246,173 | 1,296,946 | 20 ms |
| 6 | 1.3e-13 | **4.0e-10** (4.1e-15) | 331,674 | 1,612,350 | 26 ms |

Steps for a maximum residual below 1e-8: 4 on opakapaka, 6 on io-yft, about 8 on WCPO (the median is below 1e-8 from K = 3 on opakapaka and io-yft, K = 4 on WCPO). Convergence is quadratic where the stock is not near exhaustion. Each step adds about 160k tape lines on io-yft (plain walk; 40k on opakapaka) and about 6 ms of joint gradient. WCPO (`04-baranov-steps-wcpo.csv`, load 0.8-1.0): maximum residual 3.0e-3 / 1.8e-5 / 1.1e-7 at K = 2 / 4 / 6 (median 3.5e-5 / 1.9e-8 / 1.2e-11; 99th percentile 1.3e-3 / 5.9e-6 / 2.7e-8), so 1e-8 for the maximum needs about 8 steps on WCPO (e: extrapolated, not run) and 6 for the 99th percentile to be within 3e-8; plain-walk tape 3,699,682 / 4,068,773 / 4,438,815 lines against 3,703,938 for dev (+10 % at 4 steps, +20 % at 6; on WCPO the per-step Pope walk is already heavy), joint gradient 37 / 41 / 52 ms against 45 ms for dev. The Newton uses the diagonal of the Jacobian (other fisheries' F enter through Z and are dropped), which is why io-yft needs more steps than a single fishery would; a full Jacobian solve was not tried (no solve on the tape without a data-dependent size; the fishery count is 15 on WCPO, 3 on opakapaka). Lean + 4 steps: tape 1,165,493 on io-yft (+135 % over lean pope, +22 % over dev), Laplace gradient 36.8 s against 10.2 s.

## 7. Under A's random state (`tmp-engine-proto-a` d3785eb merged with `-b`, `08-state-space.R`)

A's branch only touches `R/proto-state.R`, so the merge is mechanical (local branch `tmp-b-with-a`, not pushed). Opakapaka, `state = "random"` (3,344 random effects):
* The Laplace objective of A's state on opakapaka is NaN at the start with `catch = pope` and a Hessian structure build fails with `bad_alloc` (5.7 GB) in this container; the process was killed twice. So the recommended cap was not tested through the inner solve. (A's own results, not yet on the sandbox, may use another set-up.)
* Joint level, the states as free parameters (what an inner solve evaluates): cap forms equal pope to 1e-19 relative in objective and 0 in gradient while slack (all shifts of `logN` down to -3, the largest rate 0.81). With every `logN` shifted by -4 / -5 / -7 (a trial state that cannot supply the catch): **pope gives Inf and 1456 / 3305 / 3305 non-finite gradient entries; every cap form gives a finite objective and a finite gradient** (full 5.2e6 / 8.8e6 / 6.4e7; scalar 4.5e6 / 7.3e6 / 6.2e7; rate 0.9993). So under a random state the cap is needed by the inner solve, not only by MCMC. `output/08-state-space-joint-opaka.csv`.
* The cap acts inside one step, reading only that step's numbers: Markov (contract invariant 4) holds. The extra tape per step is the same as in the deterministic walk, so the Hessian sparsity is unchanged (not measured: inner Hessian not built).

## Ranked recommendation

1. **`pope_cap_scalar`**, with the penalty question resolved at the same time. Tape +0.5 to +2.6 % lean, bit-identical when slack, finite when infeasible. Needs care: (a) it caps the largest per-age rate, not each age; (b) a 3-D (time-varying) selectivity makes `max_a sel` a per-step cost of `n_fishery * n_age` operations (**e**; not measured); (c) the plain walk, which keeps `[n_fishery, n_age]` arrays for reporting, pays +3.5 to +12 %, so report `hrate` from the vector form there; (d) `purpose = "full"`: exact against pope with the lean options plus `purpose=full` (objective identical, gradient <= 1.5e-15, scalar and full; m, `output/exact-*-full-purpose.csv`); the cap is the same function in every build, so OSA and simulation see the same cap.
2. `pope_cap_survivors` where a per-age cap is required: +2.7 % (WCPO), +8.6 % (io-yft lean), +34 % (opakapaka lean, small model, many ages per fishery); the predicted catch at age is not capped, so it can exceed the numbers when binding.
3. `pope_cap_softmin` / `pope_cap_full`: the consistent per-age cap; +6 to +19 % (WCPO, io-yft lean); over the 5 % target on every model; use only if consistency of the capped catch matters more than tape.
4. `baranov_solve`: not a cap but a catch equation. Four to six steps for 1e-8; x2.3 tape of lean pope on io-yft and x3.6 Laplace gradient time; survivors never negative; `exp(-Z)` underflows to 0 when the catch is hugely infeasible. Decide it with the catch-equation choice (issue draft 04), not as a cap; if chosen, the cap is its F bound.

Combinations needing care: `dyn = "loop"` is forced to the walk by any non-Pope value (contract); random state (A) works at joint level, inner solve on opakapaka not testable here; per-step selectivity (C, slot 6) with the scalar cap (see (b)); `opal.proto.baranov_steps` is read at run time and not stamped, so a runtime built under one value reports under another unless the option is held (the test sets it for `report()`).

## Not done / limits

* Baranov Laplace fit, WCPO Laplace fit with the recommended cap (D's), stored-fit objective test (25 fits; the slack identity is the same function as B's earlier test), repeat of the io-yft Laplace gradient pair (scalar +10 % is within the noise I could not remove), the survivors Laplace run from deviations 0 on the shifted infeasible case (stopped at 600 s), Laplace under A's state.
* The penalty on `sum F` of the uncapped demand is unchanged in every form; its scale (1e7-1e36 when infeasible) is a design item, not solved here.
* Option `opal.proto.baranov_steps` is outside the stamped record (K's file); `B_dbg`-style runtime options are not used.
