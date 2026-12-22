<!-- Saved 2026-12-18 by the milestone 1 orchestrator from the user's message. Prior design note, written against opal v0.1.5; nothing in it was benchmarked. Context for the conditional engine-options review of #340 Part A. -->

# opal backend feasibility: RTMB vs. Julia vs. Rust

*Prepared for the opal development team, December 2026. Prompted by the FIMS
team's "FIMS Backend Migration: RTMB vs. Julia" comparison.*

## Summary

**Recommendation: keep opal on RTMB.**

- **Julia** is technically feasible but would be a rewrite, not a migration.
  Most of the cost is rebuilding the RTMB/TMB tooling opal depends on
  (Laplace, `sdreport`, OSA residuals, `simulate`, SparseNUTS), not porting
  the population dynamics.
- **Rust** is not feasible at reasonable cost today. It has no mature
  reverse-mode AD and nothing comparable to TMB's Laplace machinery, so a Rust
  backend would mean rebuilding TMB.
- The main argument for Julia in the FIMS document (AD safety: RTMB "silently"
  producing wrong gradients) is largely already addressed in opal by its
  coding conventions and gradient tests.

This assessment is based on a read of the opal repository (v0.1.5) and the
opal-sandbox case studies. Nothing was built or benchmarked for it.

## What opal depends on

opal is about 9,700 lines of R. RTMB is part of opal's design, not just its
engine: the model is plain R code that assessment scientists can read. opal
uses the following RTMB/TMB features:

| Feature | Where in opal |
|---|---|
| `MakeADFun` with `map` and `random` (Laplace approximation) | `R/opal-object.R`, `R/opal-fit.R`, `tests/testthat/test-random-effect-validation.R` |
| `REPORT` / `ADREPORT` + `sdreport` | ~50 `REPORT` calls, 5 `ADREPORT` |
| OSA residuals (`OBS` + `oneStepPredict`) | `R/opal-residuals.R` |
| `simulate` | 4 call sites |
| MCMC via `SparseNUTS::sample_snuts` (uses the TMB object and its sparse Hessian) | `R/opal-mcmc.R` |
| RTMBdist distributions (`ddirmult`, `ddirichlet`) | `R/likelihoods.R` |

Each of these needs its own implementation and validation in any other
language. Porting the population dynamics themselves (`dynamics.R`,
`growth.R`, `selectivity.R`, `likelihoods.R`, about 1,800 lines) is the
smaller job.

### opal already guards against RTMB's AD pitfalls

The FIMS document's main case against RTMB is that a branch on a parameter is
frozen at taping time and that non-overloaded functions can silently lose
derivatives. opal already handles this:

- `posfun()` is smooth (`logspace_add`) rather than an `if` on a parameter.
- `ADoverload("[<-")`, `ADoverload("c")` and `ADoverload("diag<-")` are used
  throughout the model code.
- `tests/testthat/test-model-gradients.R` checks the AD gradient against
  5-point finite differences at perturbed parameter values and flags parameter
  groups whose gradient is identically zero.

These are exactly the checks that catch frozen branches and lost derivatives.
For opal, Julia's AD-safety advantage is therefore mostly theoretical.

## Option 1: Julia

**For**

- ForwardDiff.jl re-evaluates branches at every call, so there is no frozen-tape
  failure mode, and type errors are loud.
- Multiple dispatch is a natural fit for opal's growth (vonB / Richards /
  cessation), selectivity and composition-scheme options.
- MCMC already exists (AdvancedHMC.jl, Turing.jl).

**Against**

- **Laplace and sparse Hessians.** MarginalLogDensities.jl exists but is young
  compared with TMB. Forward-mode AD costs grow with the number of inputs, and
  opal's models are not small: 256 quarterly time steps for IO YFT, ages 0-40
  quarters for EPO BET, plus recruitment deviations as random effects.
- **OSA residuals.** There is no equivalent of `oneStepPredict`; we would write
  and validate our own.
- **SparseNUTS.** Its sparse-metric approach would have to be re-created on
  top of AdvancedHMC.
- **Users and workflow.** opal would stop being "the model is R code you can
  read". Users would need Julia installed, and every new R session pays about
  30 s of start-up. Each parallel worker pays it again (retrospectives,
  likelihood profiles, MCMC chains). CRAN cannot run Julia-dependent tests, and
  we would maintain two dependency lock files (renv and Julia's Manifest).
- **Contributors.** Co-authors and NOAA reviewers who can maintain Julia are
  much scarcer than R users.

**Rough effort:** weeks for the model core; months for the surrounding tooling
to reach parity with RTMB. The parity target would be the opal-sandbox
bridges (IO YFT, EPO BET, SWPO ALB, NPO SWO).

## Option 2: Rust

**For**

- Fast, memory-safe, and can ship as compiled binaries (extendr or savvy, built
  on R-universe so users do not need a Rust toolchain).
- nuts-rs (the sampler behind nutpie) is a solid NUTS implementation.

**Against**

- **Automatic differentiation.** The options are `std::autodiff` (Enzyme;
  nightly compilers only, experimental), `num-dual` (forward mode only), or
  tensor libraries such as burn and candle. The tensor libraries are built for
  machine learning and handle opal's scalar loops over year, season, fishery
  and age badly. None offers sparse Hessians, tape optimisation or a Laplace
  approximation.
- **Everything else from scratch.** Laplace, `sdreport`, OSA residuals and
  `simulate` would all be ours to write and validate.
- **Readability and contributors.** Model code written generically over
  dual-number types is unreadable to most stock assessment scientists. In
  effect this brings back the compiled-language backend that opal was designed
  to avoid, with a smaller AD ecosystem than TMB's C++.

**Where Rust could still help:** a non-AD helper (data preparation, rebinning,
large file I/O) if profiling ever shows R-side time matters. Not the
likelihood itself.

## Comparison at a glance

| | RTMB (current) | Julia | Rust |
|---|---|---|---|
| AD maturity for this problem | Mature (TMB, reverse mode, sparse) | Good forward mode; reverse/sparse maturing | Experimental |
| Laplace / random effects | Built in | MarginalLogDensities.jl (young) | None |
| `sdreport`, OSA, `simulate` | Built in | Must build | Must build |
| MCMC | SparseNUTS | AdvancedHMC / Turing | nuts-rs |
| Model readable by assessment scientists | Yes (plain R) | Mostly | No |
| User install | CRAN package | Julia + ~30 s per-session start-up | Binary via R-universe |
| Contributor pool | Large (R users) | Small | Very small |
| Port effort | None | Weeks (core) + months (tooling) | Effectively rebuilding TMB |

## If speed or scale is the motivation

Measure first. RTMB has its own options:

- Vectorise inner loops over age and fishery to shrink the tape.
- Use `TapeConfig`.
- Move a hot section into a TMB atomic function or a small C++ piece while
  keeping the rest of the model in R.

If spatial or multi-region opal is the long-term driver, build a small Julia
prototype of one dynamics module plus Laplace and test it against RTMB on the
largest random-effects case before committing. Suggested go/no-go gates for
any alternative backend:

1. Matches RTMB results to about 1e-8 on all opal-sandbox case studies.
2. Laplace marginal likelihood correct and competitive in time and memory on
   the largest random-effects model.
3. Equivalents of `sdreport`, OSA residuals, `simulate` and SparseNUTS, each
   validated against RTMB.
4. Install and cold-start times measured on NOAA laptops and on HPC with
   parallel workers.
5. Reviewed by someone fluent in the target language who did not write it.
