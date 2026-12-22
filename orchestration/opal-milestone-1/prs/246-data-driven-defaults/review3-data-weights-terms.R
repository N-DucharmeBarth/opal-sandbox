# Review 3 of #246 (eab549b): hand checks. Run with the package loaded (pkgload::load_all()).
suppressPackageStartupMessages(pkgload::load_all(Sys.getenv("OPAL_DIR"), quiet = TRUE))
fit_ex <- function(family = "Dirichlet-multinomial", edit = function(x) x, mapf = NULL) {
  inputs <- edit(opal_example_inputs(family))
  map <- inputs$map
  map$log_lf_tau <- mapf
  obj <- opal_obj(inputs$data, inputs$parameters, map)
  suppressWarnings(suppressMessages(opal_fit(obj, newton_steps = 2L, check = FALSE)))
}
terms <- c("lp_prior_w","lp_penalty_w","lp_rec_w","lp_init_rec_w","lp_cpue_w","lp_lf_w","lp_wf_w")
cat("== S1: objective vs sum(w$nll)\n")
cases <- list(
  base = function(x) x,
  init_rdev = function(x) { x$parameters$init_rdev_a <- rep(0, x$data$n_age); x },
  lambdas = function(x) { x$data$lambdas <- list(rec = 2, prior = 0.5); x },
  both_plus = function(x) { x$parameters$init_rdev_a <- rep(0.1, x$data$n_age)
    x$data$lambdas <- list(rec = 2, prior = 0.5, init_rec = 3, penalty = 4, lf = 0.7, cpue = 1.5); x })
for (nm in names(cases)) {
  fit <- fit_ex(edit = cases[[nm]])
  w <- opal_data_weights(fit)
  rep <- opal_rtmb(fit)$report(fit$fit$opt$par)
  hand <- sum(vapply(terms, function(n) sum(as.numeric(rep[[n]] %||% 0)), 0))
  cat(sprintf("%-10s objective %.8f  sum(nll) %.8f  hand %.8f  diff %.2e  init_rec_w %.5f\n",
      nm, fit$fit$opt$objective, sum(w$nll), hand, sum(w$nll) - fit$fit$opt$objective,
      rep$lp_init_rec_w))
}
cat("lambdas names in data: "); print(names(opal_example_inputs()$data$lambdas))

cat("\n== N1: bound names with one active dispersion element\n")
fit1 <- fit_ex(mapf = factor(c(1, NA)))
print(grep("tau", names(fit1$bounds$lower), value = TRUE))
fit2 <- fit_ex()
print(grep("tau", names(fit2$bounds$lower), value = TRUE))
# Push the single active element to its upper bound and read the flag.
at_upper <- function(fit, nm) {
  f <- fit; i <- which(names(f$bounds$upper) %in% nm)
  f$fit$opt$par[i] <- f$bounds$upper[i]
  w <- opal_data_weights(f)
  w[w$component == "length_composition", c("target", "theta", "theta_at_bound")]
}
cat("one active element (name 'log_lf_tau'):\n"); print(at_upper(fit1, "log_lf_tau"))
cat("two active elements, both at upper:\n"); print(at_upper(fit2, c("log_lf_tau[1]", "log_lf_tau[2]")))
