### Benchmark baseline: when this work would need a refresh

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
