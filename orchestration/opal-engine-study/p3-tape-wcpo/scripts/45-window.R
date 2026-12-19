# Deviation-window evidence: per deviation (cohort born at step t, rdev_y[t]) the data curvature (inner-Hessian diagonal - 1/sigma_R^2) and which data see the cohort
# at an age with selectivity > SELMIN (each composition fleet, each index). No fits. DATASET = wcpo | ioyft.
source("/home/user/opal-sandbox/orchestration/opal-engine-study/p3-tape-wcpo/scripts/31-common.R")
DS <- Sys.getenv("DATASET", "wcpo"); SELMIN <- 0.1
if (DS == "ioyft") { D0 <- io_yft_data; P0 <- io_yft_parameters; M0 <- io_yft_map }
if (DS == "wcpo") P0 <- readRDS(file.path(WIN, "11-pen-summary.rds"))$parameters
p3_set_fixed(P0, M0); n <- D0$n_year; na <- D0$n_age
M2 <- M0; M2$log_sigma_r <- NULL
obj <- RTMB::MakeADFun(func = cmb(opal_model, D0), parameters = P0, map = M0, random = "rdev_y", silent = TRUE)   # sigma_R as in the data map
obj$fn(obj$par); fl <- obj$env$last.par.best; sg <- exp(P0$log_sigma_r); cat("sigma_R", sg, "\n")
curv <- function(fl) { H <- as.matrix(forceSymmetric(obj$env$spHess(fl, random = TRUE), "L")); r <- obj$env$random; d <- rep(NA_real_, n); d[seq_len(n)[seq_along(r)]] <- NA; diag(H) - 1 / sg^2 }
r <- obj$env$random; stopifnot(length(r) == n)
Hr <- as.matrix(forceSymmetric(obj$env$spHess(fl, random = TRUE), "L")); dd <- diag(Hr) - 1 / sg^2; e <- eigen(Hr, symmetric = TRUE); load5 <- rowSums(e$vectors[, (length(dd) - 4):length(dd)]^2)
sel <- matrix(obj$report(fl)$sel_fya[, 1, ], D0$n_fishery, na)
seen <- function(fish, step) vapply(seq_len(n), function(t) { a <- pmin(step - t, na); ok <- step > t; sum(ok & sel[cbind(fish, pmax(a, 1))] > SELMIN) }, numeric(1))
res <- data.frame(step = seq_len(n), quarter = qlab(seq_len(n)), data_curv = dd, load_small_eig = load5)
if (DS == "wcpo") { st3 <- stage_setup(3L); p3_set_fixed(st3$P, st3$M); o3 <- st_obj(st3); s <- readRDS(file.path(OUT, "31-stage3-d-final-state.rds")); th <- s$par; names(th) <- names(o3$par); o3 <- st_obj(st3, P = o3$env$parList(par = s$full)); o3$fn(th)
  H3 <- as.matrix(forceSymmetric(o3$env$spHess(o3$env$last.par.best, random = TRUE), "L")); res$data_curv_stage3 <- NA_real_; res$data_curv_stage3[setdiff(seq_len(n), st3$term)] <- diag(H3) - 1 / 0.6^2 }
lf <- D0$lf_fishery; ly <- D0$lf_year; wf <- D0$wf_fishery; wy <- D0$wf_year; cd <- D0$cpue_data
for (f in sort(unique(lf))) res[[paste0("lf_f", f)]] <- seen(rep(f, sum(lf == f)), ly[lf == f]) -> tmp
for (f in sort(unique(lf))) { k <- lf == f; res[[paste0("lf_f", f)]] <- rowSums(sapply(ly[k], function(s) { a <- pmin(s - seq_len(n), na); (s > seq_len(n) & s - seq_len(n) <= na) & sel[cbind(f, pmax(a, 1))] > SELMIN })) }
if (!is.null(wf)) for (f in sort(unique(wf))) { k <- wf == f; res[[paste0("wf_f", f)]] <- rowSums(sapply(wy[k], function(s) { a <- pmin(s - seq_len(n), na); (s > seq_len(n) & s - seq_len(n) <= na) & sel[cbind(f, pmax(a, 1))] > SELMIN })) }
cf <- cd$fishery; cs <- cd$ts; ci <- if ("index" %in% names(cd)) cd$index else rep(1, nrow(cd))
for (i in sort(unique(ci))) { k <- ci == i; res[[paste0("cpue_i", i)]] <- rowSums(sapply(which(k), function(j) { s <- cs[j]; a <- pmin(s - seq_len(n), na); (s > seq_len(n) & s - seq_len(n) <= na) & sel[cbind(cf[j], pmax(a, 1))] > SELMIN })) }
res$n_lf <- rowSums(res[grep("^lf_f", names(res))]); res$n_wf <- if (any(grepl("^wf_f", names(res)))) rowSums(res[grep("^wf_f", names(res))]) else 0; res$n_cpue <- rowSums(res[grep("^cpue_i", names(res))]); res$n_comp <- res$n_lf + res$n_wf
write.csv(res, file.path(OUT, sprintf("45-window-%s.csv", DS)), row.names = FALSE)
cat(sprintf("%s: %d deviations, selectivity threshold %.2f\n", DS, n, SELMIN))
for (thr in c(0, 5, 20)) { pk <- which(res$n_comp <= thr); cat(sprintf("rule n_comp <= %d: picks %d: %s\n", thr, length(pk), if (length(pk)) paste(range(res$quarter[pk]), collapse = " ... ") else "-")); if (length(pk)) cat("   steps:", paste(pk, collapse = " "), "\n") }
for (thr in c(0.5, 1, 2)) { lo <- which(res$data_curv < thr); cat(sprintf("data curvature < %.1f: %d deviations: %s\n", thr, length(lo), paste(lo, collapse = " "))) }
cat("rank correlation of data curvature with n_comp:", cor(res$data_curv, res$n_comp, method = "spearman"), " with n_cpue:", cor(res$data_curv, res$n_cpue, method = "spearman"), "\n")
cat("largest loading in small eigenvectors at steps:", paste(order(-load5)[1:10], collapse = " "), "\n")
png(file.path(dirname(OUT), sprintf("fig-window-%s.png", DS)), 1500, 1000, res = 150); par(mfrow = c(3, 1), mar = c(3, 5, 2, 1))
plot(res$step, res$data_curv, type = "h", ylab = "data curvature", main = sprintf("%s: data curvature of each deviation (penalised point)%s", DS, if (DS == "wcpo") "; red = stage-3 optimum" else "")); if (DS == "wcpo") points(res$step, res$data_curv_stage3, col = 2, pch = 20, cex = 0.4); abline(h = 1, lty = 2)
matplot(res$step, cbind(res$n_lf, res$n_wf, res$n_cpue), type = "l", lty = 1, col = c("#F58518", "#54A24B", "#9C9C9C"), ylab = "observations seeing the cohort", log = "y"); legend("topright", c("length comps", "weight comps", "CPUE"), col = c("#F58518", "#54A24B", "#9C9C9C"), lty = 1, cex = 0.7)
plot(res$step, res$load_small_eig, type = "h", ylab = "loading, 5 smallest eigenvectors", xlab = "cohort born at step (1 = first)"); dev.off()
