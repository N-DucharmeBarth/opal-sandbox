a <- commandArgs(TRUE); .libPaths(c(a[1], .libPaths()))
library(testthat)
td <- a[2]
file.copy(a[3], file.path(td, "test-zz-discrim.R"), overwrite = TRUE)
r <- as.data.frame(test_dir(td, filter = "random-effect-validation|zz-discrim", package = "opal",
  load_package = "installed", reporter = "silent", stop_on_failure = FALSE))
print(r[, c("file", "test", "nb", "failed", "error", "real")], right = FALSE)
