For composition rows whose tail bins are pooled with `minbin` / `maxbin`, the pooled tail boundaries are dropped when the rows are built for plotting (`.opal_composition_rows()`, used by `plot_composition()` and the posterior/composition diagnostics in `R/opal-posterior.R`). The plotted bin edges and midpoints, and any density scaling by bin width, then use the unpooled bins.

Example from the review: original edges 0, 2, 4, 6, 8 with bins 2-3 kept (bin 1 pooled into the lower tail, bin 4 into the upper tail) should give bins [0, 4] and [4, 8], but they plot as [2, 4] and [4, 6], and a density divides by 2 instead of 4.

Found by the Copilot review of #218 (`R/opal-posterior.R`, around line 113).

**Proposed fix:** carry the pooled boundaries through the composition scheme and the legacy row metadata, use them for plotted edges/midpoints and any width-based scaling, and add a test with pooled tails. Likelihoods are not affected (plots and derived densities only); to be confirmed while fixing.
