# opal's testthat suite against an installed copy (OPAL_LIB), default (fast) tests only; writes per-file results.
# Usage: OPAL_LIB=... [TEST_FILTER=regex] R --no-init-file -f 07-run-tests.R
.libPaths(c(Sys.getenv("OPAL_LIB"), .libPaths()))
suppressPackageStartupMessages({library(testthat); library(opal)})
flt <- Sys.getenv("TEST_FILTER", ""); setwd("/home/user/work-b/opal/tests/testthat")
res <- test_dir(".", package = "opal", load_package = "installed", reporter = "silent", stop_on_failure = FALSE,
                filter = if (nzchar(flt)) flt else NULL)
d <- as.data.frame(res)
out <- aggregate(cbind(failed, skipped = as.integer(skipped), error = as.integer(error), nb, real) ~ file, d, sum)
write.csv(out, file.path("/home/user/wt-b/orchestration/opal-engine-study/b-engine-bugs/output", paste0("07-tests-", basename(Sys.getenv("OPAL_LIB")), if (nzchar(flt)) paste0("-", Sys.getenv("TAG", "filtered")), ".csv")), row.names = FALSE)
bad <- out[out$failed > 0 | out$error > 0, ]; cat("files:", nrow(out), " tests:", nrow(d), " time:", sum(d$real), "\n"); print(bad)
for (i in which(d$failed > 0 | d$error)) { cat("\n###", d$file[i], "|", d$test[i], "\n"); for (r in res[[i]]$results) if (!inherits(r, "expectation_success") && !inherits(r, "expectation_skip")) cat(substr(conditionMessage(r), 1, 600), "\n") }
