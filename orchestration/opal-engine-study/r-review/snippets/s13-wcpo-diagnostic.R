# Claim 13: no 10-wcpo-diagnostic.R exists on any sandbox branch, so a short diagnostic of the WCPO bigeye (opal_baseline)
# Laplace build here: tape and gradient cost, the dynamics at the penalised optimum with deviations 0 (start), and the
# random-effect Hessian at the penalised point (density, conditioning), one Laplace objective and gradient from the penalised
# deviations with TMB's inner solver (inner iterations counted).
source("00-common.R")
x <- suppressMessages(suppressWarnings(opal_obj(opal_baseline_data, opal_baseline_parameters, opal_baseline_map)))
t <- system.time(f <- suppressWarnings(opal_fit(x, newton_steps = 3L)))[[3]]
d <- f$data; p <- f$fit$parameters; map <- f$map
po <- RTMB::MakeADFun(func = cmb(opal_model, d), parameters = p, map = map, silent = TRUE)
tg <- median(sapply(1:10, function(i) system.time(po$gr(po$par))[[3]]))
cat(sprintf("penalised fit %.0f s, objective %.3f; %d parameters (%d deviations); gradient %.0f ms; tape %d lines\n", t, po$fn(po$par), length(po$par),; flush.console()
  sum(names(po$par) == "rdev_y"), 1000 * tg, length(capture.output(RTMB::GetTape(po)$print()))))
z <- po$par; z[names(z) == "rdev_y"] <- 0; r <- po$report(z)
cat(sprintf("penalised theta, deviations 0: objective %s, max hrate %.3f, negative numbers %d\n", format(po$fn(z)), max(r$hrate_ysa), sum(r$number_ysa < 0))); flush.console()
H <- po$he(po$par); iu <- names(po$par) == "rdev_y"; Hu <- H[iu, iu]; ev <- eigen(Hu, TRUE, only.values = TRUE)$values
cat(sprintf("random-effect block at the penalised optimum: n %d, %.1f%% of entries |.| > 1e-8, eigenvalues %.3g to %.3g (condition %.2g)\n",; flush.console()
  nrow(Hu), 100 * mean(abs(Hu) > 1e-8), min(ev), max(ev), max(ev) / min(ev)))
ol <- RTMB::MakeADFun(func = cmb(opal_model, d), parameters = p, map = map, random = "rdev_y", silent = FALSE)
ol$env$inner.control$trace <- FALSE
tf <- system.time(v <- ol$fn(ol$par))[[3]]; tgr <- system.time(g <- ol$gr(ol$par))[[3]]
cat(sprintf("Laplace from the penalised deviations: objective %.4f in %.0f s, gradient %.0f s (max |g| %.3g)\n", v, tf, tgr, max(abs(g)))); flush.console()
