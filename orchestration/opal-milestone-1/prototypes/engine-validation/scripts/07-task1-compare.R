# Task 1 summary: reads output/t1-<model>-<variant>.rds, computes SE (Schur complement of the joint Hessian at the reference solution),
# largest parameter differences in SE units between the variants, and writes output/t1-summary.rds and t1-summary.csv.
source("/home/user/opal-sandbox/orchestration/opal-milestone-1/prototypes/engine-validation/scripts/02-laplace-lib.R")
models <- commandArgs(TRUE); if (!length(models)) models <- c("opaka", "npo-swo", "epo-bet", "wcpo-bet", "io-yft")
rows <- list(); diffs <- list()
for (nm in models) {
  fs <- sapply(c("a", "b", "c", "d"), function(v) file.path(OUT, sprintf("t1-%s-%s.rds", nm, v))); R <- lapply(fs, function(f) if (file.exists(f)) readRDS(f) else NULL)
  if (nm == "io-yft") {   # (a) from the measurement run (same warm start, same bounds): 02b-re-warm.rds
    w <- readRDS(file.path(REF, "02b-re-warm.rds")); sd0 <- readRDS(file.path(REF, "02b-re-warm-sd.rds"))
    R$a <- list(variant = "a", finished = TRUE, sec = w$sec, iter = w$opt$iterations, nf = w$nf, ng = w$ng, objective = w$opt$objective, par = w$opt$par, full = sd0$par, names = w$par_names, from_run = TRUE, load = NA, build_sec = w$build, n_random = 256, n_fixed = length(w$opt$par)) }
  R <- Filter(Negate(is.null), R); if (!length(R)) next
  m <- model_inputs(nm); refv <- intersect(c("c", "b", "a"), names(R))[1]; se <- tryCatch(schur_se(m, R[[refv]]$full), error = function(e) { cat("SE failed:", conditionMessage(e), "\n"); NULL })
  fixn <- R[[refv]]$names; se_f <- se
  for (v in names(R)) { r <- R[[v]]; rows[[paste(nm, v)]] <- data.frame(model = nm, variant = v, n_random = r$n_random %||% NA, n_fixed = r$n_fixed %||% length(r$par), finished = r$finished, capped = r$capped %||% FALSE, iterations = r$iter %||% NA, fn_calls = r$nf, gr_calls = r$ng, hessians = r$nH %||% NA, fit_sec = r$sec, build_sec = r$build_sec %||% NA, objective = r$objective, load_end = r$load %||% NA, pen_gr_ms = r$pen_gr_ms %||% NA, outside_bounds = length(r$outside_bounds %||% integer(0))) }
  vs <- names(R); for (i in seq_along(vs)) for (j in seq_along(vs)) if (i < j) { a <- R[[vs[i]]]; b <- R[[vs[j]]]; d <- abs(a$par - b$par); at <- a$bounds$names
    lo <- if (!is.null(a$bounds)) a$bounds$lower else rep(-Inf, length(d)); up <- if (!is.null(a$bounds)) a$bounds$upper else rep(Inf, length(d))
    atb <- (a$par <= lo + 1e-6 | a$par >= up - 1e-6) | (b$par <= lo + 1e-6 | b$par >= up - 1e-6)
    z <- if (!is.null(se_f)) d / se_f else rep(NA, length(d)); diffs[[paste(nm, vs[i], vs[j])]] <- data.frame(model = nm, pair = paste0(vs[i], "-", vs[j]), max_diff_se_all = max(z, na.rm = TRUE), max_diff_se_interior = if (any(!atb & !is.na(z))) max(z[!atb], na.rm = TRUE) else NA, n_unidentified = sum(is.na(se_f)), n_at_bound = sum(atb), worst_par = names(a$par)[which.max(z)], obj_diff = a$objective - b$objective) }
}
S <- do.call(rbind, rows); D <- do.call(rbind, diffs); rownames(S) <- rownames(D) <- NULL; print(S, digits = 8); print(D)
saveRDS(list(summary = S, diffs = D), file.path(OUT, "t1-summary.rds")); write.csv(S, file.path(OUT, "t1-summary.csv"), row.names = FALSE); write.csv(D, file.path(OUT, "t1-diffs.csv"), row.names = FALSE)
