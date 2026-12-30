# opal_tune_sigma_r() at 917536f1 against a calculation of my own on small models. Mine: own tape (opal_model), own optimiser (nlminb + Newton), own b, all
# downward zeros over 0.05-3 on a grid of sigma_r, refined by bisection. ss3: difference of re-optimised SS3 objectives with b held (no derivative in sigma_r).
suppressMessages(library(opal)); for (h in list.files("g917/tests/testthat", "^helper", full.names = TRUE)) try(source(h), silent = TRUE); q <- function(e) suppressWarnings(suppressMessages(e))
prior <- function(i, m, s) { i$data$priors <- c(i$data$priors, list(list(type = "normal", par1 = log(m), par2 = s, index = match("log_sigma_r", names(i$parameters))))); i }
noinit <- function(i) { i$map$init_rdev_a <- factor(rep(NA, 5)); i }
own <- function(i, method) { x <- q(opal_build(opal_obj(i$data, i$parameters, i$map))); p0 <- x$parameters; map <- x$map; ny <- length(p0$rdev_y); st <- new.env(); st$b <- rep(1, ny + 5); st$par <- NULL
  ey <- if (is.null(map$rdev_y)) rep(TRUE, ny) else !is.na(map$rdev_y); ei <- if (is.null(map$init_rdev_a)) rep(TRUE, 5) else !is.na(map$init_rdev_a); est <- c(ey, ei); n <- sum(est)
  fixv <- c(p0$rdev_y, p0$init_rdev_a); lam <- if (is.null(i$data$lambdas$init_rec)) 1 else i$data$lambdas$init_rec; w <- c(rep(1, ny), rep(lam, 5)); cnt <- est | (fixv != 0 & w != 0)
  tape <- function(s, b) { d <- x$data; d$bias_adj_y <- b[1:ny]; d$init_bias_adj_a <- b[ny + 1:5]; p <- p0; p$log_sigma_r[] <- s; map$log_sigma_r <- factor(NA); q(RTMB::MakeADFun(opal:::cmb(opal_model, d), p, map = map, silent = TRUE)) }
  opt <- function(o, start) { r <- nlminb(start, o$fn, o$gr, control = list(iter.max = 3000, eval.max = 3000, rel.tol = 1e-13)); p <- r$par; for (k in 1:4) { stp <- tryCatch(solve(o$he(p), as.vector(o$gr(p))), error = function(e) 0 * p); if (o$fn(p - stp) <= o$fn(p) + 1e-9) p <- p - stp }; p }
  isd <- NULL; at <- function(s) { for (k in 1:60) { o <- tape(s, st$b); if (is.null(st$par)) st$par <- o$par; p <- opt(o, st$par); st$par <- p; V <- solve(o$he(p)); j <- which(names(p) %in% c("rdev_y", "init_rdev_a")); se2 <- diag(V)[j]; b <- st$b
      b[est] <- pmin(pmax(1 - se2 / exp(2 * s), 0), 1); b[!est & fixv == 0] <- 0; dl <- max(abs(b - st$b)); st$b <- if (k > 8) (b + st$b) / 2 else b; if (dl < 1e-7) break }
    if (method == "update") return(log(sqrt(var(p[j]) + mean(se2))) - s)
    obj <- function(s2) { o <- tape(s2, st$b); p <- opt(o, st$par); dv <- fixv; dv[est] <- p[j]; o$fn(p) - sum(w * (dv^2 / 2 / exp(2 * s2) + s2)) + sum(st$b[cnt]) * s2 + sum(dv[cnt]^2) / 2 / exp(2 * s2) }
    -(obj(s + 1e-3) - obj(s - 1e-3)) / 2e-3 / (2 * n) }
  g <- log(exp(seq(log(.05), log(3), length = 15))); y <- vapply(g, function(s) tryCatch(at(s), error = function(e) NA_real_), 0); r <- NULL
  for (k in which(y[-15] > 0 & y[-1] <= 0)) { a <- g[k]; z <- g[k + 1]; for (m in 1:11) { h <- (a + z) / 2; if (at(h) > 0) a <- h else z <- h }; ya <- at((a + z) / 2 - .02); yz <- at((a + z) / 2 + .02); r <- rbind(r, c(exp((a + z) / 2), 1 / sqrt(max(-2 * n * (yz - ya) / .04, 1e-9)))) }
  list(roots = r, low = y[1], high = y[15]) }
sd_seed <- function(v) { for (k in 1:5000) { set.seed(k); a <- c(rnorm(30, 0, v), rnorm(5, 0, v)); if (max(abs(a)) < 4.9 && sd(a) > .95 * v) return(k) }; 1 }
C <- list(base = tune_data(), four_devs_prior02 = noinit(prior(tune_data(n = 4), .6, .02)), prior_away = prior(tune_data(), 1.5, .05), prior_fights_flat = prior(tune_data(cv = 1, seed = 4), 1, .1),
  three_devs = noinit(tune_data(n = 3)), five_devs = noinit(tune_data(n = 5, seed = 2)), flat_1 = tune_data(cv = .5, seed = 1), flat_2 = tune_data(cv = 1, seed = 4), flat_3 = tune_data(cv = 1, seed = 2),
  near_low = tune_data(sd = .07, cv = .02), below_low = tune_data(sd = .04, cv = .02), near_high = tune_data(sd = 2.3, cv = .05, seed = sd_seed(2.3)), high2 = tune_data(sd = 2.9, cv = .05, seed = sd_seed(2.9)),
  fixed_nonzero = { i <- tune_data(cv = .2); fx <- c(3, 8, 13, 18, 23, 28); i$parameters$rdev_y[fx] <- c(1, -1, .8, -.9, 1.1, -1); i$map$rdev_y <- factor(replace(1:30, fx, NA)); i })
for (nm in commandArgs(TRUE)) for (me in c("update", "ss3")) { i <- C[[nm]]; t <- system.time(o <- tryCatch(own(i, me), error = identity))[3]; cat(sprintf("\n%s %s mine (%.0f s): ", nm, me, t)); if (inherits(o, "error")) cat("failed", conditionMessage(o)) else { if (is.null(o$roots)) cat("no zero; ") else cat(sprintf("%.5f (SE %.3f)", o$roots[, 1], o$roots[, 2]), "; "); cat("change at 0.05:", signif(o$low, 2), "at 3:", signif(o$high, 2)) }; cat("\n")
  f <- tryCatch(q(tune_fit(i)), error = identity); if (inherits(f, "error")) { cat("  start fit failed", conditionMessage(f), "\n"); next }
  for (s in c(.06, .6, 2.5)) { z <- tryCatch(q(opal_tune_sigma_r(f, me, start = s, check = FALSE)), error = identity); if (inherits(z, "error")) cat("  from", s, sub("opal_tune_sigma_r_", "", class(z)[1]), "at", tail(z$path$sigma_r, 1), substr(conditionMessage(z), 50, 400), "\n") else { r <- tuning(z); cat(sprintf("  from %s: %.5f SE %.3f held %.3f refits %d several %s\n", s, r$sigma_r, r$approximate_se, r$se_log_sigma_r, r$n_refits, r$several)) } }; flush(stdout()) }
