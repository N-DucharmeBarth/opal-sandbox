Composition likelihoods: skip zero-count cells (same objective, smaller tape)

Part of milestone "Stage 1b: new engine" (or a 0.2.x maintenance release; no model change). Found by the engine study for #340 Part A.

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

* Always on, with no option (no `options(opal.skip_zero_cells)` switch: the sandbox patch has one only so before and after could be timed in one session). In both composition likelihoods, length and weight, compute the row's log-likelihood from the non-zero cells only, for the multinomial and the Dirichlet-multinomial. The zero pattern is data, so the tape is fixed for a given data set.
* The one exception: keep the full evaluation when the observation vector is used as a random variable, for one-step-ahead residuals (`osa` class) and simulation (`simref` class). The patch guards on the class of the observation vector.

## Constraint

The zero cells are not on the tape. Tape-based Gaussian OSA methods (`fullGaussian`, `oneStepGaussian`) therefore cannot be used on compositions. opal already refuses them for the Dirichlet-multinomial; [TO VERIFY: whether it also refuses them for the multinomial] any future OSA change must keep that refusal.

## Acceptance

* Objective and gradient equal to the current code to 1e-10 relative on every bundled model and every composition likelihood (multinomial, DM; length and weight), at the stored optimum and at a perturbed point.
* A test of equality against `RTMBdist::ddirmult()` and the multinomial density (`dmultinom()`) on rows with zero cells.
* `opal_residuals()` (OSA) and opal's simulation path give identical results with and without the change, on a bundled model with DM compositions and one with multinomial compositions.
* The benchmark's smoke timing shows the tape and gradient-time reduction (label `performance-accepted` only if a gate needs it; this is an improvement).
