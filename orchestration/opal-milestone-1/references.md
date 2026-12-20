# References suggested by the project lead (2026-12-20)

For stage 1b: MCMC without bounds (engine draft 4), the infeasible-catch penalty scale (#351, decision 4 of 2026-12-20), and estimating sigma_R (engine report §5.3).

## Kim, K.-H. (2026). Parameterisation and feasibility treatment in a Bayesian stock assessment model fitted with Hamiltonian Monte Carlo. Fisheries Research. doi:10.1016/j.fishres.2026.107890 (published November 2026; preprint SSRN 6636674)

Not read. The publisher (ScienceDirect) and SSRN block automated readers, and Crossref and OpenAlex carry no abstract. From the title alone, it covers exactly the #351 penalty-scale question and MCMC without bounds: how infeasible states (e.g. catch above what the stock can supply) are treated under HMC/NUTS, and how the parametrisation affects sampling. **Needs the PDF from the user.** Read it before #351's penalty scale is settled and before draft 4 is posted.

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
