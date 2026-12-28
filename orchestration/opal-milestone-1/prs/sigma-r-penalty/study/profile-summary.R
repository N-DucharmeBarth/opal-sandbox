# Answers in the profiles of profile-collapse.R, next to what the refits did.
fs <- commandArgs(TRUE); if (!length(fs)) fs <- list.files(".", "^profile-[0-9]+-[0-9]+\\.csv$")
p <- do.call(rbind, lapply(fs, read.csv)); r <- read.csv("opaka-replicates.csv")
cr <- function(s, v) { i <- which(head(v, -1) < 0 & tail(v, -1) >= 0)
  if (!length(i)) return("none"); paste(round(exp(log(s[i]) - v[i] * (log(s[i + 1]) - log(s[i])) / (v[i + 1] - v[i])), 2), collapse = " ") }
out <- do.call(rbind, lapply(split(p, list(p$sigma_true, p$info, p$rep), drop = TRUE), function(d) {
  n <- nrow(d); i <- 2:(n - 1); lm <- i[d$profC[i] < d$profC[i - 1] & d$profC[i] < d$profC[i + 1]]
  g <- function(m) { x <- r[r$sigma_true == d$sigma_true[1] & r$info == d$info[1] & r$rep == d$rep[1] & r$method == m, ]
    if (!nrow(x)) NA else if (isTRUE(as.logical(x$at_low))) "collapsed" else paste0(signif(x$sigma, 3), if (isFALSE(as.logical(x$settled))) " (not settled)") }
  data.frame(sigma_true = d$sigma_true[1], info = d$info[1], rep = d$rep[1], min_A = cr(d$sigma, d$slope_A), min_B = cr(d$sigma, d$slope_B),
    min_C = cr(d$sigma, d$slope_C), min_C_b_of_F = if (length(lm)) paste(round(d$sigma[lm], 2), collapse = " ") else "none",
    A = g("A"), B = g("B"), C = g("C"), E = g("E"), F = g("F"), all_ok = all(d$ok)) }))
out <- out[order(out$sigma_true, -out$info, out$rep), ]
write.csv(out, "profile-summary.csv", row.names = FALSE); options(width = 200); print(out, row.names = FALSE)
