# Machinery checks: each prints the two numbers that must agree, or a difference that must be 0.
source("lib.R"); m <- load_opaka(); a <- suppressWarnings(opal_read(system.file("extdata", "opaka_quickstart_fit.rds", package = "opal")))
o <- make_obj(m, m$data, m$par); ti <- tape_info(m, o); nd <- length(ti$dev)
b0 <- c(m$data$bias_adj_y, m$data$init_bias_adj_a)
cat("1 objective at the stored fit, tape and opal:", o$fn(full_par(m, o, m$par, b0)), a$fit$opt$objective, "\n")
s <- simulate_rep(m, o, .6, 1, 1); obj <- make_obj(m, s$data, m$par); st <- m$par; st$rdev_y[] <- 0; st$init_rdev_a[] <- 0
f0 <- fit_pen(obj, ti, full_par(m, obj, st), rep(1, nd), sigma = .6)
A <- fit_pen(obj, ti, f0$par, rep(1, nd)); C1 <- fit_pen(obj, ti, f0$par, rep(1, nd), count = nd)
cat("2 C with b = 1 minus A, largest difference:", max(abs(A$par - C1$par)), "\n")
C <- iterate("C", obj, ti, f0); b <- C$par[ti$isb]; x <- C$par; dev <- x[ti$dev]; ls <- x[[ti$js]]
r <- obj$report(x); rest <- obj$fn(x) - r$lp_rec - r$lp_init_rec          # all but the deviations' penalty
ss3 <- sum(b) * ls + sum(dev^2) / (2 * exp(2 * ls))                       # SS_objfunc.tpl 759-763
cat("3 C's objective, wrapper and SS3's formula:", C$obj, rest + ss3 + nd * log(2 * pi) / 2, "\n")
w <- nd - sum(b); fn <- function(v) obj$fn(v) - w * v[ti$js]; g <- as.vector(obj$gr(x)); g[ti$js] <- g[ti$js] - w
i <- c(which(!ti$isb)[1:9], ti$js); fd <- vapply(i, function(k) { u <- l <- x; u[k] <- u[k] + 1e-5; l[k] <- l[k] - 1e-5; (fn(u) - fn(l)) / 2e-5 }, 0)
cat("4 wrapper gradient minus finite difference:", max(abs(fd - g[i])), "\n")
cat("5 (approximate, sigma_R also enters mean recruitment) C's fixed point, n sigma^2 and sum(dev^2) + sum(min(SE^2, sigma^2)):", nd * C$sigma^2, sum(dev^2) + sum(pmin(C$se[ti$dev]^2, C$sigma^2)), "\n")
ad <- suppressWarnings(suppressMessages(opal_bias_adjust(a, max_refits = 8)))
of <- make_obj(m, m$data, m$par); fs <- fit_pen(of, ti, full_par(m, of, m$par, b0), b0, sigma = exp(m$par$log_sigma_r))
D <- iterate("D", of, ti, fs, exp(m$par$log_sigma_r))
cat("6 B0 of the stored fit, settled b, D here and opal_bias_adjust():", exp(D$par[[1]]), exp(ad$fit$parameters$log_B0), "\n")
cat("7 largest difference of b, the same two:", max(abs(D$par[ti$isb] - c(ad$data$bias_adj_y, ad$data$init_bias_adj_a))), "\n")
dg <- make_depl(m); g <- dg(x); k <- 20; dep <- function(v) log(tail(obj$report(v)$static_depletion_y, 1)); u <- l <- x; u[k] <- u[k] + 1e-5; l[k] <- l[k] - 1e-5
cat("8 depletion gradient, tape and finite difference:", g[k], (dep(u) - dep(l)) / 2e-5, "\n")
cat("9 expected / realised mean of the simulated observations: CPUE z mean, sd;", {
  z <- unlist(lapply(1:60, function(i) { q <- simulate_rep(m, o, .6, 1, 5000 + i); (log(q$data$cpue_data$value) - log(q$report$cpue_pred)) / q$report$cpue_sigma })); c(mean(z), sd(z)) }, "\n")
