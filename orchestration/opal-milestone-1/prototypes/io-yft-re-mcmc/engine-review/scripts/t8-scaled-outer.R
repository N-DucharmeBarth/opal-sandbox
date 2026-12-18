# Outer scaling alone: TMB's own Laplace objective and gradient (public obj$fn / obj$gr, inner Newton unchanged),
# nlminb in coordinates scaled by the fixed-effect covariance of the penalised fit. Same warm start as 02b. Stops at 20 gradient calls.
source("/home/user/work/s/00-setup.R")
O <- "/home/user/work/s/out"; w <- readRDS(file.path(O, "02b-re-warm.rds")); sdr <- readRDS(file.path(O, "02b-re-warm-sd.rds"))
fx <- readRDS(file.path(O, "01-fit-fixed.rds"))$fit; objf <- opal_rtmb(fx, fresh = TRUE); pl <- objf$env$parList(par = objf$env$last.par.best); rm(objf)
x <- suppressMessages(opal_obj(suppressWarnings(opal_setup(make_cfg_re()))))
for (n in intersect(names(pl), names(x$parameters))) if (length(pl[[n]]) == length(x$parameters[[n]])) x$parameters[[n]] <- pl[[n]]
x$parameters$log_sigma_r <- log(0.6)
obj <- RTMB::MakeADFun(func = cmb(opal_model, x$data), parameters = x$parameters, map = x$map, random = x$random, silent = TRUE)
th0 <- obj$par; Hj <- readRDS("/home/user/work/out/t1-H.rds"); V <- solve(Hj$H); fixj <- which(Hj$names != "rdev_y")
S <- diag(0.1^2, length(th0)); ix <- which(names(th0) != "log_sigma_r"); S[ix, ix] <- V[fixj, fixj]; L <- t(chol(S))
nf <- 0; ng <- 0; tr <- NULL; t00 <- proc.time()[[3]]
fn <- function(z) { nf <<- nf + 1; v <- tryCatch(as.numeric(obj$fn(th0 + as.numeric(L %*% z))), error = function(e) NaN); v }
gr <- function(z) { ng <<- ng + 1; th <- th0 + as.numeric(L %*% z); g <- as.numeric(obj$gr(th)); el <- proc.time()[[3]] - t00
  tr <<- rbind(tr, c(ng = ng, nf = nf, sec = el, best = obj$env$value.best, maxgr = max(abs(g)))); cat(sprintf("gr %d fn %d  %.0f s  best %.6f  maxgr %.3g  sigma_r %.4f\n", ng, nf, el, obj$env$value.best, max(abs(g)), exp(th[2]))); flush.console()
  if (ng >= 20) stop("budget"); as.numeric(t(L) %*% g) }
o <- tryCatch(nlminb(rep(0, length(th0)), fn, gr, control = list(iter.max = 200, eval.max = 400)), error = function(e) conditionMessage(e))
thb <- obj$env$last.par.best[-obj$env$random]; sef <- sqrt(diag(sdr$sd$cov.fixed))
cat("result:", if (is.list(o)) paste(o$message, o$iterations) else o, sprintf(" best %.6f reference %.6f", obj$env$value.best, w$opt$objective), " max |theta - ref| / SE:", max(abs(thb - w$opt$par) / sef), " total s", proc.time()[[3]] - t00, "\n")
saveRDS(list(trace = tr, o = o, par = thb), "/home/user/work/out/t8-scaled-outer.rds")
