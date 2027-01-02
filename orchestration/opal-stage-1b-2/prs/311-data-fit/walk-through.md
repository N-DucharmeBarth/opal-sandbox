# Walk-through: see the fit to the data on the new engine (#311 part 1, #389)

- **What:** three tables of observed and expected values (compositions, indices, mean sizes) and the plots that draw them:
  `plot_composition()`, `plot_cpue()` and the new `plot_mean_size()`. The plots work on both engines.
- **Why:** on the new engine a user could judge a fit only by its objective. Expected lengths could not be had at all.
- **New to the eye:** the samples of a fleet are added at first (`by = "sample"` for each); each index has its own scale; the mean
  length over time shows a misfit that the sum hides.
- **Not:** the stock plots and tables (part 2), the parameter table and report (part 3), values from MCMC draws (part 2).
  No number of any model changes.
- **Checked:** every expected value of three bundled models against 0.2.0's engine (equal to rounding); by hand on a small
  model, for all three likelihoods; the standard deviations against simulated samples; 34 deliberate errors, all noticed.
- **Could go wrong:** code that reads `plot_composition(x)$data` now gets sums. The bars do not have the uncertainty of the
  estimates in them, and those of `plot_cpue()` are longer than before (95% and not one SD).
- **Seen on the way:** in `io_yft`, 69 of 1,114 samples are compared with a flat composition, because their fleet has no catch in
  that step (0.2.0's rule, which the setup warns of). `plot_mean_size()` draws them as crosses, and the sum leaves them out. The default preset does not do it.
- **Docs:** help with examples, both specifications, two articles, NEWS in the draft.

Pictures here: `composition-opakapaka.png`, `composition-opakapaka-samples.png`, `index-opakapaka.png`,
`mean-size-opakapaka.png`, `mean-size-io-yft-quarterly.png`, `mean-size-io-yft-15-fleets.png`, and `-quantiles` of two of them.
