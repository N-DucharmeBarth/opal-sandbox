source(file.path(commandArgs(TRUE)[1], "common.R"))
i <- opaka_quickstart_inputs()
x <- q(opal_build(opal_obj(i$data, i$parameters, i$map)))
best <- q(opal_fit(x, check = FALSE, newton_steps = 5L))
ref <- state(best); out <- row("quickstart, optimum (reference)", ref, ref)
# stopped early by the optimiser
for (k in c(1, 3, 5, 10, 20, 40, 80)) {
  f <- q(opal_fit(x, control = list(iter.max = k, eval.max = 2 * k), check = FALSE, newton_steps = 0L))
  out <- rbind(out, row(sprintf("nlminb stopped at %d iterations", k), state(f), ref))
}
# a flat parameter (an unused selectivity slot freed)
for (start in c("opt", "early")) {
  map <- i$map; m <- matrix(as.integer(map$par_sel), 3); m[1, 3] <- 100L; map$par_sel <- factor(m)
  y <- q(opal_build(opal_obj(i$data, i$parameters, map)))
  f <- q(opal_fit(y, check = FALSE, newton_steps = 0L, control = if (start == "early") list(iter.max = 10) else list(eval.max = 1e4, iter.max = 1e4)))
  out <- rbind(out, row(paste("one flat parameter,", if (start == "early") "stopped at 10" else "converged"), state(f), ref))
}
# upper bound of log_B0 below the optimum
b <- best$bounds; k <- which(names(b$upper) == "log_B0")
for (d in c(0.01, 0.05)) {
  bb <- b; bb$upper[k] <- best$fit$opt$par[["log_B0"]] - d
  p <- i$parameters; p$log_B0 <- bb$upper[k] - 0.005
  y <- q(opal_build(opal_update(x, parameters = p, bounds = bb)))
  f <- q(opal_fit(y, check = FALSE, newton_steps = 5L))
  out <- rbind(out, row(sprintf("log_B0 held at a bound %.2f below optimum", d), state(f), ref))
}
# random recruitment deviations
y <- q(opal_build(opal_obj(i$data, i$parameters, i$map, random = "rdev_y")))
rbest <- q(opal_fit(y, check = FALSE))
rref <- state(rbest); out <- rbind(out, row("random rdev_y, optimum (reference)", rref, rref))
for (k in c(1, 3, 10)) {
  f <- q(opal_fit(y, control = list(iter.max = k, eval.max = 2 * k), check = FALSE))
  out <- rbind(out, row(sprintf("random rdev_y, stopped at %d", k), state(f), rref))
}
for (free in c("flat", "sigma_r")) {
  map <- i$map
  if (free == "flat") { m <- matrix(as.integer(map$par_sel), 3); m[1, 3] <- 100L; map$par_sel <- factor(m) }
  else map$log_sigma_r <- NULL
  yy <- q(opal_build(opal_obj(i$data, i$parameters, map, random = "rdev_y")))
  f <- tryCatch(q(opal_fit(yy, check = FALSE)), error = identity)
  if (inherits(f, "error")) { cat(free, conditionMessage(f), "\n"); next }
  out <- rbind(out, row(paste("random rdev_y,", free, if (free == "flat") "parameter" else "estimated"), state(f), rref))
}
print(out, row.names = FALSE)
saveRDS(out, file.path(commandArgs(TRUE)[1], "opaka.rds"))
