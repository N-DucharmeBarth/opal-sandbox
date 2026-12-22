# `tmp-engine-proto` base assembly (K, 2026-12-20)

Fork `N-DucharmeBarth/opal`, branch `tmp-engine-proto`, from upstream `dev` b69f483b. Identity (all options off, `identity.R`, opakapaka / `io_yft_data` / `opal_baseline`, objective and gradient `identical()` to dev): **PASS after every commit** (m). Exactness with the option on: relative difference of objective / largest gradient element (m, `output/identity-c*.csv`).

| commit | what | options | exactness, option on (opaka / io-yft / WCPO) |
|---|---|---|---|
| cc23340 | K1: options record (`R/proto-options.R`, stamp in `.opal_runtime_data()`), zero-count cells (`dm-zero-cell.patch`), build purpose (`osa-full-likelihood-scope.patch`), module stub files | `purpose`, `zero_cells` (alias `opal.skip_zero_cells`) | zero_cells: fn 0 / 0 / 5.6e-16, gr 1.6e-17 / 7.9e-17 / 2.3e-12 |
| 37f039d | K2: deviation map `rdev = M z` (`p1-basis.patch`; `R/proto-rdev.R`), bias adjustment by mode | `rdev`, `bias_adj` | rdev = matrix with identity map: fn 0 / 0 / 0, gr 0 / 0 / 9.1e-16. bias_adj = one: equal on io-yft and WCPO (already b = 1), opakapaka differs (its data b != 1; not meant to be exact) |
| bb3da38 | K3: P3 tape diet (`p3-pre`, `p3-sel`, `p3-lik` via the slot-13 dispatcher, `p3-dyn` generalised as the hooked walk with reference catch, state, recruitment and selectivity hooks) | `fixed`, `sel`, `lik`, `dyn`, `dyn_skip0` | fixed: gr ≤ 3.2e-12; dyn = walk: fn 0, gr ≤ 2.7e-14; dyn = lean (+fixed): gr ≤ 3.2e-12; sel = batched (+fixed): gr ≤ 3.2e-12; lik = lean (+fixed, zero_cells): ≤ 1e-10 (PASS); all on: gr ≤ 3.2e-12; all on with `purpose = full`: gr ≤ 3.2e-12 |
| 27e5f1a | K4: Rd for the `proto` argument, `tests/testthat/test-proto-options.R` (5 expectations pass) | | |

Not brought in: `p3-comp-batch-rebin.patch` (P3: negligible, not kept). Nothing else was left out.
