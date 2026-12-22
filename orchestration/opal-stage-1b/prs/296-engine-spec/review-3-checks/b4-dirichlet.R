# Usage: Rscript --no-init-file <this file>
# Review 3, B4: own check. fitted: draw from p with the constant, not added again (R54);
# real: what setup does to observed data: draw from the model without the constant, add it (both sides).
K <- 25; S <- 50
pr <- function(m, s, k) { e <- c(-Inf, (k[-1] - .5), Inf); diff(pnorm(e, m, s)) }
fl <- function(p, a) (p + a) / (1 + length(p) * a)
one <- function(n, th, a, k, rule) { p <- pr(12, 1.8, k); q <- if (rule == "fitted") fl(p, a) else p
  X <- replicate(S, { g <- rgamma(length(q), n * th * q); x <- g / sum(g); if (rule == "fitted") pmax(x, .Machine$double.xmin) else fl(x, a) }); L <- rowSums(log(X))
  f <- function(z) { al <- n * exp(z[3]) * fl(pr(z[1], exp(z[2]), k), a); -(S * (lgamma(sum(al)) - sum(lgamma(al))) + sum((al - 1) * L)) }
  o <- nlminb(c(12.2, log(2), log(th * 1.5)), f); c(exp(o$par[2]), exp(o$par[3])) }
set.seed(7); cat("   n theta      a tails   smallest alpha   raised(theory) | fitted: SD  theta/true | real data: SD  theta/true\n")
for (n in c(200, 30)) for (th in c(10, 1)) for (tl in c("empty", "pooled")) for (a in c(1e-8, 1e-5, 1e-3)) {
  k <- if (tl == "empty") 1:K else 8:16; al <- min(n * th * fl(pr(12, 1.8, k), a))
  r <- sapply(c("fitted", "real"), function(u) rowMeans(replicate(25, one(n, th, a, k, u))))
  cat(sprintf("%4d %5g %6g %-6s %12.2g %12.2g       | %.3f %6.2f          | %.3f %6.2f\n", n, th, a, tl, al, exp(log(.Machine$double.xmin) * al), r[1, 1], r[2, 1] / th, r[1, 2], r[2, 2] / th)) }
cat("\nThe rows with a wide SD: median and range over 25 data sets, real data, a = 1e-8, empty tails\n")
for (n in c(200, 30)) for (th in c(10, 1)) { r <- replicate(25, one(n, th, 1e-8, 1:K, "real")); cat(sprintf("n %d theta %g: SD %.2f (%.2f-%.2f), theta/true %.2f (%.2f-%.2f)\n", n, th, median(r[1, ]), min(r[1, ]), max(r[1, ]), median(r[2, ]) / th, min(r[2, ]) / th, max(r[2, ]) / th)) }
