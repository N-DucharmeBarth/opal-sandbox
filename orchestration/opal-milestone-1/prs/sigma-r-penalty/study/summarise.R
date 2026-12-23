# Tables from the per-replicate files: Rscript summarise.R [dir] [prefix of the csv files here]
arg <- commandArgs(TRUE); dir <- if (length(arg)) arg[1] else "/home/user/runs/opaka"; tag <- if (length(arg) > 1) arg[2] else "opaka"
x <- do.call(rbind, lapply(list.files(dir, "csv$", full.names = TRUE), function(f) read.csv(f, colClasses = c(method = "character")))) # else "F" is FALSE
num <- vapply(x, is.numeric, NA); x[num] <- lapply(x[num], signif, 6)
x <- x[order(x$sigma_true, -x$info, x$rep, x$method), ]
y <- x; y[num] <- lapply(y[num], signif, 5); y$sec <- round(y$sec, 1)
write.csv(y[setdiff(names(y), c("sd_dev", "pen"))], paste0(tag, "-replicates.csv"), row.names = FALSE, na = "")
z <- qnorm(.975); keys <- unique(x[c("sigma_true", "info", "method")])
x$usable <- with(x, is.finite(sigma) & ok & sigma >= 0.05 & (is.na(settled) | settled) & (is.na(why) | why == ""))
cell <- paste(x$sigma_true, x$info, x$rep)
one <- function(k, common = FALSE) { d <- merge(x, k); n <- nrow(d)
  # No usable answer: failed, sigma_R at a limit or below 0.05, or not settled.
  collapsed <- !is.na(d$sigma) & d$sigma < 0.05
  notsettled <- !is.na(d$settled) & !d$settled & !collapsed
  bad <- is.na(d$sigma) | !d$ok | collapsed | notsettled | d$why != "" & !is.na(d$why)
  g <- d[!bad, ]; m <- nrow(g); rel <- function(v, t) 100 * (v / t - 1); se <- function(v) sd(v) / sqrt(length(v))
  es <- rel(g$sigma, g$sigma_true); eb <- rel(g$B0, g$B0_true); ed <- rel(g$depl, g$depl_true); em <- rel(g$msy, g$msy_true)
  rm <- function(e) sqrt(mean(e^2)); rse <- function(e) sd(e^2) / sqrt(length(e)) / (2 * rm(e))
  cov <- function(v, t, s) { c <- abs(log(v / t)) <= z * s; 100 * mean(c, na.rm = TRUE) }
  every <- d[is.finite(d$B0), ]; ea <- rel(every$B0, every$B0_true); da <- rel(every$depl, every$depl_true)  # collapsed ones too
  data.frame(sigma_true = k$sigma_true, info = k$info, method = k$method, n = n, collapsed = sum(collapsed), not_settled = sum(notsettled), failed = sum(bad & !collapsed & !notsettled), used = m,
    sigma_mean = mean(g$sigma), sigma_bias = mean(es), sigma_bias_mcse = se(es), sigma_rmse = rm(es), sigma_rmse_mcse = rse(es),
    B0_bias = mean(eb), B0_bias_mcse = se(eb), B0_rmse = rm(eb), B0_rmse_mcse = rse(eb), depl_bias = mean(ed), depl_bias_mcse = se(ed), depl_rmse = rm(ed), depl_rmse_mcse = rse(ed),
    msy_bias = mean(em), msy_bias_mcse = se(em), msy_rmse = rm(em), msy_rmse_mcse = rse(em),
    B0_bias_all = mean(ea), B0_rmse_all = rm(ea), depl_bias_all = mean(da), depl_rmse_all = rm(da),
    sigma_cover = if (all(is.na(g$se_ls))) NA else cov(g$sigma, g$sigma_true, g$se_ls), B0_cover = cov(g$B0, g$B0_true, g$se_lB0), depl_cover = cov(g$depl, g$depl_true, g$se_ld),
    refits_01 = median(g$n01, na.rm = TRUE), refits = median(g$n_refits), refits_max = max(c(0, g$n_refits)), sigma_after_1 = mean(g$sigma_1), penalty_on = sum(g$pen > 1e-6, na.rm = TRUE), sec = median(d$sec)) }
# On the same replicates: those in which all methods have a usable answer
# (common), and all but A and B, which often have none (common-CEF).
full <- x
for (v in c("common", "common-CEF")) { need <- if (v == "common") TRUE else !full$method %in% c("A", "B")
  all_ok <- names(which(tapply(full$usable[need], cell[need], all)))
  common <- local({ x <- full[need & cell %in% all_ok, ]; environment(one) <- environment()
    k <- unique(x[c("sigma_true", "info", "method")]); if (nrow(k)) do.call(rbind, lapply(seq_len(nrow(k)), function(i) one(k[i, ]))) })
  if (is.null(common)) next
  common <- common[order(common$sigma_true, -common$info, common$method), ]
  common[vapply(common, is.numeric, NA)] <- lapply(common[vapply(common, is.numeric, NA)], round, 3)
  write.csv(common, paste0(tag, "-summary-", v, ".csv"), row.names = FALSE)
  cat(v, "\n"); print(common[c(1:4, 10:12, 14, 16, 18, 20, 30:32)], row.names = FALSE, digits = 3) }
s <- do.call(rbind, lapply(seq_len(nrow(keys)), function(i) one(keys[i, ]))); s <- s[order(s$sigma_true, -s$info, s$method), ]
s[vapply(s, is.numeric, NA)] <- lapply(s[vapply(s, is.numeric, NA)], round, 3)
write.csv(s, paste0(tag, "-summary.csv"), row.names = FALSE)
print(s[c(1:10, 12, 14, 16, 18, 20)], row.names = FALSE, digits = 3); print(s[c(1:3, 26:38)], row.names = FALSE, digits = 3)
inf <- unique(x[c("sigma_true", "info", "rep", "infeasible", "sd_dev")]); print(aggregate(cbind(redrawn = infeasible, any = infeasible > 0, sd_dev) ~ sigma_true + info, inf, function(v) round(mean(v), 3)))
