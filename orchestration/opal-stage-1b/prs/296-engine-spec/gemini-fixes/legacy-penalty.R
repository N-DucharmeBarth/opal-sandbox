# Third review, T1: legacy preset. Fixed deviations in r0, tied ones in one column of M;
# the density of z first, then the terms 0.2.0 also counts (fixed values, further copies of
# tied ones) as added terms on rdev. Usage: OPAL=<opal checkout> Rscript --no-init-file legacy-penalty.R
suppressMessages({library(RTMB); pkgload::load_all(Sys.getenv("OPAL"), quiet = TRUE)})
layout <- function(map, value) {               # map: factor, NA = fixed
  k <- as.integer(map); M <- matrix(0, length(k), nlevels(map)); M[cbind(which(!is.na(k)), k[!is.na(k)])] <- 1
  list(M = M, r0 = ifelse(is.na(k), value, 0), extra = which(is.na(k) | duplicated(k)), z = as.numeric(tapply(value, map, `[`, 1)))
}
# Three calls, not one: after its density call z must be read again. A helper that takes z,
# evaluates the density and then uses the same argument stops in simulate().
density <- function(z, s) if (length(z)) -sum(dnorm(z, 0, s, log = TRUE)) else 0
deviations <- function(l, z) if (ncol(l$M)) l$r0 + c(l$M %*% z) else l$r0
extra <- function(l, dev, s) if (length(l$extra)) -sum(dnorm(dev[l$extra], 0, s, log = TRUE)) else 0
cat("1. io_yft, opal_model() against the new form (steps 3 to 6 tied, 10 fixed; initial ages fixed as in io_yft_map)\n")
e <- new.env(); for (x in c("data", "parameters", "map")) load(file.path(Sys.getenv("OPAL"), "data", paste0("io_yft_", x, ".rda")), e)
p <- e$io_yft_parameters; m <- e$io_yft_map; n <- length(p$rdev_y); set.seed(1)
g <- seq_len(n); g[3:6] <- 3; g[10] <- NA; m$rdev_y <- factor(g)
p$rdev_y <- rnorm(n, 0, 0.3); p$rdev_y[3:6] <- p$rdev_y[3]
for (init in c("as in the data (0)", "fixed at other values")) {
  if (init != "as in the data (0)") p$init_rdev_a <- rnorm(length(p$init_rdev_a), 0, 0.2)
  r <- MakeADFun(function(q) opal_model(q, e$io_yft_data), p, map = m, silent = TRUE)$report(); s <- exp(p$log_sigma_r)
  for (v in c("rdev_y", "init_rdev_a")) { l <- layout(m[[v]], p[[v]]); dev <- deviations(l, l$z); a <- density(l$z, s) + extra(l, dev, s); ref <- if (v == "rdev_y") r$lp_rec else r$lp_init_rec
    cat(sprintf("  initial ages %s, %s: 0.2.0 %.10g, new %.10g, difference %.1e, deviations equal %s\n", init, v, ref, a, a - ref, isTRUE(all.equal(dev, p[[v]])))) } }

cat("2. A small model with estimated sigma_r: fits by both forms, and simulate()\n")
n <- 30; A <- 4; mr <- factor(c(1:9, 10, 10, 10, NA, 11:27)); mi <- factor(rep(NA, A))
vr <- replace(numeric(n), 13, 0.4); vi <- c(0.1, 0, -0.2, 0)
set.seed(2); sim <- rnorm(n, 0, 0.6); y <- numeric(n); N <- sum(exp(vi)); for (i in 1:n) { N <- 0.7 * N + exp(sim[i]); y[i] <- log(N) }; dat <- list(y = y + rnorm(n, 0, 0.1))
walk <- function(rdev, init, m) { "[<-" <- ADoverload("[<-"); N <- sum(exp(m + init)); q <- numeric(n); for (i in 1:n) { N <- 0.7 * N + exp(m + rdev[i]); q[i] <- log(N) }; q }
old <- function(p) { getAll(dat, p); y <- OBS(y); s <- exp(ls)
  nll <- -sum(dnorm(rd, 0, s, log = TRUE)) - sum(dnorm(ri, 0, s, log = TRUE)); nll - sum(dnorm(y, walk(rd, ri, m), 0.1, log = TRUE)) }
lr <- layout(mr, vr); li <- layout(mi, vi)
new <- function(p) { getAll(dat, p); y <- OBS(y); s <- exp(ls)
  first <- density(z, s); rdev <- deviations(lr, z); REPORT(rdev)
  first + extra(lr, rdev, s) + extra(li, li$r0, s) - sum(dnorm(y, walk(rdev, li$r0, m), 0.1, log = TRUE)) }
for (rand in c(FALSE, TRUE)) {
  o0 <- MakeADFun(old, list(rd = vr, ri = vi, m = 0, ls = log(0.5)), map = list(rd = mr, ri = mi), random = if (rand) "rd", silent = TRUE)
  o1 <- MakeADFun(new, list(z = numeric(ncol(lr$M)), m = 0, ls = log(0.5)), random = if (rand) "z", silent = TRUE)
  start <- max(abs(c(o0$fn(o0$par) - o1$fn(o1$par), o0$gr(o0$par) - o1$gr(o1$par))))
  f <- lapply(list(o0, o1), function(o) nlminb(o$par, o$fn, o$gr, lower = if (rand) -5 else c(rep(-5, length(o$par) - 1), log(0.1)), control = list(rel.tol = 1e-13)))
  cat(sprintf("  %s: objective and gradient at the start differ by %.1e; fits: objective %.8f and %.8f, sigma_r %.6f and %.6f\n", if (rand) "Laplace  " else "penalised", start,
    f[[1]]$objective, f[[2]]$objective, exp(tail(f[[1]]$par, 1)), exp(tail(f[[2]]$par, 1))))
}
set.seed(3); show <- function(x) paste(sprintf("%.2f", x), collapse = " ")
cat("  simulate(), tied steps 10 to 12 and the step fixed at 0.40. 0.2.0's form:", show(o0$simulate()$rd[10:13]), "| new form:", show(lr$r0[10:13] + c(lr$M %*% o1$simulate()$z)[10:13]), "\n")
R <- replicate(2000, c(lr$M %*% o1$simulate()$z)[c(1, 10)]); cat(sprintf("  new form, 2000 draws at the last evaluated sigma_r: SD %.3f (free), %.3f (tied)\n", sd(R[1, ]), sd(R[2, ])))
cat("  sigma_r there:", exp(tail(o1$env$last.par, 1)), "\n")
