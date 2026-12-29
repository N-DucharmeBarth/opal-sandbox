a <- commandArgs(TRUE); v <- a[1]; n <- a[2]
S <- "/tmp/claude-0/s/324038769730/scratchpad"
suppressMessages({library(opal); library(RTMB)})
stopifnot(format(packageVersion("RTMB")) == c(old="2.0", new="3.0")[[n]],
          format(packageVersion("TMB")) == c(old="1.9.25", new="1.9.27")[[n]])
h <- new.env(); for (f in c("helper-benchmark.R", "helper-reference.R"))
  sys.source(file.path(S, "wdev/tests/testthat", f), envir = h)
out <- list()
for (m in h$reference_models()) {
  inp <- h$reference_inputs(m)
  bn <- if (m == "opal_baseline") h$benchmark_inputs("bet")$bounds else NULL
  warns <- character()
  r <- withCallingHandlers({
    obj <- h$reference_objective(inp)
    pts <- h$reference_points(obj$par)
    pre <- lapply(pts, function(p) list(f = obj$fn(p), g = as.vector(obj$gr(p)), rep = obj$report(obj$env$last.par)))
    b <- if (is.null(bn)) get_bounds(obj, inp$parameters) else bn
    ctl <- list(eval.max = 10000, iter.max = 10000)
    opt <- nlminb(obj$par, obj$fn, obj$gr, lower = b$lower, upper = b$upper, control = ctl)
    opt <- nlminb(opt$par, obj$fn, obj$gr, lower = b$lower, upper = b$upper, control = ctl)
    obj$fn(opt$par); g <- as.vector(obj$gr(opt$par))
    rp <- obj$report(obj$env$last.par)
    H <- optimHess(opt$par, obj$fn, obj$gr)
    sdr <- sdreport(obj, par.fixed = opt$par)
    list(pre = pre, opt = opt[c("par","objective","convergence","iterations","evaluations","message")],
         g = g, rep = rp, H = H, pdHess = sdr$pdHess, sd = sqrt(diag(sdr$cov.fixed)),
         value = sdr$value, sdv = sdr$sd, names = names(opt$par))
  }, warning = function(w) { warns <<- c(warns, conditionMessage(w)); invokeRestart("muffleWarning") })
  r$warnings <- warns
  out[[m]] <- r
  cat(v, n, m, "f", format(r$opt$objective, digits = 15), "conv", r$opt$convergence, "iter", r$opt$iterations, "maxg", max(abs(r$g)), "pd", r$pdHess, "nwarn", length(warns), "\n")
}
saveRDS(out, file.path(S, sprintf("cmp-%s-%s.rds", v, n)))
