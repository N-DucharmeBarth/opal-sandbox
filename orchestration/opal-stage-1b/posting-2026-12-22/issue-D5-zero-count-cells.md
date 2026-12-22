# Composition likelihoods: skip zero-count cells (same objective, smaller tape)

Stage 1b: built once, in the new engine's likelihoods (#300), not in the 0.2.0 engine, which #309 removes. No model change. Found by the engine study for #340 Part A.

## Problem

The multinomial and Dirichlet-multinomial composition likelihoods (`R/likelihoods.R`, length and weight) evaluate every cell of every composition row, including cells with a zero count. In the io-yft model 87% of the length cells are zero. For a zero count those cells contribute exactly nothing:
* multinomial: `0 * log(p) = 0` and `lgamma(0 + 1) = 0`;
* Dirichlet-multinomial: `lgamma(0 + a_j) - lgamma(a_j) = 0`, and the remaining terms need only the sum of the alphas, which is the overdispersion parameter itself because the predictions sum to one.

They still cost tape operations, gradient time and, with random effects, every Hessian evaluation, and under NUTS every leapfrog step.

## Measured (sandbox, opal 361e3e9)

A local patch (sandbox branch `claude/opal-milestone-1-engine-validation`, `orchestration/opal-milestone-1/prototypes/engine-validation/dm-zero-cell.patch`; script `scripts/06-task4-zero-cells.R`, output `output/t4-zero-cells.rds`):

| model | likelihood | tape change | gradient time change | objective, relative difference |
| --- | --- | --- | --- | --- |
| io-yft (study model) | DM | -24.3% | -37% | 3e-15 |
| bundled `io_yft_data` | multinomial | -13.8% | -8% | 2e-16 |
| bundled `io_yft_data` | DM (switched) | -25.0% | -39% | 2e-16 |
| WCPO bigeye (`opal_baseline_*`) | multinomial | -22.7% | -20% | 7e-16 |
| WCPO bigeye (`opal_baseline_*`) | DM (switched) | -23.3% | -26% | 6e-16 |
| EPO bigeye (sandbox case study) | multinomial | -11.8% | -10% | 3e-16 |
| NPO swordfish (sandbox case study) | multinomial | -14.6% | 0% (2 ms) | 6e-16 |
| opakapaka | none | -7.0% | 0% (1 ms) | 1e-15 |

Gradients agree to 3e-12 relative or better at the optimum and at a perturbed point.

## Proposal

* Always on for estimation, with no user option (the sandbox patch's `options(opal.skip_zero_cells)` exists only so before and after could be timed in one session). In both composition likelihoods, length and weight, compute the row's log-likelihood from the non-zero cells only, for the multinomial and the Dirichlet-multinomial. The zero pattern is data, so the tape is fixed for a given data set.
* Requirement: it must remain possible to simulate from any opal model and compute OSA residuals for any model, with any OSA method opal offers now or later (tape-based Gaussian methods included). Every build for simulation or OSA therefore uses the full density, with every observation cell on the tape. This change must not narrow either.
* Design: fit with zero cells skipped; `opal_osa()` and opal's simulation path compute from a full-likelihood build at the fitted parameters, inside those functions, with no extra user step and no re-optimisation.

### How the builds work today (opal 361e3e9)

* `opal_osa()` already rebuilds: it calls `opal_rtmb(x, fresh = TRUE)` (`R/opal-residuals.R:256` and `:324`), which reaches `.opal_obj_make_runtime()` (`R/opal-object.R:455`) and makes a new `MakeADFun` from `x$data`. The fitted runtime is not reused. Fixed-effect fits use a closed-form PIT (`R/opal-residuals.R:304`); random-effect fits use `oneStepGeneric` (`:271` for indices, `:325` for compositions). There is no method argument.
* There is no exported simulation function; simulation goes through `opal_rtmb(fit)$simulate()`.
* OSA method refusals: only the Dirichlet-multinomial refuses methods other than `oneStepGeneric` (`R/osa-distributions.R:9`). The multinomial refuses nothing (`R/osa-distributions.R:33-36`).

### Is a guard on the observation class enough?

Measured (sandbox, below): yes for every method that runs today, and not as a design. During `oneStepPredict`'s re-tape RTMB passes an `osa` object, the patch's class guard sees it every time (1114 of 1114 evaluations per method) and keeps the full density. But the initial `opal_rtmb(fresh = TRUE)` build inside `opal_osa()` evaluates the likelihood on plain numbers and takes the shortcut (2228 of 2228 guard calls). A future OSA or simulation path that does not re-tape with a classed object would silently get the reduced density.

Proposed: the shortcut is controlled by the build's purpose, not by the observation class and not by an option. A flag in the runtime data list (default: full density), set to skip zero cells only for estimation builds, in `.opal_runtime_data()` (`R/lambdas.R:136`) or through a `purpose = c("estimate", "diagnose")` argument of `.opal_obj_make_runtime()`. `opal_osa()` and any simulation function build with `"diagnose"`. The class guard stays as a second line of defence. In the stage 1b engine this flag is the purpose argument of #300's tape builder (`"estimation"` or `"full"`), which {{N2}} uses for simulation at the interface; the description of today's builds below is the evidence for the rule. A two-line prototype (switching the shortcut off inside `opal_osa()`'s result builder) took the shortcut from 2228 of 2228 calls to 0 of 2228 (`osa-full-likelihood-scope.patch`).

Cost: `opal_osa()` already makes one fresh build, so this adds no build and no re-optimisation. A full-likelihood build takes 12.7 s on the io-yft study model (11.2 s skipping), 16.9 s on bundled `io_yft_data` with multinomial and 12.7 s with Dirichlet-multinomial compositions (medians of 3, shared container, about ±1 s): the shortcut saves gradient time, not build time.

### Verified in the sandbox

Bundled `io_yft_data`, fixed-effect fits, with three composition settings: Dirichlet-multinomial, multinomial, and multinomial with its near-zero cells (the bundled data has pseudocounts, smallest 1.7e-10, so nothing is exactly zero) set to exactly zero:

| | DM | multinomial | multinomial, exact zeros |
| --- | --- | --- | --- |
| objective, relative difference | 0 | 1.3e-16 | 2.5e-16 |
| gradient at a perturbed point, relative difference | 5e-16 | 5e-16 | 1e-16 |
| `opal_osa()` residuals, max absolute difference | 0 | 0 | 0 |
| simulated data, same seed (`opal_rtmb(fit)$simulate()`) | identical | identical | identical |

The random-effect branch of `opal_osa()` was exercised through `RTMB::oneStepPredict()` on the fresh build, on two rows (78 cells) per method: residuals identical with and without the shortcut for every method that runs. Forced onto the multinomial, `oneStepGaussianOffMode` and `fullGaussian` run; `oneStepGaussian` fails with a NaN gradient with or without the shortcut (pre-existing). On the Dirichlet-multinomial `fullGaussian` fails with a singular matrix with or without it.

A test file for `tests/testthat/` compares the patched row log-likelihood (through `get_length_like()`) with `stats::dmultinom()` and `RTMBdist::ddirmult()` on 18 rows with empty cells and 4 values of the overdispersion parameter: largest relative differences 1.9e-15 and 1.3e-14 (tolerance 1e-12).

Sources: sandbox branch `claude/opal-engine-study-zero-cell`, folder `orchestration/opal-engine-study/z-zero-cell-osa-sim/` (`results.md`, scripts `01`-`07`, outputs, `test-zero-cell-likelihood.R`, `osa-full-likelihood-scope.patch`); the timing table above, branch `claude/opal-milestone-1-engine-validation`, script `06-task4-zero-cells.R`.

## Acceptance

* Objective and gradient equal to the current code to 1e-10 relative on every bundled model and every composition likelihood (multinomial, DM; length and weight), at the stored optimum and at a perturbed point.
* Equality tests of the row log-likelihood against `RTMBdist::ddirmult()` and `stats::dmultinom()` on rows with zero cells.
* The shortcut is set by the build's purpose: estimation builds skip zero cells; `opal_osa()` and simulation builds use the full density. A test checks that the zero cells are on the tape of the build `opal_osa()` uses.
* Tests on bundled models with Dirichlet-multinomial and multinomial compositions (with exact zero cells): `opal_osa()` residuals and `opal_rtmb(fit)$simulate()` output identical with and without the change, for fixed-effect and random-effect fits and every OSA method opal offers.
* The benchmark's smoke timing shows the tape and gradient-time reduction (label `performance-accepted` only if a gate needs it; this is an improvement).
