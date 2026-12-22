# Claim 3: SS3 ramps carried into random-effect fits. Reads the inventory (mean b) and worker A's table, then refits
# opaka and NPO swordfish independently (plain nlminb with opal's bounds, no scaling; rdev_y random; sigma_R fixed at the
# model's value or estimated within [0.1, 2]) with the model's ramp and with b = 1, and prints the change in B0.
source("00-common.R")
inv <- readRDS(file.path(BA, "output/01-inventory.rds"))$table; print(inv[, c("model", "mean", "sigma_r")])
tb <- readRDS(file.path(BA, "output/08-task2-table.rds"))$rows
cat("worker A, % change in B0 (b = 1 against the ramp):\n"); print(sapply(tb, function(r) round(r["% change", c("B0", "sigma_r")], 3)))
lap <- function(d, p, map, b, est_sigma) {
  map2 <- map; if (est_sigma) map2$log_sigma_r <- NULL
  obj <- RTMB::MakeADFun(func = cmb(opal_model, d), parameters = p, map = map2, random = "rdev_y", silent = TRUE)
  bb <- bounds_for(obj, b); s <- names(obj$par) == "log_sigma_r"; bb$lower[s] <- log(0.1); bb$upper[s] <- log(2)
  o <- nlminb(obj$par, obj$fn, obj$gr, lower = bb$lower, upper = bb$upper, control = list(iter.max = 1000, eval.max = 2000))
  obj$fn(o$par); c(B0 = exp(o$par[["log_B0"]]), sigma_r = exp(obj$env$parList()$log_sigma_r[1]), obj = o$objective, maxgr = max(abs(obj$gr(o$par))), iter = o$iterations)
}
models <- list(
  opaka = function() { i <- opaka_quickstart_inputs(); x <- suppressMessages(suppressWarnings(opal_obj(i$data, i$parameters, i$map)))
    f <- suppressWarnings(opal_fit(x, newton_steps = 5L)); list(data = f$data, parameters = f$fit$parameters, map = f$map, bounds = f$bounds) },
  `npo-swo` = function() { o <- readRDS("/home/user/opal-sandbox/case-studies/npo-swo/vignettes/data/npo-swo-opal-fits.rds")$O2
    list(data = o$data, parameters = o$fit$parameters, map = o$map, bounds = o$bounds) })
for (nmod in names(models)) {
  m <- models[[nmod]](); d1 <- m$data; d1$bias_adj_y[] <- 1
  for (es in c(FALSE, TRUE)) {
    a <- lap(m$data, m$parameters, m$map, m$bounds, es); b1 <- lap(d1, m$parameters, m$map, m$bounds, es)
    cat(sprintf("%-8s sigma_R %-9s ramp (mean b %.3f): B0 %.6g sigma %.4f maxgr %.1e | b = 1: B0 %.6g sigma %.4f maxgr %.1e | B0 change %+.2f%%\n",
      nmod, if (es) "estimated" else "fixed", mean(m$data$bias_adj_y), a["B0"], a["sigma_r"], a["maxgr"], b1["B0"], b1["sigma_r"], b1["maxgr"], 100 * (b1["B0"] / a["B0"] - 1)))
  }
}
