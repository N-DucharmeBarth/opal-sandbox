## Breaking: fits saved under scientific model contract v5 must be refitted

opal 0.2.0 uses `opal_model_contract_v6` (0.1.1 used v5; changed in 0.1.3,
#155). Fits saved under v5 must be refitted or rebuilt before reading; their
estimates will not change.

## Highlights since 0.1.1

- Fitting: `opal_fit(verbose =, start =, newton_steps =)`, `opal_jitter()`,
  `opal_multistart()`.
- Phased estimation: `opal_obj(phases =)`, `opal_phases()`, phase-by-phase
  fitting, including random-effect models.
- `opal_compare()`, `opal_phase_records()`, `opal_par_index()`; optimisation
  diagnostics stored on the fit; `chol()` -> `eigen()` fallback.
- New articles: Phased Estimation, IO yellowfin multiple minima, Opakapaka
  second minimum.
- Development environment: R 4.6.2.
- Fixes from the release review (#219, #223): saved profiles across R
  versions, `opal_mcmc()` workers (`opal_globals()`), `opal_par_index()` with
  empty parameter blocks, sensitivity-grid checkpoints with phases, and
  `opal_profile()` with `prior_mapped_only` priors and phase plans.

Full details: `NEWS.md` (0.1.2-0.1.5 and 0.2.0).
