# IO yellowfin minima 1/2: multi-start generator and reproducible fits

Sub-issue of #<io yft multiple minima>, which has the problem statement and
the evidence from #170. Depends on the multi-start issue (J1, J2).

## Change

- [ ] `data-raw/generate-io-yft-fits.R`: for AGE, AGE-SF and AGE-SF-NP,
      `opal_multistart()` from SS3's solution, AGE's estimates (AGE-SF and
      AGE-SF-NP), the stored optimum, and N `opal_jitter()` starts on
      `log_B0` and the free selectivity parameters (fixed seed). LEN keeps
      its single start unless it shows a second minimum. Each step stores
      the lowest-NLL converged fit, attached to its canonical object; the
      next step's canonical starting values come from that fit.
- [ ] `io_yft_fit_polished()` (`data-raw/io-yft-setup.R`): take a `start`,
      or move its polish into the `opal_multistart()` call; the AGE-SF-NP
      hold-and-refit steps stay as they are.
- [ ] `summarise`: B0, terminal depletion and the weighted likelihood
      components per start.
- [ ] Save the multi-start `table` and `minima` of each model, and one
      optimum (`opt$par`) per minimum, as a small `.rds` under
      `inst/extdata/` (or inside the vignette cache), for Y2.
- [ ] Regenerate `io_yft_age_sf_fit.rds`, `io_yft_bridge.rds` and
      `io_yft_vignette_cache.rds` from the stored minimum. Keep
      `OPAL_REBUILD_FROM` for report-only changes.
- [ ] Run on a hosted runner with one thread through a temporary
      push-triggered workflow (as in #170); commit the generated files
      (`--binary` in any patch series), not the workflow.
- [ ] NEWS (data change: stored IO YFT fit regenerated, or confirmed
      unchanged).

## Acceptance

- [ ] From scratch on current R, the generator reproduces the committed
      AGE-SF objective within 1e-6, or a lower one; a lower one is reported
      and the files updated.
- [ ] The bridge table is consistent with the minimum stored.
- [ ] Every minimum found is in the saved tables with its NLL, gradient,
      Hessian status, B0 and terminal depletion.
- [ ] `data/io_yft_*.rda` unchanged, so no benchmark baseline refresh
      (otherwise follow the parent issue's refresh steps in this PR).
