# Claim 2 benchmark the study did not run: io-yft Laplace fit with sigma_R FIXED at 0.6 and b = 1 (the like-for-like
# comparison for a penalised Methot-Taylor fit at 0.6, which estimates the marginal mode, not the posterior mean).
# Driver: start at the penalised optimum, inner start at the penalised deviations, nlminb(scale = 1/SE), opal's bounds.
source("00-common.R")
m <- io_pen(); obj0 <- m$obj; H <- obj0$he(obj0$par); V <- solve((H + t(H)) / 2)
isfix <- names(obj0$par) != "rdev_y"; se <- sqrt(diag(V))[isfix]
t0 <- proc.time()[[3]]
obj <- RTMB::MakeADFun(func = cmb(opal_model, m$data), parameters = m$parameters, map = m$map, random = "rdev_y", silent = TRUE)
b <- bounds_for(obj, m$bounds); stopifnot(length(se) == length(obj$par))
ng <- 0; gr <- function(p) { ng <<- ng + 1; obj$gr(p) }
o <- nlminb(obj$par, obj$fn, gr, scale = 1 / se, lower = b$lower, upper = b$upper)
obj$fn(o$par); g <- obj$gr(o$par); rep <- obj$report(obj$env$last.par.best)
out <- list(opt = o, sec = proc.time()[[3]] - t0, ng = ng, maxgr = max(abs(g)), B0 = exp(o$par[["log_B0"]]),
            depl_term = tail(rep$static_depletion_y, 1), rdev = obj$env$last.par.best[obj$env$random])
saveRDS(out, file.path(ROUT, "s02b-laplace-sigma06.rds"))
cat(sprintf("Laplace sigma_R fixed 0.6, b = 1: objective %.6f  conv '%s'  iter %d  gr calls %d  max|gr| %.3g  %.0f s\n",
            o$objective, o$message, o$iterations, ng, out$maxgr, out$sec))
cat(sprintf("B0 %.4e  terminal static depletion %.4f\n", out$B0, out$depl_term))
