source("/home/user/work/s/00-setup.R")
O <- "/home/user/work/s/out"; w <- readRDS(file.path(O, "02b-re-warm.rds")); sdr <- readRDS(file.path(O, "02b-re-warm-sd.rds"))
x <- suppressMessages(opal_obj(suppressWarnings(opal_setup(make_cfg_re()))))
mk <- function(...) RTMB::MakeADFun(func = cmb(opal_model, x$data), parameters = x$parameters, map = x$map, random = x$random, silent = TRUE, ...)
obj <- mk(); env <- obj$env; full <- sdr$par; th <- w$opt$par
reset <- function(e = env, p = full) { e$last.par.best[] <- p; e$last.par[] <- p; e$value.best <- Inf }
reset(); t1 <- system.time(f <- obj$fn(th))[[3]]; t2 <- system.time(g <- obj$gr(th))[[3]]
cat("fn", f, t1, "s; gr after fn", t2, "s; n NaN in gr:", sum(is.na(g)), " max|gr| finite:", max(abs(g), na.rm = TRUE), "\n"); print(names(th)[is.na(g)])
cat("stored sdreport gradient.fixed max:", max(abs(sdr$sd$gradient.fixed)), "\n")
t3 <- system.time(g2 <- obj$gr(th))[[3]]; cat("gr again", t3, "s; NaN:", sum(is.na(g2)), "\n")
se <- sqrt(diag(sdr$sd$cov.fixed)); set.seed(3); z <- rnorm(length(th)); p2 <- th + 0.3 * se * z
reset(); ta <- system.time(fa <- obj$fn(p2))[[3]]; tb <- system.time(ga <- obj$gr(p2))[[3]]; cat("newton: fn", fa, ta, "s; gr", tb, "s; NaN", sum(is.na(ga)), "\n")
for (m in c("BFGS", "CG", "L-BFGS-B")) { o2 <- tryCatch(mk(inner.method = m, inner.control = list(maxit = 5000, reltol = 1e-14)), error = function(e) { cat(m, "ERR", conditionMessage(e), "\n"); NULL }); if (is.null(o2)) next
  if (m == "L-BFGS-B") o2$env$inner.control <- list(maxit = 5000, factr = 10, pgtol = 1e-9)
  reset(o2$env); tb1 <- system.time(fb <- tryCatch(o2$fn(p2), error = function(e) NA))[[3]]; gi <- max(abs(o2$env$f(o2$env$last.par, order = 1)[o2$env$random]))
  cat(m, ": fn", fb, tb1, "s; diff to newton", fb - fa, " inner maxgr", gi, "\n") }
