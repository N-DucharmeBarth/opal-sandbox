# Task 2 (warm start): Laplace fit started from the fixed-effect optimum, nlminb with counts and per-iteration trace.
source("/home/user/work/s/00-setup.R")
fx <- readRDS(file.path(OUT, "01-fit-fixed.rds"))$fit
objf <- opal_rtmb(fx, fresh = TRUE); pl <- objf$env$parList(par = objf$env$last.par.best)
x <- opal_obj(suppressWarnings(opal_setup(make_cfg_re())))
for (n in intersect(names(pl), names(x$parameters))) if (length(pl[[n]]) == length(x$parameters[[n]])) x$parameters[[n]] <- pl[[n]]
x$parameters$log_sigma_r <- log(0.6)
tb <- system.time(obj <- RTMB::MakeADFun(func = cmb(opal_model, x$data), parameters = x$parameters, map = x$map, random = x$random, silent = TRUE))
nf <- 0; ng <- 0; tl <- Sys.time()
fn <- function(p) { nf <<- nf + 1; obj$fn(p) }
gr <- function(p) { ng <<- ng + 1; g <- obj$gr(p); cat(sprintf("[%s] gr %d fn %d maxgr %.3g log_sigma_r %.4f\n", format(Sys.time(), "%H:%M:%S"), ng, nf, max(abs(g)), p[names(obj$par) == "log_sigma_r"])); flush.console(); g }
lo <- x$bounds$lower; up <- x$bounds$upper
nm <- names(obj$par); lo <- lo[match(nm, names(lo))]; up <- up[match(nm, names(up))]; lo[is.na(lo)] <- -Inf; up[is.na(up)] <- Inf
cat("n par", length(obj$par), " bounds matched:", sum(is.finite(lo)), "\n")
t <- system.time(o <- nlminb(obj$par, fn, gr, lower = lo, upper = up, control = list(iter.max = 300, eval.max = 600, trace = 0)))
cat("nlminb s:", t[[3]], " conv", o$convergence, o$message, " obj", o$objective, " iter", o$iterations, " evals", o$evaluations, "\n")
res <- list(opt = o, sec = t[[3]], build = tb[[3]], nf = nf, ng = ng, par_names = nm)
saveRDS(res, file.path(OUT, "02b-re-warm.rds"))
obj$fn(o$par); sd <- tryCatch(RTMB::sdreport(obj, getJointPrecision = TRUE), error = function(e) e)
saveRDS(list(par = obj$env$last.par.best, sd = if (inherits(sd, "error")) conditionMessage(sd) else sd, names = nm), file.path(OUT, "02b-re-warm-sd.rds"))
cat("done\n")
