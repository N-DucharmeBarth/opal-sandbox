# Plain against secant steps of the prototype (proto.R), same data sets.
f <- list.files(commandArgs(TRUE)[1], "rds$", full.names = TRUE); x <- lapply(f, readRDS)
d <- do.call(rbind, lapply(x, function(z) do.call(rbind, lapply(names(z$res), function(k) { r <- z$res[[k]]
  p <- if (is.data.frame(r$path)) r$path
  n1 <- if (!is.null(p)) which(abs(p$r) <= 1e-3 & p$db <= 1e-3)[1] else NA   # the study's own rule
  data.frame(sigma = z$sigma, info = z$info, rep = z$rep, method = sub(" .*", "", k), steps = sub(".* ", "", k), why = r$why,
             answer = r$sigma, n = r$n, n_study = n1, at_study = if (is.na(n1)) NA else p$s[n1], slope = if (is.null(r$slope)) NA else r$slope, sec = r$sec) }))))
write.csv(d, commandArgs(TRUE)[2], row.names = FALSE)
cat(length(f), "data sets\n"); print(table(d$method, d$steps, d$why))
w <- merge(d[d$steps == "secant", ], d[d$steps == "plain", ], by = c("sigma", "info", "rep", "method"))
print(aggregate(cbind(n.x, n.y) ~ info + sigma + method, w, function(v) c(median(v), max(v))))
print(aggregate(cbind(sec.x, sec.y) ~ method, w, median))
b <- w[w$why.x == "settled" & w$why.y == "settled", ]; cat("largest difference of log answer, both settled:", max(abs(log(b$answer.x / b$answer.y))), "\n")
cat("plain settled, secant not:", sum(w$why.y == "settled" & w$why.x != "settled"), " secant settled, plain not:", sum(w$why.x == "settled" & w$why.y != "settled"), "\n")
e <- log(w$at_study.y / w$answer.x); cat("plain steps stopped by the study's rule, distance to the answer: median", median(abs(e), na.rm = TRUE), "max", max(abs(e), na.rm = TRUE), "\n")
cat("slopes at the answers: ", range(d$slope[d$steps == "secant" & d$why == "settled"]), "\n")
