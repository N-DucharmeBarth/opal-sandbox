# Adds the rows of the new engine's cases to opal's committed benchmark baseline: memory rows from a
# hosted memory job in update mode, the instruction counts of all cases from a hosted instructions job.
# Rscript --no-init-file merge-baseline.R <opal> <memory baseline.rds> <instructions.rds> <run url>
a <- commandArgs(TRUE); Sys.setenv(OPAL_BENCHMARK_ROOT = a[1])
source(file.path(a[1], "tests/testthat/helper-benchmark.R"))
path <- file.path(a[1], "tests/testthat/_benchmark/baseline.rds")
old <- readRDS(path); run <- readRDS(a[2])
new <- run$results[run$results$case %in% benchmark_walk_cases(), ]
kept <- old$results[!(old$results$case %in% benchmark_walk_cases()), ]
run$metadata$cases <- unique(new$case); run$metadata$opaka_count_measurement <- NULL
metadata <- benchmark_updated_metadata(old$metadata, run$metadata, subset = TRUE)
metadata$hosted_artifacts <- unique(c(old$metadata$hosted_artifacts, a[4]))
merged <- benchmark_merge_instructions(rbind(kept, new[names(kept)]), metadata, readRDS(a[3]),
  list(artifact = basename(a[3]), md5 = unname(tools::md5sum(a[3])), run_url = a[4]))
benchmark_check_baseline(merged$results)
same <- merge(old$results, merged$results, by = c("case", "metric"))
stopifnot(all(same$value.x == same$value.y | same$metric == "instructions"))
saveRDS(merged, path, version = 3); cat(nrow(old$results), "->", nrow(merged$results), "rows\n")
