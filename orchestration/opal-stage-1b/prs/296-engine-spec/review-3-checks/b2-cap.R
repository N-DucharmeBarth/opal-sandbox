# Usage: Rscript --no-init-file <this file>
# Review 3, B2: the reciprocal cap of section 5, own code.
suppressMessages(library(RTMB))
cap <- function(h, eps) { x <- (h / (1 - eps * log(2)) - 1) / eps; 1 / (1 + eps * (pmax(0, x) + log1p(exp(-abs(x))))) }
hs <- c(0, 10^(-17:-1), seq(0.2, 1.5, 0.001), 10^(1:200))
for (eps in c(0.001, 0.02, 0.05)) {
  k <- cap(hs, eps); r <- hs * k; hl <- 1 - eps * log(2)
  cat(sprintf("eps %.3f: cap in [%.3g, %.17g], in (0,1] %s; rate non-decreasing (to 1e-15) %s, max rate - hlim %.2g, below 1 %s\n", eps, min(k), max(k), all(k > 0 & k <= 1), all(diff(r) >= -1e-15), max(r) - hl, all(r < 1)))
  bad <- 0
  for (h in c(0, 1e-17, 1e-13, 1e-6, .3, .9, .99, .9993, 1, 1.05, 2, 10, 1e3, 1e13, 1e17, 1e50, 1e200)) {
    f <- function(p) { "[<-" <- ADoverload("[<-"); H <- exp(p$x) * h * c(.2, .7, 1); hm <- max(H)
      sum(log(1 - H / (1 + eps * RTMB::logspace_add(0, (hm / (1 - eps * log(2)) - 1) / eps)))) }
    o <- MakeADFun(f, list(x = 0), silent = TRUE); v <- c(o$fn(0), o$gr(0), o$he(0))
    fd <- (o$fn(1e-5) - o$fn(-1e-5)) / 2e-5
    if (any(!is.finite(v)) || abs(v[2] - fd) > 1e-4 * max(1, abs(v[2]))) { bad <- bad + 1; cat("   hmax", h, "value, gradient, Hessian", v, "fd", fd, "\n") }
  }
  cat("   tape: states of 17 not finite or gradient off:", bad, "\n")
}
cat("cut (1 - cap) at 0.9, 0.95 and sharpness 50:", signif(1 - cap(c(.9, .95), .02), 3), "\n")
h <- seq(.3, 1, 1e-5); for (e in c(.001, .02)) cat("eps", e, "first hmax with 1-cap > 1e-16, 1e-10:", sapply(c(1e-16, 1e-10), function(t) h[which(1 - cap(h, e) > t)[1]]), "\n")
cat("cut at hmax 0.96, eps .001:", 1 - cap(.96, .001), " hlim", 1 - .001 * log(2), "\n")
