# lambda = 0 (#361): what is determined without a density on the deviations? Opakapaka.
source("lib.R"); m <- load_model("opaka"); sg <- .6; d <- list(col = 1:m$n, coli = 1:m$ni, copies = "once")
sim <- make_tape(m, d, sigma = sg); set.seed(361001); dat <- simulate_data(m, sim, rnorm(m$n, 0, sg), rnorm(m$ni, 0, sg), sg, sg^2/2, sg^2/2)
o <- make_tape(m, d, dat$index_obs, dat$comp_obs, sigma = sg); ti <- tape_info(m, o); print(round(quant(sim, dat$x), 3))
x <- o$par; for (l in c(1, .25, .05, .01, 1e-3, 1e-4)) for (b in c("F", "S", "1", "0")) {
  f <- switch(b, F = fit_iterate(o, ti, x, l, sg), S = fit_iterate(o, ti, x, l, sg, v0 = 1), fit_pen(o, ti, keep_recruits(o, ti, x, as.numeric(b), as.numeric(b), sg), as.numeric(b), as.numeric(b), l))
  q <- quant(o, f$par); e <- eigen(f$H, only.values = TRUE)$values
  cat(sprintf("lambda %-6g b %s  ok %s settled %s  B0 %9.0f  SE log B0 %6.2f  depletion %.3f  dynamic %.3f  mean multiplier %.3f  largest b %.0f  smallest eigenvalue %.1e\n", l, b, f$ok, f$settled %||% NA,
    q["B0"], f$se[ti$nm == "log_B0"], q["depl"], q["dyn"], q["mult"], max(f$par[ti$nm == "b"]), min(e))) }
