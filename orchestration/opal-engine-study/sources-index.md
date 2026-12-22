# Engine study: sources index

Every result behind the engine study, by claim area: branch, path and what it shows. Repository: `N-DucharmeBarth/opal-sandbox`. Read a file with `git show origin/<branch>:<path>`. Caveats per run and disagreements between sources are in `factual-notes.md`; the archived narrative is `report-revision.md` (phase 1, S, W); phase 2 is in the workers' `results.md`.

Short names: **RUN** the original io-yft random-effect/MCMC run; **V** engine validation; **A** bias adjustment; **B** engine bugs; **Z** zero cells vs OSA and simulation; **R** independent review (Opus); **S** synthetic scaling; **W** WCPO levers; **P1** reduced-rank recruitment; **P2** state-space prototype; **P3** WCPO convergence and tape diet; **P4** WCPO MCMC pilot; **PY** WCPO per-year deviations (run by P1).

| short | branch | folder (all under `orchestration/`) | engine |
|---|---|---|---|
| RUN | `claude/opal-milestone-1-io-yft-re-mcmc` | `opal-milestone-1/prototypes/io-yft-re-mcmc/` | opal 361e3e9 era (see its `results.md`) |
| V | `claude/opal-milestone-1-engine-validation` | `opal-milestone-1/prototypes/engine-validation/` | 361e3e9; `dm-zero-cell.patch` for Task 4 |
| A | `claude/opal-engine-study-bias-adj` | `opal-engine-study/a-bias-adjustment/` | 361e3e9 |
| B | `claude/opal-engine-study-engine-bugs` | `opal-engine-study/b-engine-bugs/` | 361e3e9 and 8ee5dd9; patches 0001, 0002 |
| Z | `claude/opal-engine-study-zero-cell` | `opal-engine-study/z-zero-cell-osa-sim/` | 361e3e9 + zero-cell patch variants |
| R | `claude/opal-engine-study-review` | `opal-engine-study/r-review/` | 361e3e9 and 8ee5dd9 |
| S | `claude/opal-engine-study-scaling` (copy on `claude/opal-engine-study`) | `opal-engine-study/s-scaling/` | b69f483b (+ zero-cell patch) |
| W | `claude/opal-engine-study-wcpo-levers` (copy without two 4 MB rds on `claude/opal-engine-study`) | `opal-engine-study/w-wcpo-levers/` | b69f483b + zero-cell patch |
| P1, PY | `claude/opal-engine-study-p1-reduced-rank` (copy on `claude/opal-engine-study`) | `opal-engine-study/p1-reduced-rank/` | b69f483b + zero-cell patch + `p1-basis.patch` |
| P2 | `claude/opal-engine-study-p2-state-space` (copy on `claude/opal-engine-study`) | `opal-engine-study/p2-state-space/` | standalone RTMB prototype, not opal |
| P3 | `claude/opal-engine-study-p3-tape-wcpo` (copy on `claude/opal-engine-study`) | `opal-engine-study/p3-tape-wcpo/` | b69f483b + zero-cell patch + `p3-*.patch` |
| P4 | `claude/opal-engine-study-p4-wcpo-mcmc` (copy on `claude/opal-engine-study`) | `opal-engine-study/p4-wcpo-mcmc/` | b69f483b + zero-cell patch |
| study | `claude/opal-engine-study` | `opal-engine-study/` | report, issue drafts, briefs, STATUS |

## 1. Model set-up

| claim | source | what it shows |
|---|---|---|
| io-yft model (256 quarterly deviations, 52-53 fixed, 17 fisheries, DM compositions) | RUN `scripts/00-setup.R`, `scripts/common.R`, `output/machine.txt` | the model all io-yft fits use; machine record |
| models of the cross-model checks | V `scripts/00-common.R` (`model_inputs()`) | opakapaka, bundled `io_yft_data`, EPO bigeye O2, NPO swordfish O2, WCPO bigeye `opal_baseline` |
| study set-up and branch table | study `report-revision.md` §2 and header table | which run used which engine and model |

## 2. Why the default random-effect fit failed; attach and harvest-cap bugs (#350, #351)

| claim | source | what it shows |
|---|---|---|
| 3.8 h default RE fit ended in an error | RUN `results.md`, `output/02-fit-random-error.rds`, `scripts/02a-fit-random.R` | the failure as first seen |
| NaN from deviations 0 at theta*; 12429.26447 from the modes | V `scripts/04-task2-default-start.R`, `04b-task2-joint-at-zero.R`, `04c-task2-where-nan.R`, `output/t2-partB.rds` | inner start comparison at the Laplace optimum |
| slow outer path from the default start (51 gradients in 60 min, 20 SE away) | V `output/t2-partA.rds`, `results.md` Task 2 | default start is slow regardless of the bug |
| attach failure reproduced; harvest rate 6.66, 701 negative numbers | B `scripts/03-repro-io-yft-attach.R`, `output/03-io-yft-attach-lib-dev.rds`, `output/03-io-yft-attach-lib-dev.log` | the mechanism (posfun penalty only) |
| fix: attach from 0 converges but slow (372 s) | B `scripts/03b-io-yft-fresh-start-fix.R`, `output/03-io-yft-attach-lib-fix-nozero.rds` | harvest cap alone is not enough for speed |
| posfun cap bug on opakapaka (log_B0 - 1: NaN, rate 3.97) | B `scripts/01-repro-posfun-opaka.R`, `output/01-repro-posfun-opaka-lib-{361,dev,fix}.csv` and `.log` | bug present on 361e3e9 and dev; fixed by 0001 |
| attach on opakapaka | B `scripts/02-repro-attach-opaka.R`, `output/02-attach-opaka-lib-dev.rds` | small-model reproduction |
| effect of both fixes on 25 stored fits: none | B `scripts/04-effect-stored-fits.R`, `05-compare-effect.R`, `output/04-effect-lib-{dev,fix}.csv`, `05-effect-comparison.csv` | objective differences exactly 0 |
| harvest-cap cost: tape +49% opaka, +28% io-yft, +9.6% WCPO | B `scripts/06-timing.R`, `output/06-timing-lib-{dev,fix}.csv` | why the cap moved to stage 1b |
| patch tests | B `scripts/07-run-tests.R`, `output/07-tests-lib-fix-{prevvariant,final-subset}.csv` | 1169 tests (penultimate variant), 107 (final, affected files) |
| patches | B `patches/0001-*.patch` (harvest cap), `patches/0002-*.patch` (attach retry) | candidate fixes; 0002 is #350 |
| attach at the optimum, posfun cap (independent) | R `snippets/s05-attach-at-optimum.R`, `s06-posfun-cap.R`, `s06b-compare.R`, `output/s06-rlib8ee.csv`, `s06-rlibfix.csv` | review reproduction |
| issue texts | study `issue-draft-1a-attach-retry-from-modes.md` (#350), `issue-draft-1b-harvest-cap-stage-1b.md` (#351) | posted issues' drafts |

## 3. Laplace drivers and convergence across models

| claim | source | what it shows |
|---|---|---|
| variants a-d on opaka, io-yft, NPO swordfish, EPO bigeye | V `scripts/01-pen-fits.R`, `02-laplace-lib.R`, `03-task1-run.R`, `07-task1-compare.R`, `09-tables.R`, `output/t1-*.rds`, `t1-summary.csv`, `t1-diffs.csv`, `results.md` Task 1 (variant d rows in the updated results) | io-yft 133 -> 13 iterations; NPO no gain; EPO flat valley |
| io-yft warm-start Laplace (sigma_R estimated 0.456) | RUN `scripts/02b-re-warm.R`, `02c-re-warm-ckpt.R`, `output/02b-re-warm.rds`, `02b-re-warm-sd.rds`, `02-summary-random.rds` | the Laplace benchmark, its sdreport |
| (a) bounded only 2 of 53 parameters; driver needs final gradient check | R `snippets/s07-laplace-driver.R`, `review.md` | review correction |
| Hessian compression: 1.4 GB vs 12.8 GB, same objective | RUN `scripts/05d-compress-identity.R`, `output/05d-compress-identity.rds`, `output/fig/fig2-memory-re-build.png` | compression lever |
| cost and components | RUN `scripts/05a-cost.R`, `05b-re-eval.R`, `05c-components.R`, `output/05a-cost-fixed-c1.rds`, `05b-re-eval.rds`, `05c-components.rds` | where io-yft time goes |

## 4. Standard errors without sdreport

| claim | source | what it shows |
|---|---|---|
| Schur SEs within 9% except log sigma_R (30% too large); 2-gradient fix | R `snippets/s08-schur-vs-sdreport.R`, `s08b-hybrid-hessian.R`, `review.md` | 0.0806 vs sdreport 0.0814 |
| sdreport reference (about 50 min) | RUN `output/02b-re-warm-sd.rds` | sdreport SEs |

## 5. MCMC on io-yft

| claim | source | what it shows |
|---|---|---|
| earlier run (3 chains, dense, no bounds): R-hat 1.476, 5.2% divergences | RUN `scripts/03a-mcmc.R`, `03b-analyse-mcmc.R`, `output/03-mcmc-fixed-dense.rds`, `03-mcmc-fixed-dense-analysis.rds`, `03-mcmc-fixed-dense-Q.rds`, figures `output/fig/fig3-trace-slow-parameters.png`, `fig4-trace-sigma-r.png` | first MCMC |
| MCMC with deviations random (Laplace-in-NUTS variant) | RUN `scripts/03d-mcmc-re.R`, `output/03-mcmc-random-dense*.rds` | the random-effect MCMC variant |
| stan metric with bounds: about 8 h | RUN `scripts/03c-stan-metric.R`; V `results.md` Task 3 (its `logs/t3-stan-short.log` was not committed) | impractical default |
| dense metric from fitted Hessian, adapt_delta 0.9, 4 x 1500: R-hat 1.042, 0.95% divergences, 22.7% out of bounds | V `scripts/05-task3-mcmc.R`, `08-task3-analyse.R`, `08b-task3-analyse-dense2.R`, `logs/t3-analysis.txt`, `logs/t3-analysis-dense2.txt`, `output/t3-mcmc-dense.rds`, `t3-mcmc-dense2.rds`, `results.md` Task 3 | recommended defaults |
| out-of-bounds draws move B0/depletion by <= 0.02 SD; earlier run's B0/depletion usable | R `snippets/s09-mcmc-diagnostics.R`, `s09b-bounds-conditioning.R`, `s10-earlier-mcmc.R`, `review.md` | the two reversals after review |
| opakapaka NUTS (about 1 min) | A `scripts/05b-opaka-nuts.R`, `output/05b-opaka-nuts-fixed.rds`, `05b-opaka-nuts-re.rds` | small-model MCMC |
| issue texts | study `issue-draft-4-mcmc-without-optimiser-bounds.md`, `issue-draft-7-prior-sampling-pushforward.md` | MCMC proposals |
| WCPO bigeye MCMC pilot: no draws in 2 h (warm-up 150/400 in 106 min, about 10-30 s per warm-up iteration, 250-700 gradients each); gradient 23 ms (42 ms in-chain); dense Hessian 17 s, PD, condition 5.3e7; 26 sampled parameters without a proper prior | P4 `results.md`, `scripts/12-pen-fit.R`, `13-costs.R`, `14-nuts.R` (`15-analyse.R` unrun), `output/13-costs.rds`, `14-summary-probe.rds`, `logs/12-pen-fit.log`, `13-costs.log`, `14-nuts-t1.log`, `14-probe.log` | joint NUTS on WCPO not viable as configured; deep trees in warm-up |

## 6. Bias adjustment by estimation mode

| claim | source | what it shows |
|---|---|---|
| bias_adj_y used per model, sigma_R | A `scripts/01-inventory.R`, `output/01-inventory.rds` | inventory |
| full vs ramp vs fixed refits, four models | A `scripts/02-lib.R`, `02-re-fit.R`, `02b-warm-from-ramp-fix.R`, `output/02-*-{full,ramp}{,-fix}.rds` | effect of the ramp by model |
| io-yft Methot-Taylor ramp: B0 2.460e6 -> 2.277e6 | A `scripts/03-io-yft-mt.R`, `03-lib.R`, `output/03-io-yft-mt.rds`; R `snippets/s02a-io-yft-methot-taylor.R`, `output/s02a-io-yft-mt.rds` | ramp result, reproduced |
| Laplace at sigma_R 0.6 fixed: B0 2.305e6, depletion 0.238 (benchmark) | R `snippets/s02b-laplace-sigma06.R`, `output/s02b-laplace-sigma06.rds` | the right benchmark |
| comparison tables io-yft and opaka | A `scripts/04-compare-io-yft.R`, `output/04-compare-io-yft.rds`, `scripts/06-compare-opaka.R`, `output/06-compare-opaka.rds`, `05a-opaka-mt.rds`, `05c-opaka-mt-s-nuts.rds`, `08-task2-table.rds` | management quantities by mode |
| Methot-Taylor helper | A `scripts/07-methot-taylor-ramp.R`, `07-test-helper.R`, `output/07-helper-test-opaka.rds` | proposed helper and test |
| theory; ramp targets the Laplace mode; order-dependent decomposition | R `snippets/s01-bias-adjustment-theory.R`, `s03-ramp-models-laplace.R`, `s04-laplace-vs-nuts.R`, `review.md` | review qualifications |
| init_bias_adj_a default (latent only) | study `init-bias-adj-check/check-init-bias-adj.R`, `.log` | no affected model |
| issue texts | study `issue-draft-2-bias-adjustment-by-mode.md`, `issue-draft-6-init-bias-adj-default.md` | proposals |

## 7. Zero-count composition cells, OSA and simulation

| claim | source | what it shows |
|---|---|---|
| identical objective and gradient; tape -7 to -25% | V `scripts/06-task4-zero-cells.R`, `output/t4-zero-cells.rds`, `dm-zero-cell.patch` | the shortcut is exact |
| OSA residuals and simulation unchanged; build cost 12.7 s | Z `scripts/01-fit.R` - `07-test-maxdiff.R`, `output/02-compare-*.rds`, `03-diff.csv`, `04-guard-probe-*.rds`, `05-build-cost.rds`, `06-scope-*.rds`, `opt-*.rds`, `osa-full-likelihood-scope.patch`, `test-zero-cell-likelihood.R` | build-purpose design and tests |
| review check | R `snippets/s11-zero-cells.R` | independent check |
| issue text | study `issue-draft-5-zero-count-composition-cells.md` | proposal |

## 8. Scaling with the number of random effects

| claim | source | what it shows |
|---|---|---|
| k^1.5 over k = 32-256 (superseded over larger k) | R `snippets/s12-laplace-scaling.R`, `review.md` | early measurement |
| k^2 over 256-2048; practical about 500 | S `results.md`, `scripts/00-build.R` (mirror tiling), `01-measure.R`, `02-analyse.R`, `output/table.csv`, `fits.csv`, `extrapolation*.csv`, `zero-skip-ratios.csv`, `res-*.rds`, figure `output/scaling.png` | exponents, extrapolations, zero-skip constant |

## 9. WCPO bigeye on today's engine

| claim | source | what it shows |
|---|---|---|
| diagnostic: start right, RE condition 607, Schur 3.8e6, 3.7M tape | V `scripts/10-wcpo-diagnostic.R`, `results.md` (its run log not committed; `logs/wcpo-c-paused.txt` covers the paused variant c); R `snippets/s13-wcpo-diagnostic.R` | why it was slow |
| levers: compression (>13 GB without), zero-cell skip (-23% tape), drivers; no fit converged | W `results.md`, `scripts/11-*.R`, `output/11-*`, `logs/`, figure `fig-time-per-configuration.png` | not practical with the levers |

## 10. Formulation prototypes (phase 2)

| claim | source | what it shows |
|---|---|---|
| reduced-rank cost: outer iteration about k^1.16 (r = 20) / k^1.07 (r = 40) vs k^2.2 full rank; r = k/12 back to k^2.1; build time not helped (k^2.2-2.4) | P1 `results.md` (section 8b "Cost"), `scripts/02-cost-yft.R`, `03-cost-synth.R`, `05-analyse-cost.R`, `run-cost-scan*.sh`, `output/cost-table.csv`, `cost-exponents.csv`, figure `fig-cost-vs-k.png` | linear in k at fixed r |
| reduced-rank fits on io-yft (all converged; smoothing loss 43-51% at r = 40/20; B0 +9-18% at sigma_R 0.6, about 3% at r >= 40 with sigma_R estimated; AIC) | P1 `results.md` ("Fits"), `scripts/04-fit.R`, `06-fullrank-ref.R`, `07-analyse-fits.R`, `run-fit-queue*.sh`, `output/fit-table.csv`, `output/fit-*.rds`, figure `fig-recruitment.png`; inputs `input/01-fit-fixed.rds`, `02b-*.rds`, `s02b-laplace-sigma06.rds` (copies of RUN and R outputs) | statistical cost |
| MFCL-style polynomials: random vs penalised fixed coefficients (fixed: 1 s io-yft, 6-7 s WCPO; B0 within 0-6% of random); year x season tensor worse | P1 `results.md` ("Polynomial bases"), `output/fit-table.csv` | MFCL precedent (see factual-notes for how P1's form differs from MFCL) |
| build effort (patch: `R/model.R`, 3 hunks; feature about 3-4 weeks; penalised-fixed route about 1 week; contract v7) | P1 `results.md` ("Build effort"), `p1-basis.patch` | effort estimate |
| state-space prototype: T^1.04 per outer iteration; current form k^2; sparse Cholesky confirmed; compression off for sparse; fits in seconds; opal change assessment | P2 `results.md` (section 8b), `scripts/model.R`, `00-simdata.R`, `01-measure.R`, `02-analyse.R`, `03-fit.R`, `output/table.csv`, `exponents.csv`, `sparsity-T256.csv`, `fit-*.rds`, figures `output/cost-vs-T.png`, `output/sparsity-T256.png` | state-space option (prototype, not opal) |
| tape profile by component (WCPO: weight compositions 58.6%, length 14.5%, dynamics/growth/selectivity 26.4%) and exact reductions (WCPO tape -44%, io-yft -58%; WCPO outer iteration 108 -> 61 s, memory 3.0 -> 1.6 GB) | P3 `results.md` (P3b), `p3-pre-fixed-parameters.patch`, `p3-lik-multinomial.patch`, `p3-sel-batched-pla.patch`, `p3-dyn-vectorised.patch` (`p3-comp-batch-rebin.patch` negligible, not kept), `scripts/32-*`, `33-*`, `34-figure.R`, `38-summarise-timing.R`, figure `fig-tape-share-by-component.png` | tape diet buys about half of each Laplace call; not the iteration count or the k^2 order |

## 11. WCPO convergence and the deviation window

| claim | source | what it shows |
|---|---|---|
| near-singular inner directions are within-year recruitment contrasts (2004 Q1/Q2, 2002, 1999-2000), none terminal or early; negative data curvature; sigma_R scan (minimum near 0.65-0.70, inner problem breaks above 0.75-0.8); flat Schur directions par_sel 16 and 19 | P3 `results.md` (P3a), `scripts/31-eigen.R`, `41-sigma-scan.R`, `36-dircheck.R`, `37-roughness.R`, `39-jump.R`, `40-eigjump.R`, `43-fdcheck.R` | why WCPO fails |
| WCPO Laplace converges with the last 8 deviations at 0, par_sel 16 and 19 fixed and sigma_R fixed 0.6 (31 iterations; max gradient 2.7e-5 after a Newton step; B0 775,520, depletion 0.187); not with sigma_R free | P3 `results.md` (refit table), `scripts/31-laplace-fit.R`, `31-post.R`, `42-fit-table.R`, `35-newton-*.R`, `logs/` | conditional convergence |
| data curvature per deviation (inner-Hessian diagonal minus 1/sigma_R^2): below 1 only at the ends (WCPO first 20 and last 6 quarters); coverage of each cohort by composition fleet and index | P3 `results.md` ("Addendum" and "Deviation window evidence"), `scripts/44-informedness.R`, `45-window.R`, `output/44-informedness.rds`, `45-window-wcpo.csv`, `45-window-ioyft.csv`, figures `fig-deviation-informedness.png`, `fig-window-wcpo.png`, `fig-window-ioyft.png` | how well data inform each deviation |
| window rule: cohorts seen by <= 20 composition observations at selectivity > 0.1 (= data curvature < 1 at the end) picks WCPO 2017 Q3-2018 Q4 and io-yft 2014 Q2-2015 Q4; the early WCPO end is low-curvature but not caught by the count | P3 `results.md` ("Deviation window evidence"), `output/45-window-*.csv` | issue input: terminal window 6-7 quarters on both stocks |
| separating the fixes at sigma_R 0.6: all 268 deviations free converges (stage 4: 28 iterations, objective 4027.3260, B0 751,290, depletion 0.1837); sigma_R 0.6 alone reaches the same objective at the cap (stage 5); sigma_R is the fix | P3 `results.md` ("Two fits to separate the fixes"), `scripts/31-laplace-fit.R`, `logs/` | which fix matters |
| every reduced-rank WCPO fit converged (r = 10-80; 7-37 min; best AIC spline r = 40, 8091.1); B0 706-906k, depletion 0.164-0.233 | P1 `results.md` ("WCPO bigeye"), `output/fit-wcpo-*.rds`, `output/fit-table.csv` | basis as a fix |
| one deviation per year (67): converged, 70 iterations, 2179 s, objective 4025.865, sigma_R 0.419, B0 790k, depletion 0.198; smallest inner eigenvalue 4.06 (loads on the first, unobserved years) | PY: P1 `results.md` ("Per-year deviations"), `output/fit-wcpo-yr*.rds` | per-year option |

## 12. Recommendations and design notes

| claim | source |
|---|---|
| ranked changes (phase 1) | study `report-revision.md` §9 |
| stage 1b notes | study `stage-1b-notes.md` |
| Part A plan for #340 | study `issue-draft-3-comment-340.md` |
| caveats per run, disagreements | study `factual-notes.md` |
| event log | study `STATUS.md` |

## 13. Phase 3: do the pieces work together? (opal itself, option-gated patches on fork `tmp-engine-proto*` branches)

All copied to `claude/opal-engine-study` under `orchestration/opal-engine-study/phase3/` (each worker's own branch is `claude/opal-engine-study-p3<x>`). Engine: upstream `dev` b69f483b plus option-gated patches; fork `N-DucharmeBarth/opal` branches `tmp-engine-proto` (d2306d9), `-a` (266057f), `-b` (d9e9bfe), `-c` (e100ab6), `-e`, `-int` (b3b4047).

| claim | source | what it shows |
|---|---|---|
| interface contract; options `opal.proto.*`; hooks per worker | `phase3/README.md`; K `phase3/k/README.md`, `base-commits.md` | how the options compose |
| base: identity (all options off `identical()` to dev on opaka, io_yft_data, opal_baseline); existing patches exact (<= 3.2e-12); WCPO tape 3.70M -> 1,603,223, Laplace gradient 106.6 -> 47.7 s; io-yft 954k -> 347k, 19.3 -> 11.3 s | K `phase3/k/results.md`, `identity.R`, `cost.R`, `output/` | the base |
| state-space states in opal: feasible; inner Hessian nnz and nnz(L) linear in T (1.00 vs 2.02); cap on random states PD; outer iteration T^1.46 vs 2.11; 12.3 GB at T = 192, out of memory at 256; 3 out-of-contract observation changes needed; fits on opaka and io-yft T = 128 | A `phase3/a/results.md`, `03-limit.R` - `08-mcmc.R`, `output/` | state-space in opal |
| catch and cap: `pope_cap_scalar` +0.5-2.6% tape, bit-identical when slack, finite when infeasible; per-age forms +3-57%; `baranov_solve` 4-8 Newton steps, x2.35 tape | B `phase3/b/results.md`, `01-exact.R` - `11-baranov-pen-fit.R`, `output/` | #351 candidate |
| lean likelihoods and dynamics: P3 + C 0.41-0.43x tape, WCPO 0.39x Laplace gradient, all exact; DM lean no gain beyond zero cells; Dirichlet 0.66 -> 0.54x; per-step selectivity by guard; MakeTape per step 0.39x tape but about 2x slower | C `phase3/c/results.md`, `exact-compare.R`, `cost.R`, `option5-tape-reuse.R`, `output/` | tape diet extended |
| operator walk `dyn = "ops"`: exact vs dev and walk (objective <= 2e-16, gradient <= 3.2e-12); tape = walk; mid-step catch schedule | E `phase3/e/results.md`, `proto-ops.R`, `schedule-direction.R` | 1b event architecture |
| compatibility matrix: 116 cells + 5 deviation-map cells, 79 work, 37 with caveat, 0 conflict at the tip; 6 failures before fixes (2 design conflicts D3 Baranov x ops, D5 deviation map x random states; 4 patch artefacts M1, D1, D2, D4); recommended combination; DESIGN 5.1 row; readability | D `phase3/d/results.md`, `output/matrix.csv`, `matrix.md`, `matrix-summary.md`, `gains.csv`, `cells*/`, `table.R`, `cell.R`, `run-matrix.sh` | works together |
| pipeline on the recommended combination: io-yft fit = options-off optimum (14393.1497, pdHess, B0 3,685,922) in 0.44 of the time, gradient stalls at 5.6e-3; OSA, simulation, refit = options off (2e-12); MCMC pilot not converged (5 ms gradient, 264-471 leapfrog per iteration); WCPO not converged with sigma_R estimated (52 min), sigma_R 0.6 and per-year plateau with indefinite Hessian | D `phase3/d/results.md`, `fit.R`, `polish*.R`, `osa-*.R`, `mcmc*.R`, `run-wcpo.sh`, `output/fit-*.rds`, `osa-*`, `mcmc-*` | pipeline |
| scaling: state space 1.20 (io-yft prefixes T = 16-128), deterministic 2.17 (S's mirror-tiled series T = 256-1,024); S's series not run with random states (about 16 MB per composition in the Hessian build) | D `phase3/d/results.md`, `scaling.R`, `run-scaling.sh` | scaling in opal |
| unfished trajectory kept (`dyn_skip0 = FALSE`) costs nothing on the tape; dynamic depletion and ADREPORTs equal dev's to 1.8e-14; D3 bug found and fixed (ops + Baranov: unfished N0 lost M; objective was right); lean Baranov (`catch = baranov_lean`) = plain Baranov to about 1e-15 (walk and ops, both purposes, constant and per-step selectivity, opaka, io-yft, WCPO); tape -20% io-yft, -5% WCPO, still 2.3x lean Pope, 5x inner Hessian; Baranov Laplace 73 s per gradient vs Pope 14 s, fit stopped unconverged at 45 min; data bound for the scalar cap with per-step selectivity cuts its extra tape +17% -> +3% (io-yft); identity PASS | F `phase3/f/results.md` and its scripts and outputs; fork `tmp-engine-proto-f` 8b1f565 | binding requirements met; Baranov cost |
| end-to-end fit wall times (recommended set with skip0 off): io-yft Laplace dev+default 96.8 min (186 iterations) -> dev+fast 31.7, rec+default 32.3, rec+fast 13.1 (7.4x; diet 3.0x, driver 3.1x, sub-multiplicative); WCPO per-year map 75.8 -> 31.2 -> 19.9 min (3.8x), dev+fast capped unconverged at 40 min; per-step selectivity io-yft walk+fast 43.1 vs rec+fast 18.2 min; penalised 1.7x (io-yft), 1.9x (WCPO); WCPO peak memory 0.42x | T `phase3/t/results.md` and its scripts and outputs | driver and tape savings compound, not fully |

## 14. Phase 3 report revision and fact-check

| claim | source | what it shows |
|---|---|---|
| plan-first report revised with phase 3 (new §4 "Compatibility with the stage 1b design", §3.3 Baranov, items 22-23) | `engine-study-plan.md` on `claude/opal-engine-study-plan` (bf23379c revision; a1e266d8 with fact-check G applied) | the document the shared doc is built from |
| fact-check G: 16 corrections (3 wrong numbers, 6 missing conditions, 7 wording), none changing a conclusion; source errors listed | `phase3/g-fact-check/review.md` | narrow check of the phase 3 diff |
