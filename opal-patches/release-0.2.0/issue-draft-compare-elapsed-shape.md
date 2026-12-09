`opal_attach_fit()` accepts `diagnostics = list(optimisation = list(elapsed = <numeric>))`, but `opal_compare()` (default call) and `opal_phase_records()` read `o$elapsed$build` and `o$elapsed$total` (`R/opal-compare.R`, around lines 72-73 and 323). On an atomic `elapsed` vector `$` errors. Fits from `opal_fit()` store `elapsed` as `list(build, passes, total)` and are unaffected; only hand-built fits hit this.

Found by the Copilot re-review of #218 (comment anchored on `man/opal_compare.Rd:62`).

**Proposed fix:** either validate the shape of `elapsed` in `opal_attach_fit()`, or read it through a small helper that returns `NA_real_` when `elapsed` is not a list (e.g. `.opal_elapsed(o, "total")`), with a test using a hand-built fit with numeric `elapsed`.
