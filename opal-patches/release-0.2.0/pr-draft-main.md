# opal 0.2.0

## Breaking: scientific model contract v6

`main` (0.1.1) uses `opal_model_contract_v5`; this release uses
`opal_model_contract_v6` (changed in 0.1.3, #155: reported multinomial
`lp_lf` / `lp_wf` now use fractional counts unrounded). **Fits saved under v5
must be refitted or rebuilt before reading with the new contract**; their
estimates will not change. Nothing else in 0.2.0 changes the contract.

## Issues and changes since 0.1.1

Detailed entries are in `NEWS.md` (0.1.2-0.1.5); version and NEWS summary
prepared in #217.

- Fitting API: `opal_fit(verbose =, start =, newton_steps =)` (#195, #193,
  #178), `opal_jitter()` (#193), `opal_multistart()` (#194),
  `opal_attach_fit(diagnostics =)` (#181).
- Phased estimation: `opal_obj(phases =)` / `opal_update(phases =)` (#185),
  phased fitting (#186, #187), `opal_phases()` (#188).
- `opal_compare()`, `opal_phase_records()`, `opal_par_index()` (#213);
  optimisation diagnostics on the fit (#182, #183); `chol()` -> `eigen()`
  fallback (#200).
- Articles: Phased Estimation (#188), IO yellowfin multiple minima (#192),
  Opakapaka second minimum (#199).
- Environment: R 4.6.2 and portable object checksums (#170); atomic matrix
  products in composition likelihoods, RTMB >= 2.0 (#172); benchmark
  workflows (#163, #174, #177).
- 0.1.2: alternative growth curves and SD-linear growth variability; 0.1.1
  and earlier history unchanged.

## What changes for `main`

- The release pkgdown site is deployed from `main` (`/opal/dev/` keeps
  building from `dev`).
- Scheduled workflows start on `main`, including the weekly development
  report (posts to the "Weekly Development Reports" Discussion; Discussions
  are enabled and the discussion exists).
- The Copilot setup workflow is read from `main`; after merging, run the
  manual setup and check a dev-based Copilot task restores the cache.

## Numerical impact

Default fitting behaviour is unchanged by the roadmap PRs; the v5 -> v6
contract change is the only one affecting saved objects.

- [ ] No change to model output
- [x] Changes model output (described above)
