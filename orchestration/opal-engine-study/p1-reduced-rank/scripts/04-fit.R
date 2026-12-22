# Usage: Rscript 04-fit.R <yft|wcpo> <basis ar5|ar9|spl> <r> <fixed|est> [cap_seconds]
# Laplace fit with rdev_y = B z (z random). Warm start: penalised fit; z = least-squares projection of its rdev_y onto B.
source("/home/user/opal-sandbox/orchestration/opal-engine-study/p1-reduced-rank/scripts/00-common.R")
a <- commandArgs(TRUE); model <- a[1]; type <- a[2]; r <- as.integer(a[3]); sg <- a[4]; cap <- as.numeric(a[5]); if (is.na(cap)) cap <- if (model == "wcpo") 3600 else 2700
SC <- identical(Sys.getenv("SCALE", "0"), "1"); FZ <- identical(Sys.getenv("FIXEDZ", "0"), "1"); lab <- sprintf("%s-%s-%03d-%s%s%s", model, type, r, sg, if (FZ) "-fz" else "", if (SC) "-sc" else ""); set.seed(1)
x <- if (model == "yft") suppressMessages(yft_x(sg == "fixed")) else wcpo_x(sg == "fixed")
# optional nlminb scale = 1/SE from the penalised joint Hessian (rdev_y fixed), as the study driver; sigma_R 0.1
se_fixed <- NULL
if (SC) { po <- mk_obj(x, random = NULL); H <- po$he(po$par); H <- (H + t(H)) / 2; ev <- eigen(H, symmetric = TRUE); ev$values <- pmax(ev$values, 1e-8 * max(ev$values))
  V <- ev$vectors %*% (t(ev$vectors) / ev$values); se_all <- sqrt(diag(V)); names(se_all) <- names(po$par); se_fixed <- se_all[names(se_all) != "rdev_y"]; rm(po, H, ev, V); invisible(gc()) }
d0 <- x$parameters$rdev_y; k <- length(d0); B <- make_basis(type, k, r); r <- ncol(B); z0 <- project(B, d0)
proj_var_lost <- var(d0) - var(as.vector(B %*% z0)); R <- list(label = lab, k = k, r = r, type = type, sigma = sg, share = attr(B, "share"), var_full = var(d0), var_lost = proj_var_lost, rdev_full = d0, rdev_proj = as.vector(B %*% z0), load_start = load1())
x <- with_basis(x, B, z0)
if (FZ) x$random <- NULL   # coefficients as penalised fixed effects (MFCL style): the N(0, sigma_R^2) prior is the penalty
R$build <- tm(obj <- mk_obj(x)); b <- if (FZ) { fake <- list(par = obj$par[names(obj$par) != "rdev_z"]); if (model == "yft") list(lower = x$bounds$lower, upper = x$bounds$upper) else wcpo_bounds(fake, x) } else if (model == "yft") bounds_for(obj, x) else wcpo_bounds(obj, x)
if (FZ) { isz <- names(obj$par) == "rdev_z"; stopifnot(sum(isz) == r); L <- U <- numeric(length(obj$par)); L[!isz] <- b$lower; U[!isz] <- b$upper; L[isz] <- -Inf; U[isz] <- Inf; b <- list(lower = L, upper = U) }
R$n_fixed <- length(obj$par); cat(sprintf("[%s] built %.1fs fixed %d k_re %d load %.1f\n", lab, R$build, R$n_fixed, length(obj$env$random), load1())); flush.console()
th0 <- pmin(pmax(obj$par, b$lower), b$upper); obj$par[] <- th0
R$f_start <- obj$fn(th0)
if (!is.finite(R$f_start) && !FZ) { rr <- obj$env$random; obj$env$last.par[rr] <- 0; obj$env$last.par.best[rr] <- 0; R$f_start <- obj$fn(th0); R$z_start_zero <- TRUE }   # projection start failed: z = 0
 cat(sprintf("[%s] start objective %.4f\n", lab, R$f_start))
scl <- if (SC) { nm <- names(obj$par); se <- ifelse(nm == "log_sigma_r", 0.1, se_fixed[match(nm, names(se_fixed))]); se[!is.finite(se)] <- 0.1; se[nm == "rdev_z"] <- 0.5; 1 / pmin(pmax(se, 1e-4), 1e3) } else NULL
fit <- laplace_fit(obj, b$lower, b$upper, cap = cap, lab = lab, scale = scl); o <- fit$opt; R$fit1 <- fit[c("sec", "nf", "ng", "capped", "load")]; R$fit1$opt <- o[c("objective", "convergence", "message", "iterations", "evaluations")]
th <- o$par; f <- obj$fn(th); g <- obj$gr(th); gm <- max_free_grad(g, th, b$lower, b$upper); R$maxgr_after_fit <- gm
cat(sprintf("[%s] nlminb: obj %.4f conv %s it %s sec %.0f max free grad %.3g\n", lab, f, o$convergence, o$iterations, fit$sec, gm)); flush.console()
if (!fit$capped && gm > 1e-3) {   # restart from the end point (once) with the remaining time
  obj$par[] <- th; fit2 <- laplace_fit(obj, b$lower, b$upper, cap = max(300, cap - fit$sec), lab = paste0(lab, "-restart"), scale = scl)
  th <- fit2$opt$par; f <- obj$fn(th); g <- obj$gr(th); R$maxgr_after_restart <- max_free_grad(g, th, b$lower, b$upper); R$fit2 <- fit2[c("sec", "nf", "ng", "capped")]; R$fit2$opt <- fit2$opt[c("objective", "convergence", "iterations")]
  cat(sprintf("[%s] restart: obj %.4f max free grad %.3g (%.0f s)\n", lab, f, R$maxgr_after_restart, fit2$sec)) }
R$par <- th; R$names <- names(obj$par); R$objective <- f; R$maxgr <- max_free_grad(g, th, b$lower, b$upper); R$lower <- b$lower; R$upper <- b$upper
R$sec_total <- fit$sec + if (!is.null(R$fit2)) R$fit2$sec else 0
last <- obj$env$last.par.best; zhat <- if (FZ) last[names(last) == "rdev_z"] else last[obj$env$random]; R$z <- zhat; R$rdev <- as.vector(B %*% zhat)
q <- quantities(obj, last); R$B0 <- q$B0; R$sigma_R <- q$sigma_R; R$depletion <- q$depletion; R$ssb <- q$ssb; R$comp <- q$comp
R$aic <- 2 * f + 2 * R$n_fixed
if (model == "yft") R$resid <- diag_resid(obj$report(last), x$data)
# pdHess of the fixed-effect Hessian (finite differences of the Laplace gradient, free coordinates only; 2 gradients per coordinate)
free <- which(th > b$lower + 1e-8 & th < b$upper - 1e-8); R$n_free <- length(free)
if (R$sec_total < cap) { t0 <- Sys.time(); Hn <- matrix(0, length(free), length(free)); for (j in seq_along(free)) { h <- 1e-4 * max(1, abs(th[free[j]])); tp <- th; tm_ <- th; tp[free[j]] <- tp[free[j]] + h; tm_[free[j]] <- tm_[free[j]] - h
    Hn[j, ] <- (obj$gr(tp)[free] - obj$gr(tm_)[free]) / (2 * h) }
  Hn <- (Hn + t(Hn)) / 2; ev <- eigen(Hn, symmetric = TRUE, only.values = TRUE)$values; R$hess_eig_range <- range(ev); R$pdHess <- all(ev > 0); R$hess_sec <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
  R$se_sigma <- tryCatch({ V <- solve(Hn); s <- which(names(th)[free] == "log_sigma_r"); if (length(s)) sqrt(V[s, s]) else NA }, error = function(e) NA)
  cat(sprintf("[%s] pdHess %s eig range %.3g %.3g (%.0f s)\n", lab, R$pdHess, ev[length(ev)], ev[1], R$hess_sec)) }
if (!FZ) tryCatch({ H <- as.matrix(obj$env$spHess(obj$env$last.par.best, random = TRUE)); H <- (H + t(H)) / 2; e <- eigen(H, symmetric = TRUE); R$re_hess_eig <- rev(e$values)[1:min(5, r)]; R$re_hess_cond <- max(e$values) / min(e$values)
  v <- e$vectors[, ncol(e$vectors)]; R$re_hess_minvec_z <- v; R$re_hess_minvec_top <- order(-abs(v))[1:3] }, error = function(e) NULL)
R$load_end <- load1(); R$hwm <- hwm(); saveRDS(R, file.path(P1, "output", paste0("fit-", lab, ".rds"))); cat("done\n")
