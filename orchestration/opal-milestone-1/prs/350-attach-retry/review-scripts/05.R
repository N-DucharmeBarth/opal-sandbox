library(opal, lib.loc = "/tmp/lib-pr")
s <- readRDS("/tmp/rv/small-fits.rds"); p <- s$plain; r <- s$ret
cmp <- function(a, b) { a <- unlist(a); b <- unlist(b); ok <- is.finite(a) & is.finite(b)
  c(n = length(a), max_abs = max(abs(a[ok]-b[ok])), max_rel = max(abs(a[ok]-b[ok])/pmax(abs(a[ok]),1e-12)), same_na = identical(is.na(a), is.na(b))) }
rp <- opal_report(p); rr <- opal_report(r)
nm <- intersect(names(rp), names(rr)); nm <- nm[vapply(rp[nm], is.numeric, NA)]
print(round(t(sapply(nm[1:min(8,length(nm))], function(k) cmp(rp[[k]], rr[[k]]))), 14))
t0 <- proc.time()[[3]]
op <- suppressWarnings(suppressMessages(opal_osa(p))); orr <- suppressWarnings(suppressMessages(opal_osa(r)))
cat("osa time", proc.time()[[3]] - t0, "\n")
dp <- op$derived$osa; dr <- orr$derived$osa
str(dp, max.level = 2, list.len = 6)
cat("osa residuals:\n"); print(rbind(plain = dp$result$residuals$residual, retried = dr$result$residuals$residual))
cat("fit identity equal:", identical(op$derived$osa$identity$fit, orr$derived$osa$identity$fit), "\n")
sp <- { o <- opal_rtmb(p); set.seed(1); o$simulate(o$env$last.par.best) }
sr <- { o <- opal_rtmb(r); set.seed(1); o$simulate(o$env$last.par.best) }
nm <- names(sp)[vapply(sp, is.numeric, NA)]
print(round(t(sapply(nm, function(k) cmp(sp[[k]], sr[[k]]))), 14)[1:min(10, length(nm)),])
