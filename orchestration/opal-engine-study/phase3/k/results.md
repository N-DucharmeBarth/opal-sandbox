# K: contract and base assembly (phase 3, step 0)

Worker K, 2026-12-20. R 4.6.2, one 4-core container, one job at a time; load average in every row. All numbers measured (m) unless marked.

## Result

* Contract: `../README.md` (options `opal.proto.<module>`, 14 slots with owners, invariants, tests).
* Fork `N-DucharmeBarth/opal` `tmp-engine-proto` at **d2306d9** (K's last commit 6d6c653 plus the fork's `document.yaml` "Update documentation" commit, which only rewrote two Rd lines from backticks to `\code{}`). Commits and per-option exactness: `base-commits.md`.
* Identity (all options off, opakapaka, `io_yft_data`, `opal_baseline`, objective and gradient `identical()` to dev b69f483b): **PASS** after every commit.
* Every existing patch is in, behind its option, exact against options off (largest relative gradient difference 3.2e-12, on WCPO). Left out: `p3-comp-batch-rebin.patch` (P3 did not keep it).

## Baseline rows (`output/cost.csv`; Laplace = deviations random, sigma_R free, compression on)

| model | options | joint tape | joint gradient | Laplace objective | Laplace objective call (first / steady) | Laplace gradient | inner Hessian (steady) | inner Hessian nnz / bandwidth | nnz(L) | peak memory | load |
|---|---|---|---|---|---|---|---|---|---|---|---|
| io-yft | off | 954,475 | 0.012 s | 14866.53897 | 70.8 / 13.0 s | 19.3 s | 3.28 s | 32,641 / 254 | 32,641 | 1.45 GB | 0.7-1.4 |
| io-yft | all on (zero_cells, fixed, sel, lik lean, dyn lean) | 347,035 (-64 %) | 0.008 s | 14866.53897 | 18.8 / 3.9 s | 11.3 s (-41 %) | 0.79 s (-76 %) | 32,641 / 254 | 32,641 | 0.78 GB | 1.3 |
| WCPO | off | 3,703,938 | 0.045 s | 4029.144252 | 210.1 / 55.5 s | 106.6 s | 14.0 s | 35,779 / 266 | 35,779 | 4.08 GB | 1.0-1.3 |
| WCPO | all on | 1,603,223 (-57 %) | 0.026 s | 4029.144252 | 46.1 / 20.6 s | 47.7 s (-55 %) | 5.01 s (-64 %) | 35,779 / 266 | 35,779 | 1.52 GB | 1.0-1.1 |

Against the published numbers: P3's "before" ran with the zero-cell skip on (io-yft 0.82 M, WCPO 2.86 M lines); here "off" is dev (no skip), so the joint tape is larger (0.95 M, 3.70 M). P3's "after" (all patches, skip on): io-yft 0.35 M, WCPO 1.60 M lines; here io-yft 347,035 and WCPO 1,603,223, the line count P3 published (1,603,223): the base reproduces P3's diet exactly. P3's reduced engine on WCPO: 17.2 s objective, 44.0 s gradient, 4.8 s inner Hessian, 1.6 GB; here 20.6 s, 47.7 s, 5.0 s, 1.5 GB (load about 1). Laplace objectives equal P3's to the digits printed (14866.538970, 4029.144252). P3's WCPO timings (35.9 s objective, 72.5 s gradient) were with the skip on; here off is 55.5 s and 106.6 s. S's numbers were not re-derived (different set-up: sigma_R and compression as in `s-scaling`).

## What A-C must know (also in the contract §5)

* Branch from `d2306d9`. The fork's `document.yaml` rewrites hand-edited Rd; let roxygen markdown be (`\code{}`), or expect an "Update documentation" commit after each push that touches roxygen.
* A: the state and recruitment hooks are in `R/proto-state.R`; the walk calls them at fixed places (init, within-year step, year start); `lp_state` is added to the objective only for a non-deterministic state; plumbing in `opal_proto_state_setup(inp)` (used by the harness).
* B: `R/proto-catch.R`, `.opal_proto_catch()` dispatches; a form needs a plain variant (every output) and a lean one (catch at age for `ctx$need_fy` only), or forces the plain walk. Stored fits warn "implementation checksum differs" (not an error).
* C: `R/proto-lik.R` (`.opal_proto_comp()` dispatcher gets the whole fishery: catch at age, key, rebin matrix, counts flat and integer, sample sizes, tau, inclusion) and `R/proto-sel.R`; lean forms must return `NULL` (dev code) when not exact, and are switched off by the record under `purpose = "full"`.
* The inner Hessian of the deterministic model is dense (nnz = about k²/2, bandwidth k - 2): the compression-on rows above are the deterministic reference for A's sparsity.
* `fit.R` is written but was not run to convergence by K (time box); `ioyft_study` needs its inputs saved from the milestone-1 set-up (`models.R`).
