# Review 4: opal_data_weights() on a fit with random effects (the new
# objective guard). Run: OPAL_DIR=<opal checkout> Rscript --no-init-file review4-random.R
pkgload::load_all(Sys.getenv("OPAL_DIR"), quiet = TRUE)
library(testthat)
for (f in list.files(file.path(Sys.getenv("OPAL_DIR"), "tests/testthat"), "^helper", full.names = TRUE))
  sys.source(f, globalenv())
for (random in c(FALSE, TRUE)) {
  x <- small_opal_object(random = random)
  fit <- suppressWarnings(suppressMessages(opal_fit(x, check = FALSE)))
  cat("random =", random, " objective", fit$fit$opt$objective, "\n")
  r <- tryCatch({w <- opal_data_weights(fit); print(w); "ok"},
                error = function(e) paste("ERROR:", conditionMessage(e)))
  cat(r, "\n\n")
}
