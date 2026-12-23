# Part 2 table: percent bias and RMSE against the truth, with Monte Carlo SE.
x <- do.call(rbind, lapply(list.files("/home/user/runs/truncate", "csv$", full.names = TRUE), read.csv))
q <- list(B0 = c("B0", "B0_true"), depl = c("depl", "depl_true"), msy = c("msy", "msy_true"), L50_1 = c("L50_1", "L50_1_true"), W_1 = c("W_1", "W_1_true"), peak_3 = c("peak_3", "peak_3_true"))
x$treat <- factor(x$treat, c("all bins", "accumulate", "truncate (today)", "truncate both"))
r <- do.call(rbind, lapply(split(x, list(x$treat, x$level), drop = TRUE), function(d) { g <- d[d$ok, ]
  v <- lapply(q, function(k) { e <- 100 * (g[[k[1]]] / g[[k[2]]] - 1); c(bias = mean(e), mcse = sd(e) / sqrt(length(e)), median = median(e), rmse = sqrt(mean(e^2))) })
  data.frame(outside = d$level[1], tails = as.character(d$treat[1]), n = nrow(d), failed = sum(!d$ok), at_bound = sum(g$held > 0), out_1 = 100 * (1 - mean(d$n1)), out_3 = 100 * (1 - mean(d$n3)), as.list(unlist(v))) }))
r[vapply(r, is.numeric, NA)] <- lapply(r[vapply(r, is.numeric, NA)], round, 2); write.csv(r, "truncate-summary.csv", row.names = FALSE)
keep <- c("rep", "level", "treat", "ok", "held", names(x)[8:19]); y <- x[keep]; n <- vapply(y, is.numeric, NA); y[n] <- lapply(y[n], signif, 5)
write.csv(y, "truncate-replicates.csv", row.names = FALSE)
print(r[c(1:7, grep("bias|median", names(r)))], row.names = FALSE)
