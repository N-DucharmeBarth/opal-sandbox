# opal_data_weights() against the objective terms (ba6b8ab installed in /home/user/libhead).
suppressMessages(library(opal, lib.loc = "/home/user/libhead"))
`%||%` <- function(a, b) if (is.null(a)) b else a
check <- function(label, data, parameters, map) {
  obj <- opal_obj(data, parameters, map)
  fit <- suppressWarnings(suppressMessages(opal_fit(obj, newton_steps = 2L, check = FALSE)))
  w <- opal_data_weights(fit)
  tm <- opal_rtmb(fit); rep <- tm$report(fit$fit$opt$par)
  cat(sprintf("%s: objective %.6f | sum(w$nll) %.6f | diff %.4f | lp_init_rec_w %.4f | lp_rec %.4f lp_rec_w %.4f | lp_prior %.4f lp_prior_w %.4f\n",
      label, fit$fit$opt$objective, sum(w$nll), sum(w$nll) - fit$fit$opt$objective,
      sum(rep$lp_init_rec_w %||% 0), sum(rep$lp_rec), sum(rep$lp_rec_w), sum(rep$lp_prior), sum(rep$lp_prior_w)))
}
inputs <- opal_example_inputs("Dirichlet-multinomial")
map <- inputs$map; map$log_lf_tau <- NULL
cat("example has init_rdev_a:", !is.null(inputs$parameters$init_rdev_a), "\n")
check("worker's test case", inputs$data, inputs$parameters, map)
p <- inputs$parameters; p$init_rdev_a <- rep(0, inputs$data$n_age)
check("with init_rdev_a", inputs$data, p, map)
d <- inputs$data; d$lambdas <- list(rec = 2, prior = 0.5)
check("with lambdas rec 2, prior 0.5", d, inputs$parameters, map)
# MC check of DM effective n: alpha = p * theta, size n.
set.seed(2); pp <- c(0.1, 0.3, 0.4, 0.2); th <- 15; nn <- 60; R <- 40000
x <- t(vapply(seq_len(R), function(i) { q <- rgamma(4, pp * th); q <- q / sum(q); as.vector(rmultinom(1, nn, q)) }, numeric(4)))
v <- apply(x / nn, 2, var)
cat("DM MC n_eff per bin:", round(pp * (1 - pp) / v, 2), " formula n(1+theta)/(n+theta):", nn * (1 + th) / (nn + th), "\n")
# Dirichlet with concentration n * theta: n_eff by MC against n*theta and n*theta + 1.
x <- t(vapply(seq_len(R), function(i) { q <- rgamma(4, pp * nn * 0.5); q / sum(q) }, numeric(4)))
v <- apply(x, 2, var)
cat("Dirichlet MC n_eff (n 60, theta 0.5):", round(pp * (1 - pp) / v, 2), " n*theta:", nn * 0.5, " n*theta+1:", nn * 0.5 + 1, "\n")
