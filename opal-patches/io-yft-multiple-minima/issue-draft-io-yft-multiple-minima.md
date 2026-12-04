# IO yellowfin: multiple minima of AGE-SF and a reproducible fit generator

## Context

Depends on the multi-start issue (#<multi-start>): the generator uses
`opal_fit(start = )`, `opal_jitter()` and `opal_multistart()`. Independent
of #178, the optimisation diagnostics and phased estimation issues
(`io_yft_fit_polished()` already polishes with its own Newton steps; it can
switch to `opal_fit(newton_steps = )` later).

## Problem

While moving the environment to R 4.6.2 (#170), the from-scratch refit of the
IO yellowfin models landed in a different minimum. Under R 4.6.2, `nlminb()`
takes a different path from AGE's estimates and stops at a second local
optimum of AGE-SF. That optimum is larger in stock size and nearly matches
SS3, but its likelihood is worse:

| | opal NLL | B0 (M t) | Terminal depletion |
| --- | --- | --- | --- |
| AGE-SF, committed (R 4.5.2) | **15601.99** | 4.10 | 0.364 |
| AGE-SF, from scratch under R 4.6.2 | 15625.36 | 4.62 | 0.398 |
| SS3 | (15932.18 at SS3's parameters, not refitted) | 4.66 | 0.399 |
| Simulation truth | | 3.93 | 0.468 |

**How the second optimum differs:**
- Its NLL is 23.4 higher. Length compositions account for +10.7 and priors
  for +14.1. The index, size compositions and recruitment are slightly better
  (−0.3, −0.8, −0.3).
- The two optima differ mainly in stock scale. Recruitment deviations are
  nearly identical, and selectivity differs only in fisheries 8, 11, 12 and 13.
- Its spawning biomass and depletion trajectories nearly overlay SS3's.

**Earlier links in the bridge:**
- AGE also moved (B0 +12%), and AGE-SF starts from AGE's estimates.
- AGE-SF-NP moved B0 +5%.
- LEN did not move.

**Previously documented:** the generator already notes that AGE-SF-NP, started
from SS3's solution, "stops at a different, worse optimum with a larger
stock".

**What #170 does:** it keeps the committed, lower-NLL fits, rebuilt with
`OPAL_REBUILD_FROM`, along with the R 4.5.2 bridge table. As a result,
`data-raw/generate-io-yft-fits.R` run from scratch on R ≥ 4.6.2 no longer
reproduces `inst/extdata/io_yft_age_sf_fit.rds`, `io_yft_bridge.rds` or the
vignette cache.

## Proposal

1. **Reproducible generator.** Make the IO YFT fits multi-start and keep the
   lowest-NLL converged fit. The committed files are then reproducible from
   scratch on any R version, whatever path the optimizer takes.
2. **Article section.** Add a section to
   `vignettes/io-yft-ss3-comparison.qmd` on the multiple minima. It should
   show where fits from different starts end up, how each minimum compares
   with SS3 and with the truth, and what separates them: likelihood
   components, B0 and depletion, selectivity. This is a property of the
   model and data, and useful context for the opal-vs-SS3 comparison.

## Suggested approach

- **Starts:** for AGE, AGE-SF and AGE-SF-NP, fit from:
  - SS3's solution;
  - AGE's estimates (the current path);
  - the stored optimum;
  - N jittered starts from `opal_jitter()`, for example on `log_B0` and the
    free selectivity parameters.

  All starts are vectors in the canonical object's `obj$par` space, fitted
  with `opal_multistart()` (`io_yft_fit_polished()` gains a `start`
  argument, or its polish moves into the `opal_multistart()` call), so the
  stored fit is attached to the canonical object and its `parameters` stay
  those the generator defines.
- **What to record per start:** NLL, max gradient, positive-definite Hessian,
  B0, terminal depletion, and the weighted likelihood components (via
  `summarise`).
- **Grouping:** `opal_multistart()` groups end points into minima by NLL
  and B0 (within a tolerance) and counts the starts reaching each.
- **Generator** (`data-raw/generate-io-yft-fits.R`): store the lowest-NLL
  converged fit and use it for the bridge. Keep `OPAL_REBUILD_FROM` for
  report-only changes. AGE-SF and AGE-SF-NP start from AGE's estimates, so
  the canonical starting values of each step are those of the minimum the
  previous step stores.
- **Cache:** store the multi-start table and per-minimum trajectories,
  selectivity and components in `inst/extdata/io_yft_vignette_cache.rds`, so
  the article renders without refitting.
- **Run time:** the generator already takes about 45 min, so run the
  multi-start fits on a hosted runner with one thread. Use a temporary
  push-triggered workflow, as in #170.

## Figures

The review plots from #170 are a starting point:
- objective against B0 across all starts, coloured by minimum;
- spawning biomass and static depletion by minimum, against SS3 and the
  truth;
- recruitment deviations by minimum;
- differences in the weighted likelihood components between minima;
- selectivity at age by fishery, by minimum.

## Acceptance

- [ ] From scratch on current R, the generator reproduces the committed
      AGE-SF objective within 1e-6, or a lower one; a lower one is reported
      and the files updated.
- [ ] The article has a multiple-minima section that renders from the cache.
- [ ] The bridge table and the article text are consistent with the minimum
      the generator stores.
- [ ] Every minimum found is reported with its NLL, gradient, Hessian status,
      B0 and terminal depletion.

## Benchmark baseline: when this work would need a refresh

The IO yellowfin benchmark cases (`io_yft_makeadfun`, `io_yft_fn`,
`io_yft_gr`, `io_yft_trajectory`, `io_yft_fit_evals`) build the model from the
package datasets `io_yft_data`, `io_yft_parameters` and `io_yft_map`
(`benchmark_inputs()` in `tests/testthat/helper-benchmark.R`). They do not read
the stored fits, the bridge or the vignette cache. So, as proposed here:

* **No refresh needed** if this issue changes only
  `data-raw/generate-io-yft-fits.R`, `inst/extdata/io_yft_age_sf_fit.rds`,
  `io_yft_bridge.rds`, `io_yft_vignette_cache.rds` and the article. Storing a
  different (lower-NLL) minimum does not change any benchmark measurement.
* **Refresh needed** if any of `data/io_yft_data.rda`,
  `data/io_yft_parameters.rda` or `data/io_yft_map.rda` changes, for example
  to start the model from the stored optimum. Then, in the same PR:
  1. Regenerate the replay trajectory:
     `Rscript dev/update-benchmark-trajectories.R io_yft`. Without this the
     benchmarks stop with "Benchmark trajectory inputs changed", because
     `tests/testthat/_benchmark/trajectories/io_yft.rds` stores the inputs it
     was recorded from.
  2. Dispatch `benchmark.yaml` on the PR branch with
     `-f update_baseline=true -f timing_profile=smoke`, then combine its
     `benchmark-memory` and `benchmark-instructions` artifacts with
     `dev/combine-benchmark-baseline.R` (`CONTRIBUTING.md`, "Performance
     benchmarks"), as for #172 and #174. Review the IO YFT rows: new starting
     values change the instruction counts, allocations and fit counts of the
     IO YFT cases.

Peak RSS of the IO YFT cases varies by about ±10% between hosted runners
(#177), so a refreshed `peak_rss_bytes` value reflects the runner as much as
the change; once #177 is merged the committed-baseline comparison of peak RSS allows
+20%.

## Out of scope

- Changing priors, lambdas or model structure to favour one minimum.
- The BET benchmark baseline model. Its odd early trajectory comes from its
  inputs.

## Sub-issues

- [ ] Y1. IO yellowfin minima 1/2: multi-start generator and reproducible fits
- [ ] Y2. IO yellowfin minima 2/2: multiple-minima section in the article
