# Phase 3 D: integration and compatibility matrix in opal

Worker D, 2026-12-20. R 4.6.2, RTMB 2.0, TMB 1.9.25; one 4-core container. All numbers **measured (m)** unless marked **estimated (e)**. Tape lines are exact counts; timings are single runs with the load average recorded beside them (several jobs shared the machine during the matrix and the fits: load 2-6; times are not comparable between rows unless the load is). Scripts and raw output: `d/` (`cell.R`, `run-matrix.sh`, `run-wcpo.sh`, `run-rmap.sh`, `analyze.R`, `table.R`, `cap-test.R`, `baranov-ops.R`, `ops-state-check.R`, `rmap-state.R`, `fixed-sigma-check.R`, `osa-sim.R`, `osa-compare.R`, `fit.R`, `scaling.R`, `mcmc.R`; `output/`).

__SUMMARY__

## Fork branches and SHAs

| branch | SHA | what |
|---|---|---|
| `tmp-engine-proto` (base, K) | d2306d9 | upstream `dev` b69f483b + K's hooks |
| `tmp-engine-proto-a` | 266057f | A1-A3b, state-space states |
| `tmp-engine-proto-b` | d9e9bfe | B1-B4, catch forms and caps |
| `tmp-engine-proto-c` | e100ab6 | C1-C4, lean DM / Dirichlet / estimated key, per-step selectivity |
| `tmp-engine-proto-e` | 664d5cf | E, operator walk `dyn = "ops"` |
| **`tmp-engine-proto-int`** | **b3b4047** | merges 0934be5 (A), 8d90360 (B), 22e07da (C, conflict resolved), df8c03c (E); D1 8bc8af0, D2 b6240bc, D3 0c8fd8a, D4 0409e59, D5 a4d9737, D6 b3b4047 (tests) |

Identity test (all options off, objective and gradient `identical()` to dev b69f483b on opakapaka, `io_yft_data`, `opal_baseline`): **PASS** after the merge (df8c03c) and after each of D2-D5 (`output/identity-d-int-*.csv`). `test-proto-int.R` (D6): 5 expectations pass (opakapaka; `OPAL_PROTO_SLOW=true` for the state-space one). Libraries used by the matrix: b6240bc (D2) for the deterministic cells and the state-space cells other than `ops`, 0409e59 (D4) for the state-space `ops` cells, a4d9737 (D5) for the deviation-map cells; D3-D5 do not touch the code paths of the earlier cells (Baranov, the terminal record, the deviation map under random states), so their results hold at the branch tip.

## Merge conflicts and the combination failures (and how they were resolved)

A conflict is a compatibility finding; each is classified as a **real design conflict** (the two options cannot coexist as designed) or a **patch artefact** (a merge slip, a hook used differently, a missing guard, an option read at the wrong time), with the evidence and the fix.

| # | modules | how it showed | evidence | classification | fix (commit, lines) | after the fix |
|---|---|---|---|---|---|---|
| M1 | A x C | textual merge conflict in `R/proto-lik.R` (slot-13 dispatcher and its globals list) | A edited C's dispatcher (outside the contract) to send the lean multinomial to a row-local twin under `state = random`; C restructured the same `if` for its estimated-key branch | **patch artefact** (two edits of one function; contract said "C only") | union by hand in the merge commit 22e07da: C's structure, A's `state = random` branch inside the constant-key case, both globals lists | identity PASS; all cells exact |
| D1 | A x C | state-space cells with C's lean DM: inner Hessian dense | io-yft prefix T = 32, DM lean: nnz 235,676, bandwidth 914 of 924 random effects; DM plain 38,108 (`output/cells-d1/`) | **patch artefact** with a design lesson: C's `.opal_proto_pm()` multiplies all observations' catch at age by the key in one atomic product (`.opal_matmul`), A's rule "observation products must be row-local under random states" was not in the contract when C wrote it | `.opal_proto_pm()` calls A's `.opal_proto_matmul()` (identical to `.opal_matmul()` unless `state = random`); 8bc8af0, +3/-1 | nnz 38,108 = plain; Laplace objective equal (1357.26); every state-space DM / Dirichlet / key form now row-local |
| D2 | E x K (x B) | `ops` had the plain walk's tape, not the lean walk's | E's own table: ops 954,475 lines = walk; `ctx$lean` is set only for `dyn == "lean"`, so the operator walk called B's plain catch (per-fishery rate and catch arrays it never reads while taping) | **patch artefact** (option read at the wrong place) | `ctx$lean` also for `dyn = "ops"` while taping; b6240bc, +3/-1 in `.opal_proto_ctx()` | ops = lean to the line (io-yft 347,035; WCPO 1,603,223), exact (EXACT PASS, `identity-d-int-D2-ops-allon.csv`: 3.2e-12 WCPO gradient) |
| D3 | E x B (`baranov_solve`) | ops + Baranov: stock crashes | opakapaka N[y2, age 5] 202.86 (ops) against 232.18 (walk), ratio 0.874 = exp(-M); objective 1.7e32 against 67,671 (`output/baranov-ops-pre.csv`) | **real design conflict as designed**: E's removal operator is instantaneous (M only through the survival operator over gaps, catch hook called with S = 1), Baranov is an interval process (F and M together over the step, M taken from `ctx$M_a`). Not a slip in either patch: each is right for its own design | design change, not a guard: a removal takes a `span` (the fraction of the step up to the next event); a continuous removal owns that interval (applies its M) and the walk skips that gap's survival; 0c8fd8a, +19/-4 (E's file 17, B's file 2) | ops + Baranov = walk + Baranov to the printed digits (opakapaka 67670.9822867939 both; io-yft 14906.2747815843 both; `baranov-ops-D3.csv`); D6 test |
| D4 | E x A | ops + random states: objective off by a factor of about 2,700 (io-yft prefix T = 64), Hessian still banded | the last row of `logN_ta` started at log(1e-12): A's set-up reads `number_ysa[n_year + 1, 1, ]` from the deterministic run, which `ops` never wrote (its schedule has no step there); `ops-state-check.R`: start values differ by 39.2 in the last row only | **patch artefact** (missing record). Also a reporting bug of `ops` alone: the deterministic objective does not read that row (cells exact), but reports and projections do | one `record` after the loop; 0409e59, +4 | ops + random = walk + random (objective identical, T = 32); 16 state-space `ops` cells rerun: all exact, nnz unchanged |
| D5 | A x K (deviation map `rdev = matrix`) | random states with a deviation map: free parameters the model no longer uses | `rdev_z` kept free with zero gradient (a flat direction: singular Hessian or a flat inner direction), and the init hook removed the prior of `rdev_y` (n_year terms) while `opal_model()` put the prior on z (r terms) (`rmap-state.R`) | **real overlap of two designs** (both parameterise recruitment variability; under state space the recruits are the random effects) **plus a patch artefact** (bookkeeping on the wrong vector, no guard) | A's set-up also fixes `rdev_z` at 0; the prior removal uses z when the map is on; a4d9737, +8/-1 | year-4 map at the no-map parameters: objective identical, gradient difference 0: the map is inert under random states. A per-year recruitment structure under state space has to be put on the recruit states (1b design item) |
| H1 | K's `fixed` x K's fit harness (sigma_R estimated) | Laplace fits with `fixed = TRUE` and "sigma_R free" kept sigma_R at 0.6 | `fixed` stamps the values of every mapped parameter as constants at build; `k/fit.R` frees `log_sigma_r` for the Laplace stage after stamping: gradient in `log_sigma_r` exactly 0, objective unchanged between sigma_R 0.6 and 0.9 (14920.57 both); re-stamped: gradient 87.0, objective 14920.57 / 15017.13 (`fixed-sigma-check.R`) | **artefact** (option read at the wrong time: build-time constants, map changed after) and a design hazard: anything stamped from the map must be recomputed when the map changes (opal's `opal_update()` path must re-stamp) | `d/fit.R` re-stamps with the Laplace map (records `sigma_r_constant`); harness only, no opal commit | my first io-yft and WCPO "sigma free" runs were in fact sigma_R = 0.6 runs and are labelled so (`fit-*-sigma-stamped*.rds`); B's fits did not use `fixed` (not affected) |

Not reached by the matrix (so not classified): C's hazard of `ctx$taping` with a 3-D *data* selectivity (my per-step selectivity is an AD multiplier, so taping is TRUE); the per-age cap forms and Baranov in the full matrix (Baranov only in the D3 check).

## Compatibility matrix

Cells: io-yft (bundled `io_yft_data`, 256 steps, length compositions) full product of catch (`pope`, `pope_cap_scalar`) x likelihood (multinomial, DM) x form (plain, lean) x selectivity (constant, per step: C's `sel_mult_fya`) x dynamics (`walk`, `lean`, `ops`), deterministic state: 48 cells. State space (`state = random`) on the io-yft prefix T = 64 (the state-space build of the full io-yft needs more than this machine's 15 GB, A): the same 48 cells, plus 8 deterministic contrast cells of the prefix. WCPO (`opal_baseline`, weight and length compositions, multinomial): catch x form x dynamics, constant selectivity: 12 cells. Deviation map: 5 cells with the recommended combination (below). Every cell shares K's tape diet (`fixed`, `sel = batched`, `zero_cells`), recruitment deviations per step unless the cell tests the map, and is built for both purposes (estimation; `purpose = "full"`: objective, gradient and `simulate()`). **117 cells run (+5 deviation-map cells); S's synthetic series is used for scaling only.** Not run: A's fallback state mode (A built none), the per-age cap forms and Baranov in the product, Dirichlet, WCPO with per-step selectivity, state space on WCPO (memory).

Criteria per cell (`analyze.R`): **builds** (both purposes, finite objective and gradient, `simulate()` runs); **exact**: objective and gradient against the cell's reference (same model, state, likelihood and selectivity with `catch = pope`, `lik = plain`, `dyn = walk`, which K proved equal to dev's loop), both purposes, threshold 1e-10 relative; **sparse** (state space): inner-Hessian nnz and nnz(L) equal to the reference's; **gains kept**: each option's effect on the joint tape in the cell (tape with / without the option) no more than 20 % of |effect alone| worse than alone (reference + the option); **cap**: objective and gradient finite at an infeasible point (`log_B0 - 1.5` deterministic; every log N - 4 state space, which turned out not infeasible on the prefix: see the separate cap test); **readability**: modules (and their lines) in play. Verdict: works / works with caveat / conflicts.

__SUMMARYTABLE__

The full table (one row per cell) is at the end of this file and in `output/matrix.md` / `output/matrix.csv`; option effects per cell in `output/gains.csv`.

### The DESIGN §5.1 tension (state without a time dimension vs the N history as the random effect)

| question | finding |
|---|---|
| How did A reconcile it? | It did not remove the time dimension, it moved it: under `state = random` the whole N history is a parameter (`logN_ta`, [T + 1, n_age], random effects); the walk's working state stays one step (the state hook at step k reads only row k and the prediction from step k - 1: Markov, contract invariant 4). The tape holds the history only as parameters, the derived history (`number_ysa`) is what the walk records. |
| Does `ops` compose with A's random states? | **Yes, after D4** (an artefact, not a design conflict). `ops` keeps one `N[age]` as its working state and no time-indexed numbers array on the tape; its `state` operator is A's hook unchanged, called at the same step boundaries as the walk (k = (y - 1) n_season + s + 1, and (y + 1, 1) after inflow). 24 state-space `ops` cells (prefix T = 64): objective and gradient equal to the walk's (≤ 2e-17 relative after D4), inner Hessian nnz 76,188 = walk's, nnz(L) equal (linear in T, A). The random effect is time-indexed by construction (it *is* the history); `ops` removes only the *derived* time-indexed arrays from the tape. |
| What it implies for 1b | (1) "No time dimension" is a property of the **operator state**, not of the **parameter vector**: under state space the history lives in the parameters and each state operator reads one row. The 1b state should be designed as "one step of state + a per-step slot for a random effect", so that deterministic and state-space modes share the operators. (2) The terminal state must be an explicit record (D4): projections, reference points and the state set-up read it. (3) Spawning output is recorded from the **predicted** numbers before the state operator (A's note (a); the same in `ops`, where `record_sbio` precedes `inflow` and `state("year")`), because A's state hook replaces survivors and recruits in one call. A schedule that records SSB from the states needs the state operator split into a survivor part (before `record_sbio`) and a recruit part (after `inflow`); the event list makes that a schedule change, the walk does not. (4) The SSB the recruits depend on is then a function of the previous step's states only: Markov is kept. |
| Conflicts with other options? | Deviation map (`rdev = matrix`): overlap, D5 (map inert under random states; a per-year structure belongs on the recruit states). Lean likelihood forms: must be row-local (D1; A's rule should be in the observation-operator contract). Catch cap: none (exact when slack, finite at infeasible states, Markov: reads one step). Per-step selectivity: none (enters through the removal, not the state). Baranov under `ops`: D3 applies (independent of the state mode). |

### Results by dimension (what the 117 cells say)

* **Builds and identity.** Every cell builds for both purposes and `simulate()` runs under `purpose = "full"`; options off = dev (identity PASS) after every commit.
* **Exactness.** All 116 cells with a reference are exact: io-yft ≤ 6.4e-16, prefix ≤ 3.3e-16 (deterministic) / 1.6e-17 (state space), WCPO ≤ 2.3e-12 (the lean forms' summation order, as P3's 3e-12) relative in objective and gradient, estimation and full purpose. The full purpose turns the lean forms and the zero-cell skip off (K's resolve) and stays exact with every other option on (≤ 6.4e-16 io-yft, ≤ 1.8e-14 WCPO).
* **Sparsity.** Every state-space cell keeps the reference's inner Hessian: nnz 76,188 = nnz(L) on the prefix T = 64 (A measured 76,188 at T = 64) under every catch, likelihood, form, selectivity and dynamics value (after D1 for the lean DM, Dirichlet and key forms).
* **Gains.** No option loses more than 20 % of its gain alone in any combination (140 of 141 option effects kept; the one flag, WCPO cap in the lean walk, is +6.3 % against +4.7 % alone: the cap adds the same 130,515 lines in both, the base is smaller). Several gains are *larger* in combination than alone (e.g. io-yft lean multinomial -26 % in the lean walk against -15 % alone): the dynamics diet removes what the likelihood diet does not touch, and relative effects grow as the base shrinks. Tape of the recommended cell against the cell's reference / against dev's options-off tape: io-yft 360,178 lines, 0.44 / 0.38 (dev 954,475); WCPO 1,614,794, 0.58 / 0.44 (dev 3,703,938); prefix state space 97,577, 0.52 of its reference. Joint gradient times are at the timer's 1-6 ms resolution in the cells and not used.
* **Caps.** In the cells, at `log_B0 - 1.5` on io-yft, Pope gives NaN with 309 non-finite gradient entries (WCPO 293), the scalar cap finite objective and gradient (max rate 0.969 io-yft, 0.727 WCPO). The cells' state-space shift (log N - 4) is not infeasible on the prefix (max rate 0.23), so `cap-test.R` shifts further: state space, log N - 8 / - 10: Pope `Inf` with 981 / 1,209 non-finite gradient entries, scalar cap finite (penalty 4.4e6 / 2.9e8, max rate 0.93); deterministic, `log_B0 - 4 / - 5`: Pope NaN with 141 / 559 negative numbers, scalar cap finite (3.9e8 / 9.3e13, max rate 0.908); `lean` and `ops` identical. The penalty scale (1e8-1e14) is B's open design item, unchanged by combination.
* **Caveats that recur** (the 38 "works with caveat" rows): DM lean = DM plain tape (C's finding: the zero-cell skip already took the gain; exact, so no harm); scalar cap with per-step selectivity costs +15-17 % tape instead of +3-4 % (`max_a sel` per fishery is recomputed each step when the selectivity varies: B's caveat (b), measured here: io-yft DM 444,758 → 520,166 lines in the lean walk); the WCPO cap flag above.

### Deviation map (5 cells, recommended combination; `rmap-compare.R`, `output/rmap-compare.csv`)

| cell | objective | vs `rdev = step` | parameters | joint tape | inner Hessian nnz (random effects) | cap | simulate |
|---|---|---|---|---|---|---|---|
| io-yft deterministic, `rdev = step` | 14920.5694 | | 310 | 360,178 | 32,641 (256) | finite | ok |
| io-yft deterministic, identity map | 14920.5694 | objective 0, gradient 0 (both purposes) | 310 | 360,435 | 32,896 (256) | finite | ok |
| io-yft deterministic, year-4 map | 14903.0465 | (another model) | 118 | 359,283 | 2,080 (64, dense) | finite | ok |
| prefix T = 64 random, `rdev = step` | -660.3405 | | 1,875 | 97,577 | 76,188 (1,820) | finite | ok |
| prefix T = 64 random, year-4 map | -657.5271 | 4e-3 (start values differ; at the same parameters identical, `rmap-state.R`) | 1,875 | 97,577 | 76,188 (1,820) | finite | ok |

The map composes with the cap, the lean forms and `ops` (exact as identity map, deterministic). Under state space it is inert after D5 (see D5).

## Readability (lines changed, and do the dynamics still read like the model?)

Lines against the base d2306d9 (`git diff --numstat`, R/ only; tests separately: A 30, B 57, C 20, E 31, D 47):

| file | lines | from |
|---|---|---|
| `R/proto-ops.R` | +271 | E 258, D2-D4 (D3 17, D4 4, minus 4 replaced) |
| `R/proto-state.R` | +180 / -7 | A, D5 (+8/-1) |
| `R/proto-lik-forms.R` | +114 | C, D1 (+3/-1) |
| `R/proto-catch-baranov.R` | +83 | B, D3 (+2) |
| `R/proto-catch.R` | +74 / -5 | B |
| `R/proto-lik.R` | +17 / -5 | C, A (+4/-1), merged |
| `R/proto-sel.R` | +20 / -1 | C |
| `R/likelihoods.R` | +10 / -4 | A (5/5), C (4) |
| `R/proto-options.R` | +11 / -5 | E |
| `R/proto-dynamics.R` | +8 / -1 | E (dispatch, 5), D2 (+3/-1) |
| **total** | **+788 / -34** | the combination's own lines (D1-D5): +33 / -8 |

* **The combination itself costs few lines**: the five fixes are 33 lines, each at one place, and none adds a branch on parameters (D3 branches on the catch option, D5 on the presence of a parameter, D1 and D2 on options).
* **Does it still read like the model?** Mostly yes, with two places where it reads less well:
  * The `ops` walk reads like the model's timeline: the schedule table *is* the model's year (`.opal_ops_schedule(data)` prints it), and D3 made one thing explicit that was implicit: a removal is either instantaneous or owns an interval (`span`). Example after D3: `removal = .opal_ops_removal(ctx, st, rc, y, s, span = if (cont) ev_k$gap[i + 1] else NULL)` with `absorbed <- cont && ev_k$op[i - 1] == "removal"` skipping that gap's survival; the reason is a three-line comment. That is clearer than the walk, where the catch hook silently applies M through `S_a`.
  * The observation side does not read like the model under state space: row-local products (`.opal_proto_matmul()`), an uncentred CPUE `log q` behind an attribute, a row-local twin of the lean multinomial, and now C's prediction routed through A's product (D1). Each is one line at its use, but the reason (keeping the Hessian banded) is a property of the whole engine, not of the likelihood. A's conclusion holds after integration: "no cross-observation normalisation, row-local linear maps" belongs in the observation operator's contract.
  * The lean forms keep their plain form beside them (C's DM reads like its formula; dev's loop is the tested reference); the scalar cap is five lines with its maths in the comment; the per-step selectivity hook is one product.
  * The state hook's prior bookkeeping (removing the prior terms of mapped-out deviations inside the `"init"` hook, now on z or `rdev_y`) reads as a workaround: skipping `lp_rec` and `lp_init_rec` when the state is random (A's suggestion) would be clearer.

## Whole-pipeline checks

__PIPELINE__

## Recommendation for the stage 1b combination

__RECOMMEND__

## Full compatibility table (one row per cell)

Reference of each cell: the same model, state, likelihood and selectivity with `catch = pope`, `form = plain`, `dyn = walk` (its own row, "(reference)"). "exact" is the largest relative difference of objective and gradient against that reference (estimation / full purpose). "tape" is the joint tape in thousands of lines and its ratio to the reference. Gains: each option's effect on the tape in the cell (tape with / without it); "(alone ...)" only where not kept. Readability: the modules in play and their lines (A +190/-7 state; B +20 of its +157/-5 for the scalar cap; C +131/-5 lean forms, +20/-1 per-step selectivity; E +271 the operator walk; K's lean walk is in the base).

__TABLE__

