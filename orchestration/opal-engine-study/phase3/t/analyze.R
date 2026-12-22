# Worker T: collect output/fit-*.rds into output/summary.csv and agreement.csv
T_DIR <- "/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/t"
fs <- list.files(file.path(T_DIR, "output"), "^fit-.*\\.rds$", full.names = TRUE)
R <- lapply(fs, function(f) { x <- readRDS(f); r <- x$res; if (is.null(r$final_objective) && !is.null(x$best)) r$final_objective <- x$best$f; r$par <- list(x$par); r$f <- f; r })
cols <- c("label", "model", "fit", "driver", "optset", "wall_min", "pen_s", "hess_s", "lap_s", "build_s", "iterations", "fn_calls", "gr_calls", "capped",
          "final_objective", "max_grad", "max_grad_projected", "peak_mem_mb", "B0", "depletion_final", "sigma_r", "n_random", "restarted", "load_start", "load_mean", "load_end")
S <- do.call(rbind, lapply(R, function(r) { v <- lapply(cols, function(c) if (is.null(r[[c]])) NA else r[[c]]); names(v) <- cols; as.data.frame(v) }))
S <- S[order(S$model, S$fit, S$optset, S$driver), ]
write.csv(S, file.path(T_DIR, "output", "summary.csv"), row.names = FALSE); print(S, digits = 6, row.names = FALSE)
# agreement: within a model/fit group, against the first row
agree <- do.call(rbind, lapply(split(R, vapply(R, function(r) paste(r$model, r$fit, grepl("step", r$label)), "")), function(g) {
  ref <- g[[1]]; do.call(rbind, lapply(g, function(r) { p <- r$par[[1]]; q <- ref$par[[1]]
    ok <- length(p) == length(q) && !is.null(p) && !is.null(q)
    data.frame(label = r$label, ref = ref$label, d_obj = if (is.null(r$final_objective)) NA else r$final_objective - ref$final_objective,
               max_rel_par = if (ok) max(abs(p - q) / pmax(abs(q), 1e-8)) else NA, max_abs_par = if (ok) max(abs(p - q)) else NA, capped = r$capped) })) }))
write.csv(agree, file.path(T_DIR, "output", "agreement.csv"), row.names = FALSE); print(agree, digits = 4, row.names = FALSE)
