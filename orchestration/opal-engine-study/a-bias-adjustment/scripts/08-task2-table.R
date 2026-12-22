# Task 2 tables: Laplace fits with the model's ramp vs bias_adj_y = 1 (sigma_R estimated, and sigma_R held at the model's value)
source("/home/user/wt-a/orchestration/opal-engine-study/a-bias-adjustment/scripts/00-common.R"); options(width = 220)
keys <- c("B0", "sigma_r", "depl_term", "msy", "b_msy", "term_b_bmsy", "mean_rec", "mean_rec_over_R0")
rows <- list(); fits <- list()
for (nm in c("opaka", "npo-swo", "io-yft-c2", "epo-bet")) for (sfx in c("", "-fix")) {
  f1 <- file.path(OUT, sprintf("02-%s-ramp%s.rds", nm, sfx)); f2 <- file.path(OUT, sprintf("02-%s-full%s.rds", nm, sfx)); if (!file.exists(f1) || !file.exists(f2)) next
  a <- readRDS(f1); b <- readRDS(f2); lab <- paste0(nm, if (sfx == "") " (sigma_R est.)" else " (sigma_R fixed)")
  info <- function(x) c(finished = x$finished, sec = round(x$sec), ng = x$ng, maxgr = signif(x$maxgr_final, 3), obj = round(x$objective, 3))
  fits[[lab]] <- rbind(ramp = info(a), full = info(b))
  rows[[lab]] <- rbind(`ramp` = a$qty[keys], `b=1` = b$qty[keys], `% change` = 100 * (b$qty[keys] / a$qty[keys] - 1)) }
for (k in names(rows)) { cat("\n==", k, "\n"); print(signif(rows[[k]], 5)); print(fits[[k]]) }
saveRDS(list(rows = rows, fits = fits), file.path(OUT, "08-task2-table.rds"))
