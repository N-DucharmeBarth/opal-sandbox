here <- Sys.getenv("P2_DIR", "/home/user/opal-sandbox/orchestration/opal-engine-study/p2-state-space")
fs <- list.files(file.path(here, "output"), "^res-.*rds$", full.names = TRUE)
g <- function(x, n) if (is.null(x[[n]])) NA_real_ else x[[n]]
tab <- do.call(rbind, lapply(fs, function(f) { x <- readRDS(f)
  data.frame(label = x$label, form = x$form, T = x$T, Frand = x$Frand, compress = x$compress, k = g(x, "k"), tape_lines = g(x, "tape_lines"), build_s = g(x, "build"),
    hess_first_s = g(x, "hess_first"), hess_steady_s = g(x, "hess_steady"), nnz_lower = g(x, "nnz_lower"), density = g(x, "density"), bandwidth_natural = g(x, "bandwidth"),
    chol_nnz = g(x, "chol_nnz"), inner_true_its = g(x$inner_true, "its"), inner_true_s = g(x$inner_true, "sec"), inner_init_its = g(x$inner_init, "its"), inner_init_s = g(x$inner_init, "sec"),
    fn_s = g(x, "fn_median"), gr_s = g(x, "gr_median"), outer_s = g(x, "outer_median"), n_outer_rep = length(x$fn_times), peak_mem_GB = g(x, "hwm_end"), peak_mem_after_hess_GB = g(x, "hwm_hess"),
    load_start = g(x, "load_start"), load_end = g(x, "load_end"), stringsAsFactors = FALSE) }))
tab <- tab[order(tab$form, tab$Frand, tab$compress, tab$T), ]; write.csv(tab, file.path(here, "output/table.csv"), row.names = FALSE)
fit <- function(d, col) { d <- d[is.finite(d[[col]]) & d[[col]] > 0, ]; if (nrow(d) < 3) return(c(b = NA, lo = NA, hi = NA, n = nrow(d)))
  m <- lm(log(d[[col]]) ~ log(d$T)); ci <- confint(m)[2, ]; c(b = unname(coef(m)[2]), lo = ci[1], hi = ci[2], n = nrow(d)) }
cols <- c("tape_lines", "build_s", "hess_first_s", "hess_steady_s", "inner_true_s", "fn_s", "gr_s", "outer_s", "peak_mem_GB", "nnz_lower", "chol_nnz")
ex <- do.call(rbind, lapply(split(tab[tab$T >= 256, ], list(tab$form[tab$T >= 256], tab$Frand[tab$T >= 256], tab$compress[tab$T >= 256]), drop = TRUE), function(d) { if (nrow(d) < 3) return(NULL)
  r <- t(sapply(cols, function(cn) fit(d, cn))); data.frame(form = d$form[1], Frand = d$Frand[1], compress = d$compress[1], cost = cols, round(r, 2), row.names = NULL) }))
write.csv(ex, file.path(here, "output/exponents.csv"), row.names = FALSE); print(tab[, c("label", "k", "tape_lines", "hess_first_s", "hess_steady_s", "density", "fn_s", "gr_s", "outer_s", "peak_mem_GB")]); print(ex)
# S's opal points (output/table.csv of s-scaling, simulated series, steady Hessian and outer iteration in s)
S <- data.frame(k = c(256, 512, 1024, 2048), steady = c(3.9, 14.7, 63.0, 235), first = c(41, 146, 659, 2548), outer = c(34.5, 185, 675, NA))
tab$series <- ifelse(tab$form == "ss", ifelse(tab$compress == 0, "ss c0", "ss c1"), "cur c1"); main <- tab[tab$Frand == 1 & tab$T >= 256 & tab$series %in% c("ss c0", "ss c1", "cur c1"), ]
cols2 <- c("ss c0" = "#0072B2", "ss c1" = "#56B4E9", "cur c1" = "#D55E00")
png(file.path(here, "output/cost-vs-T.png"), 1500, 560, res = 130); par(mfrow = c(1, 3), mar = c(4.2, 4.2, 2.5, 0.8))
pl <- function(col, ttl, Sx = NULL, Sy = NULL) { y <- main[[col]]; plot(NA, xlim = range(main$T) * c(0.85, 1.2), ylim = range(c(y, Sy), na.rm = TRUE) * c(0.7, 1.4), log = "xy", xlab = "T (time steps; random effects k differ, see text)", ylab = "seconds", main = ttl)
  for (fm in names(cols2)) { d <- main[main$series == fm & is.finite(main[[col]]), ]; if (nrow(d)) { points(d$T, d[[col]], pch = 19, col = cols2[fm]); lines(d$T, d[[col]], col = cols2[fm]) } }
  if (!is.null(Sx)) points(Sx, Sy, pch = 4, lwd = 2, col = "grey30"); grid() }
pl("hess_steady_s", "Steady RE Hessian", S$k, S$steady); legend("topleft", c("state-space, compress off", "state-space, compress on", "current form., compress on", "opal io-yft (S; x = k)"), col = c(cols2, "grey30"), pch = c(19, 19, 19, 4), bty = "n", cex = 0.8)
pl("outer_s", "One outer iteration (fn + gr)", S$k, S$outer); pl("hess_first_s", "First Hessian (incl. sparse-Hessian taping)", S$k, S$first); dev.off()
