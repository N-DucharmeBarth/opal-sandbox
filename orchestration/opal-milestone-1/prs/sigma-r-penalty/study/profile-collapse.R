# Is a collapse a missing answer or only the path of the refits? Rscript profile-collapse.R <from> <to>
# On a grid of sigma_R (fixed), everything else is fitted; b is 1 (A) or
# settled at that sigma_R (B, C). The slope in log(sigma_R) of each method's
# objective there is 0 at an answer: it goes from - to + at a minimum.
# profC: C's objective itself with b held at F's settled values.
source("lib.R"); a <- as.integer(commandArgs(TRUE)); m <- load_opaka(); osim <- make_obj(m, m$data, m$par)
ti <- tape_info(m, osim); nd <- length(ti$dev); st <- m$par; st$rdev_y[] <- 0; st$init_rdev_a[] <- 0
grid <- exp(seq(log(.05), log(1.5), length.out = 18)); res <- NULL
for (sc in list(c(.3, 1), c(.3, .1), c(.6, .1))) for (r in a[1]:a[2]) {
  s <- simulate_rep(m, osim, sc[1], sc[2], seed = 1e5 * sc[1] * 10 + r); obj <- make_obj(m, s$data, m$par)
  f0 <- fit_pen(obj, ti, full_par(m, obj, st), rep(1, nd), sigma = .6); bF <- iterate("F", obj, ti, f0)$par[ti$isb]
  f <- fA <- fC <- f0
  for (g in rev(grid)) { fA <- fit_pen(obj, ti, fA$par, rep(1, nd), sigma = g); f <- iterate("D", obj, ti, fA, g)
    fC <- fit_pen(obj, ti, fA$par, bF, sigma = g)
    sl <- as.vector(obj$gr(f$par))[ti$js]; b <- f$par[ti$isb]
    res <- rbind(res, data.frame(sigma_true = sc[1], info = sc[2], rep = r, sigma = g, slope_A = as.vector(obj$gr(fA$par))[ti$js],
      slope_B = sl, slope_C = sl - (nd - sum(b)), sumb = sum(b), profC = fC$obj - (nd - sum(bF)) * log(g), ok = fA$ok && f$ok && fC$ok)) } }
res <- res[order(res$sigma_true, -res$info, res$rep, res$sigma), ]
write.csv(data.frame(lapply(res, signif, 6)), sprintf("profile-%d-%d.csv", a[1], a[2]), row.names = FALSE)
