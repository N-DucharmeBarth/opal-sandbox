# IO yellowfin minima 2/2: multiple-minima section in the article

Sub-issue of #<io yft multiple minima>. Depends on Y1. No refitting: every
figure comes from Y1's saved optima, reported once in the cache generator.

## Change

- [ ] `data-raw/generate-io-yft-vignette-cache.R`: from each saved minimum's
      `opt$par`, report (no optimisation) spawning biomass and static
      depletion, recruitment deviations, selectivity at age by fishery and
      the weighted likelihood components, and add them with the multi-start
      tables to `io_yft_vignette_cache.rds`.
- [ ] `vignettes/io-yft-ss3-comparison.qmd`: a multiple-minima section
      (after "How we got here"): where the starts end up, how each minimum
      compares with SS3 and with the truth, what separates them. Figures:
  - objective against B0 across all starts, coloured by minimum;
  - spawning biomass and static depletion by minimum, against SS3 and the
    truth;
  - recruitment deviations by minimum;
  - differences in the weighted likelihood components between minima;
  - selectivity at age by fishery, by minimum.
- [ ] Update any article text that describes the bridge or the stored
      minimum so it matches Y1's result.

## Acceptance

- [ ] The section renders from the cache (pkgdown on the PR).
- [ ] The article text is consistent with the bridge table and the stored
      minimum.
