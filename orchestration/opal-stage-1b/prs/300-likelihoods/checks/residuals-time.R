suppressMessages(devtools::load_all("op", quiet = TRUE, helpers = FALSE)); setwd("op/tests/testthat")
for (f in list.files(".", "^helper.*R$")) source(f)
for (model in c("opakapaka", "io_yft")) {
  e <- walk_both(walk_config(model))$e
  e$random <- intersect(c("rdev_y", "rec_dev", "rdev"), names(e$parameters)); cat(model, "random", e$random, length(unlist(e$parameters[e$random])), "\n")
  d <- suppressWarnings(suppressMessages(.opal_residual_data(e$composition_records, e$comp_obs)))
  keep <- d$records$distribution == "multinomial"; cat("records", table(d$records$distribution), "residuals", sum(d$table$drawn), "\n")
  e$composition_records <- d$records; e$comp_obs <- d$comp_obs
  t <- system.time(o <- .opal_engine_object(e, .opal_engine_objective, e$parameters, silent = TRUE))[3]
  t1 <- system.time(v <- o$fn())[3]; t2 <- system.time(for (i in 1:5) o$fn(o$par * (1 + 1e-9 * i)))[3] / 5
  cat("build", t, "first Laplace", t1, "warm Laplace", t2, "value", v, "\n")
  cells <- d$table$cell[d$table$drawn]; cells <- cells[round(quantile(seq_along(cells), c(0.5, 0.52, 0.54)))]
  for (k in list(cells[1], cells)) { s <- system.time(r <- try(.opal_predict_counts(o, k, integer(), max(d$records$n))))[3]; cat("call for", length(k), "residuals:", s, "s\n"); print(r) }
}
