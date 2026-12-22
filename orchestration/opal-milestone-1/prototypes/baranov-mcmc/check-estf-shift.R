# Why estimated F's posterior differs from Baranov's (depletion 0.52 vs
# 0.43): compares the two modes. (a) Baranov (k = 25) at the estimated-F
# mode's population parameters; (b) the estimated-F prior on log F
# (N(log Fbar, sigma_F) + the sigma_F prior, at the profile sigma_F) for the
# F path that Baranov solves at its own mode and for the estimated-F mode's.
# Rscript --no-init-file check-estf-shift.R
source(file.path(dirname(normalizePath(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE)))), "setup.R"))
dat <- shark_data()
ce <- method_cfgs$estf05_c(); cb <- method_cfgs$baranov_k25()
pe <- to_par(readRDS(file.path(proto_dir, "cache", "mode-estf05_c.rds"))$par, ce)
pb <- to_par(readRDS(file.path(proto_dir, "cache", "mode-baranov_k3.rds"))$par, cb)
base <- c("log_R0", "rec_dev", "sel_a50", "sel_log_slope", "log_q")
pb2 <- pb; for (n in base) pb2[[n]] <- pe[[n]]
dep <- function(r, p) r$ssb[cb$nT] / biology(p, cb)$S0
ra <- run_catch(pb, dat, cb, report = TRUE); rb <- run_catch(pb2, dat, cb, report = TRUE)
cat(sprintf("Baranov at its mode:              nll %.2f  dep %.4f\n", ra$nll, dep(ra, pb)))
cat(sprintf("Baranov at estF mode's parameters: nll %.2f  dep %.4f\n", rb$nll, dep(rb, pb2)))
tr <- new.env(); bs0 <- baranov_solve
rc <- run_catch; ee <- new.env(parent = globalenv())
ee$baranov_solve <- function(...) { o <- bs0(...); tr$F <- rbind(tr$F, o$F); o }
environment(rc) <- ee
invisible(rc(pb, dat, cb))
prior <- function(lF) {
  Fbar <- colMeans(lF); s <- sqrt(mean(sweep(lF, 2, Fbar)^2))
  c(sigma_F = s, neg_log_prior = -sum(dnorm(lF, matrix(rep(Fbar, each = nrow(lF)), nrow(lF)), s, log = TRUE)) -
      dnorm(log(s), log(0.5), 0.5, log = TRUE))
}
cat("F prior, Baranov-mode F path:\n"); print(prior(log(tr$F)))
cat("F prior, estF-mode F path:\n"); print(prior(estf_logF(pe, ce)))
r <- run_estf(pe, dat, ce, report = TRUE)
cat("estF mode: catch residual by decade (mean of fitted/observed - 1):\n")
print(round(tapply(rowMeans(r$cerr), rep(1:5, each = 10), mean), 4))
