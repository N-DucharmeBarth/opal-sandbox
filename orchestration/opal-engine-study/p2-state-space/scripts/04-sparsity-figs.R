# Sparsity pattern of the RE Hessian at T = 256, time-ordered (all states of step t together), both formulations; time bandwidth.
here <- Sys.getenv("P2_DIR", "/home/user/opal-sandbox/orchestration/opal-engine-study/p2-state-space")
source(file.path(here, "scripts/model.R")); T <- 256L; dat <- subset_data(readRDS(file.path(here, "output/simdata.rds")), T)
get_H <- function(form, comp) { invisible(TMB::config(tmbad.sparse_hessian_compress = comp, DLL = "RTMB"))
  p <- init_par(dat, form, TRUE, truth = TRUE); obj <- MakeADFun(make_nll(dat, form, TRUE), p, random = random_names(form, TRUE), silent = TRUE)
  H <- Matrix::forceSymmetric(obj$env$spHess(obj$env$last.par, random = TRUE), "L"); nm <- names(p); sz <- sapply(p, length); r <- obj$env$random
  # time of each random element (flattened parameter vector order)
  tm <- unlist(lapply(names(p), function(n) { if (n == "logF") rep(1:T, each = NF) else if (n == "logN") rep(1:T, each = A) else if (n == "eps") 1:T else NULL }))
  list(H = H, t = tm, r = r, names = nm, tm_all = tm) }
fig <- function(res, form, ttl, f) { H <- res$H; tt <- res$tm_all[res$r - min(res$r) + 1L]
  tt <- res$t; o <- order(tt, seq_along(tt)); Ho <- H[o, o]; Tm <- as(as(Ho != 0, "generalMatrix"), "TsparseMatrix"); ts <- tt[o]
  dt <- abs(ts[Tm@i + 1L] - ts[Tm@j + 1L]); list(maxdt = max(dt), nnz = length(Tm@i), k = nrow(H), Tm = Tm, ts = ts) }
a <- get_H("ss", 0L); b <- get_H("cur", 1L); fa <- fig(a, "ss"); fb <- fig(b, "cur")
cat(sprintf("ss: k=%d nnz(full)=%d density=%.4f max |dt| between coupled states = %d steps\n", fa$k, fa$nnz, fa$nnz / fa$k^2, fa$maxdt))
cat(sprintf("cur: k=%d nnz(full)=%d density=%.4f max |dt| = %d steps\n", fb$k, fb$nnz, fb$nnz / fb$k^2, fb$maxdt))
write.csv(data.frame(form = c("ss", "cur"), k = c(fa$k, fb$k), nnz_full = c(fa$nnz, fb$nnz), density = c(fa$nnz / fa$k^2, fb$nnz / fb$k^2), max_dt_steps = c(fa$maxdt, fb$maxdt)), file.path(here, "output/sparsity-T256.csv"), row.names = FALSE)
png(file.path(here, "output/sparsity-T256.png"), 1500, 760, res = 130); par(mfrow = c(1, 3), mar = c(4, 4, 3, 1))
pp <- function(f, ttl, lim = NULL) { Tm <- f$Tm; sel <- if (is.null(lim)) rep(TRUE, length(Tm@i)) else Tm@i < lim & Tm@j < lim; n <- if (is.null(lim)) f$k else lim
  plot(Tm@j[sel] + 1, Tm@i[sel] + 1, pch = ".", cex = if (is.null(lim)) 1 else 4, xlim = c(1, n), ylim = c(n, 1), xlab = "random effect (ordered by time step)", ylab = "random effect", main = ttl, asp = 1) }
pp(fa, sprintf("State-space, T=256, k=%d\n(nonzeros %.2f%%)", fa$k, 100 * fa$nnz / fa$k^2)); pp(fa, "State-space, first 8 time steps (zoom)", lim = 8 * (A + NF))
pp(fb, sprintf("Current formulation, T=256, k=%d\n(nonzeros %.1f%%)", fb$k, 100 * fb$nnz / fb$k^2)); dev.off()
