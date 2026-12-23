# Review 4: the at-bound flag by position, with maps whose level order is
# not the fleet order, and an unused level.
# Run: OPAL_DIR=<opal checkout> Rscript --no-init-file review4-bounds.R
pkgload::load_all(Sys.getenv("OPAL_DIR"), quiet = TRUE)
fit_bound <- function(map_tau, upper) {
  inputs <- opal_example_inputs("Dirichlet-multinomial")
  map <- inputs$map
  map$log_lf_tau <- map_tau
  inputs$parameters$log_lf_tau <- rep(-1, length(inputs$parameters$log_lf_tau))
  b <- suppressMessages(opal_build(opal_obj(inputs$data, inputs$parameters, map)))$bounds
  i <- grep("^log_lf_tau", names(b$upper))
  b$upper[i] <- upper
  obj <- opal_obj(inputs$data, inputs$parameters, map, bounds = b)
  suppressWarnings(suppressMessages(opal_fit(obj, newton_steps = 0L, check = FALSE)))
}
report <- function(label, map_tau, upper) {
  r <- tryCatch({
    fit <- fit_bound(map_tau, upper)
    p <- fit$fit$opt$par; k <- grep("^log_lf_tau", names(p))
    w <- opal_data_weights(fit)
    lf <- w[w$component == "length_composition", ]
    sprintf("par %s | upper %s | log theta %s | at_bound %s",
            paste(round(p[k], 3), collapse = ","),
            paste(round(fit$bounds$upper[k], 3), collapse = ","),
            paste(round(log(lf$theta), 3), collapse = ","), paste(lf$theta_at_bound, collapse = ","))
  }, error = function(e) paste("ERROR:", conditionMessage(e)))
  cat(sprintf("%-36s %s\n", label, r))
}
report("factor(c(2, 1)), upper c(-0.5, 9)", factor(c(2, 1)), c(-0.5, 9))
report("factor(c(2, 1)), upper c(9, -0.5)", factor(c(2, 1)), c(9, -0.5))
report("factor(c(NA, 2), levels 1:2)", factor(c(NA, 2), levels = 1:2), -0.5)
