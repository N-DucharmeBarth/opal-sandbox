# Worker Z: zero-count cells, OSA and simulation through opal's own functions

Report to the engine-study orchestrator (your caller) by your final reply. Sandbox only: never push to the opal fork or write to upstream; local engine copies only. Run R with `--no-init-file` (CLAUDE.md, fast install).

## Material

* opal at 361e3e9 (upstream `dev` used by the study): clone `https://github.com/N-DucharmeBarth-NOAA/opal` to a local directory and check out 361e3e9.
* The patch: sandbox branch `claude/opal-milestone-1-engine-validation`, `orchestration/opal-milestone-1/prototypes/engine-validation/dm-zero-cell.patch` (zero-count cells skipped in the multinomial and Dirichlet-multinomial composition likelihoods, gated by `getOption("opal.skip_zero_cells")`, with the full evaluation kept for `osa` and `simref` observation classes). The timing script there, `scripts/06-task4-zero-cells.R`, shows how models are built.
* Install two libraries: opal at 361e3e9 unpatched, and opal at 361e3e9 with the patch applied and the option forced on (or set the option; record which).

## Tasks

1. Using opal's own functions only (`opal_residuals()` for OSA, and opal's simulation path: find the exported function, e.g. `opal_simulate()` or `simulate()` on an opal fit; not `obj$simulate()` or `TMB::oneStepPredict()` directly), on a bundled model with Dirichlet-multinomial compositions and one with multinomial compositions (e.g. `io_yft_data` with each likelihood; use a stored or quickly fitted optimum):
   * OSA residuals with the patch vs without: max absolute difference, for every OSA method opal offers for compositions.
   * Simulated data with the same seed, with vs without: identical?
   * Objective and gradient at the optimum, with vs without (relative difference).
2. Which OSA methods opal permits for each composition likelihood at 361e3e9 (file:line of the refusal). In particular: does opal refuse tape-based Gaussian OSA methods (`fullGaussian`, `oneStepGaussian`) for the multinomial, as it does for the Dirichlet-multinomial? With the patch, what happens if one is forced on the multinomial?
3. An equality test, as it would go into opal's testthat suite: the patched row log-likelihood against `RTMBdist::ddirmult()` and `dmultinom()` on rows containing zero cells (several alphas, several row totals), to 1e-12.

## Output

Folder `orchestration/opal-engine-study/z-zero-cell-osa-sim/` on branch `claude/opal-engine-study-zero-cell` (create from `claude/opal-engine-study`): scripts, outputs (.rds/.csv), `results.md` (each number with its script and output file, marked measured), and the test file from task 3. Commit and push that branch. Final reply: a short summary leading with the result (identical or not), plus the refusal file:line findings.
