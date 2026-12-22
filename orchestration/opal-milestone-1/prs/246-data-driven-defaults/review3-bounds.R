# Review 3 of #246: N1, at-bound flag on a fit with one active dispersion element.
suppressPackageStartupMessages(pkgload::load_all(Sys.getenv("OPAL_DIR"), quiet = TRUE))
fit_b <- function(mapf, upper) {
  inputs <- opal_example_inputs("Dirichlet-multinomial")
  map <- inputs$map; map$log_lf_tau <- mapf
  inputs$parameters$log_lf_tau <- rep(-1, length(inputs$parameters$log_lf_tau))
  obj0 <- opal_obj(inputs$data, inputs$parameters, map)
  b <- suppressMessages(opal_build(obj0))$bounds
  i <- grep("^log_lf_tau", names(b$upper)); b$upper[i] <- upper
  obj <- opal_obj(inputs$data, inputs$parameters, map, bounds = b)
  suppressWarnings(suppressMessages(opal_fit(obj, newton_steps = 0L, check = FALSE)))
}
for (case in list(list("one active (map 1, NA)", factor(c(1, NA))),
                  list("one shared level (map 1, 1)", factor(c(1, 1))),
                  list("two active", NULL))) {
  fit <- fit_b(case[[2]], -0.5)
  i <- grep("^log_lf_tau", names(fit$fit$opt$par))
  cat("\n##", case[[1]], "\n active names:", names(fit$bounds$upper)[grep("^log_lf_tau", names(fit$bounds$upper))],
      "\n par:", fit$fit$opt$par[i], " upper:", fit$bounds$upper[grep("^log_lf_tau", names(fit$bounds$upper))], "\n")
  w <- opal_data_weights(fit)
  print(as.data.frame(w)[w$component == "length_composition", c("target", "theta", "theta_at_bound")], row.names = FALSE)
}
cat("\n## print() of a subset of the result\n")
w <- opal_data_weights(fit)
r <- tryCatch({ capture.output(print(w[w$component == "length_composition", ])); "prints" },
              error = function(e) conditionMessage(e))
cat(" class kept:", class(w[1:2, ]), " objective attr:", is.null(attr(w[1:2, ], "objective")), "->", r, "\n")
