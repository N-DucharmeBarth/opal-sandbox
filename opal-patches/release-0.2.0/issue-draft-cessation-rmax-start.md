`get_parameters()` initialises cessation growth's `log_rmax` as `log((L2 - L1) / (A2 - A1))` (`R/parameters.R`, around line 56) without checking its inputs. With `A1 == A2` the start is `Inf`; with `A2 < A1` or `L2 < L1` it is `NaN`, and the failure surfaces later and far from the cause. Nothing else in `R/` validates `A1 < A2` for this path. Bundled and example data are unaffected (A1 = 1, A2 > A1); only custom ages or lengths trigger it.

Found by the Copilot re-review of #218 (comment on `R/parameters.R:56`).

**Proposed fix:** after computing the slope, stop when it is not finite or not positive, e.g. "Cessation growth needs A2 > A1 and L2 > L1 to initialise log_rmax; supply log_rmax explicitly.", with a test for each case.
