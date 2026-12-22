# P3a step 4 (partial): how well do the data inform each recruitment deviation? Data diagonal of the inner Hessian (minus the prior 1/sigma_R^2) at the penalised point, loading in the five smallest eigenvectors, and composition / index coverage.
source("/home/user/opal-sandbox/orchestration/opal-engine-study/p3-tape-wcpo/scripts/31-common.R")
pen <- readRDS(file.path(WIN, "11-pen-summary.rds")); obj <- re_obj(pen$parameters); obj$fn(obj$par); fl <- obj$env$last.par.best
Hr <- as.matrix(forceSymmetric(obj$env$spHess(fl, random = TRUE), "L")); e <- eigen(Hr, symmetric = TRUE); n <- 268
dd <- diag(Hr) - 1 / 0.6^2; load5 <- rowSums(e$vectors[, (n - 4):n]^2)
# off-diagonal data coupling of a step with its neighbours (adjacent quarters)
cov_ <- function(d, nm) { y <- d[[paste0(nm, "_year")]]; f <- d[[paste0(nm, "_fishery")]]; tapply(y, f, function(v) c(min(v), max(v), length(v))) }
lf <- cov_(D0, "lf"); wf <- cov_(D0, "wf"); cat("length comps (fishery: first step, last step, n):\n"); print(do.call(rbind, lf)); cat("weight comps:\n"); print(do.call(rbind, wf))
ci <- aggregate(year ~ index, D0$cpue_data, function(v) c(min(v), max(v)))  # year = calendar year, ts = step
cat("cpue by index (first, last calendar year):\n"); print(ci)
blk <- split(seq_len(n), ceiling(seq_len(n) / 20)); tab <- do.call(rbind, lapply(blk, function(i) data.frame(steps = sprintf("%s - %s", qlab(min(i)), qlab(max(i))), data_diag_median = median(dd[i]), data_diag_min = min(dd[i]), small_eig_loading = sum(load5[i]))))
print(tab, row.names = FALSE)
last <- max(c(unlist(D0$lf_year), unlist(D0$wf_year))); cat("last composition step", last, " last cpue step", max(D0$cpue_data$ts), "\n")
cat("last 16 steps: data diagonal minus prior:\n"); print(round(setNames(dd[253:268], qlab(253:268)), 2)); cat("first 12 steps:\n"); print(round(setNames(dd[1:12], qlab(1:12)), 2))
cat("steps with data diagonal < 0.1 (uninformed):", qlab(which(dd < 0.1)), "\n")
saveRDS(list(dd = dd, load5 = load5), file.path(OUT, "44-informedness.rds"))
png("/home/user/opal-sandbox/orchestration/opal-engine-study/p3-tape-wcpo/fig-deviation-informedness.png", 1500, 700, res = 150); par(mfrow = c(2, 1), mar = c(3, 4.5, 2, 1))
plot(dd, type = "h", xlab = "", ylab = "data curvature of rdev (H diag - 1/sigma^2)", main = "Information in the data about each recruitment deviation (penalised point)"); abline(h = 0, col = 2)
plot(load5, type = "h", xlab = "quarter step (1 = 1952 Q1)", ylab = "loading in 5 smallest eigenvectors"); dev.off()
