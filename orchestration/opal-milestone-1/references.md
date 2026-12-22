# References suggested by the project lead (2026-12-20)

For stage 1b: MCMC without bounds (engine draft 4), the infeasible-catch penalty scale (#351, decision 4 of 2026-12-20), and estimating sigma_R (engine report §5.3).

## Kim, K. (2026). Parameterisation and feasibility treatment in a Bayesian stock assessment model fitted with Hamiltonian Monte Carlo. Fisheries Research 303, 107890. doi:10.1016/j.fishres.2026.107890 (read from the PDF the user supplied; code github.com/kyuhank/bayesian-state-space-hmc)

* Setting: a Bayesian state-space surplus production model in which observed catch is removed directly from latent biomass, so biomass must stay positive and large enough for the catch. Eight variants cross centred and non-centred parametrisations with four feasibility treatments, all fitted with NUTS (10 chains). Checks: realised-prior (prior-only) runs, simulation-based calibration (SBC), divergences, treedepth saturation and ESS.
* The four treatments:
  * `if`: a hard catch cap, plus a catch-deviation penalty;
  * `fmax`: a hard floor (epsilon = 1e-4) on relative biomass, after Best and Punt (2020);
  * `soft`: a smooth catch cap, `log C~ = -(1/s) log(exp(-s log C) + exp(-s log(alpha B)))` with s = 50, plus a softplus floor;
  * `soft2`: keeps the observed catch and adds a smooth excess-harvest term `e_t = (1/s_H) log(1 + exp(s_H (H_t - H_max)))` with H_max = 0.999 and s_H = 50, plus a zero-centred normal penalty on e_t with sigma_H = 0.01, plus the softplus floor.
* Findings:
  * The centred smooth variants (`soft`, `soft2`) were the most stable across the prior-only runs, SBC and sampler diagnostics; `soft2` gave divergences in 1.6% of fits, `soft` in 0%.
  * The hard rules gave more divergences and larger SBC departures, especially in terminal biomass and harvest-rate summaries.
  * The non-centred parametrisation gave no consistent advantage. The same feasibility rule behaved differently under the two parametrisations, so "feasibility treatment and parameterisation need to be assessed together".
  * A large ESS did not coincide with good calibration, and R-hat was less discriminating than divergences or treedepth.
  * "Feasibility formulations also need to be checked when models first developed in ADMB or TMB for optimisation-based inference are fitted with NUTS through adnuts or tmbstan ... Even when those models use smooth approximations or penalties rather than discontinuous conditional rules ..."
* What it means for opal:
  1. **#351 (cap and penalty scale).** opal's scalar cap is the same design as `soft2`: catch is kept as data, a smooth hinge acts near a maximum harvest rate, and a quadratic penalty applies to the excess. The prototype uses `sum(excess^2)/0.001`; `soft2`'s normal penalty with sigma_H = 0.01 is `excess^2/(2e-4)`, about 5 times stronger. `soft2`'s H_max = 0.999 is close to the prototype's slack threshold (about 0.96). Recommendation for the #351 MCMC acceptance test (decision 4 of 2026-12-20): use Kim's checks, not divergences alone. That means a prior-only run, SBC on a small model (opakapaka), and divergence and treedepth counts, comparing at least two penalty scales (the prototype's and sigma_H = 0.01).
  2. **MCMC without bounds (draft 4).** This is evidence that hard rules (posfun-style kinks, bounds) harm NUTS, and that smooth formulations should be checked by SBC, not only by R-hat and ESS.
  3. **Deviation map (N1).** Whether the recruitment deviations are centred or non-centred is a choice to test together with the cap under NUTS, not to decide on general grounds.

## Kim, K. and Neubauer, P. (2025). Examining potential biases through prior predictive checks: prior mis-specifications and their impact on Bayesian stock assessments. Fisheries Research 288, 107405 (read from the PDF the user supplied; data doi:10.5281/zenodo.14219978)

* Three models of increasing complexity are fitted to South Atlantic albacore: a surplus production model, a surplus production model with explicit harvest rates (the reparametrisation of Best and Punt 2020) and an age-structured production model.
* Two common prior mis-specifications:
  * **(a) Implicit prior adjustment.** The model structure silently truncates the prior to avoid negative biomass, so the prior actually used (the "realised prior") differs from the stated one. The realised prior is estimated by sampling from the priors, simulating, and keeping draws whose biomass stays positive.
  * **(b) Uniform priors with bounded support** (e.g. on harvest rates or log R0). Meant to be uninformative, they can be highly informative for derived quantities such as stock status.

  Also, a correlated prior (on r and B0) can restrict stock status even when its marginals match.
* Recommendation: "routinely conducting prior predictive checks to identify and correct unintended interactions between the likelihood and implicit information in joint priors", with priors encoded via the prior predictive of quantities directly linked to the likelihood.
* What it means for opal:
  1. **Prior sampling and pushforward (draft 7).** This is the method draft 7 asks for: sample priors, push them through the dynamics, compare the initial prior with the realised prior, and inspect derived quantities (depletion, F/F_MSY). The cap (#351) and any feasibility rule implicitly adjust the prior, so the prior predictive must run the same model code as the fit, cap included.
  2. It argues against bounded uniform priors as defaults for scale or harvest parameters (proper priors principle; draft 4).

## Kim, K.-H., Sibanda, N., Arnold, R. and A'mar, T. (2024). Enhancing data-limited assessments with random effects: a case study on Korea chub mackerel (Scomber japonicus). CJFAS. doi:10.1139/cjfas-2023-0358 (preprint arXiv:2312.01646; read from the preprint)

* State-space length-based age-structured models in TMB (Laplace). F follows a log random walk, with catch from the Baranov equation; catch is fitted, not conditioned on.
* Main point for opal: process and observation SDs are near non-identifiable, giving boundary estimates and a flat likelihood near 0. They add a **gamma(shape psi = 2, rate lambda -> 0; lambda = 1e-10) penalty on each observation SD**, the non-degenerate estimator of Chung et al. (2013): "This choice of psi = 2 ensures positive estimates ... as lambda approaches zero, the gamma distribution function exhibits a positive constant derivative at zero, allowing the likelihood to dominate even in the presence of strong curvature near zero." This enabled "the simultaneous estimation of both process and observation error variances with minimal bias".
* Caveats they report:
  * a small positive bias in SDs, negligible unless the true SD is near 0 (checked by parametric bootstrap);
  * AIC becomes unreliable across models with different numbers of penalty terms;
  * treating the penalties as priors with the SDs as random effects (as in WHAM) failed to converge in their attempts.
* Model checking: they use a sequence of checks (convergence, OSA residuals, retrospective, simulation self-test) to reject models; only models that pass all are compared. This is consistent with opal's diagnostics-forward stance.
* Relevance:
  * (a) The WCPO bigeye failure with sigma_R estimated (report §5.3): a boundary-avoiding gamma(2, ~0) penalty on sigma_R is a cheap candidate to test alongside the deviation window (N1b).
  * (b) For MCMC, the same form is a weakly informative proper prior (Chung et al. 2013; Gelman et al. 2020), which fits the "proper priors" principle (engine draft 7).
  * (c) Not about catch-conditioned F or infeasible-catch penalties.
