# The Dirichlet-multinomial of the note against RTMBdist::ddirmult() and its limits.
source("common.R")
dm <- function(x, p, theta, n = sum(x)) {
  lgamma(n + 1) - sum(lgamma(x + 1)) + lgamma(theta) - lgamma(n + theta) +
    sum(lgamma(x + theta * p) - lgamma(theta * p))
}
dd <- function(x, p, theta) RTMBdist::ddirmult(x, sum(x), theta * p, log = TRUE)
x <- c(6, 3, 1, 0, 0)
raw <- c(0.5, 0.3, 0.15, 0.05, 1e-8)
p <- raw / sum(raw)
theta <- c(0.01, 1, 50, exp(9))
differ <- function(p) max(abs(sapply(theta, function(t) dm(x, p, t) - dd(x, p, t))))
cat("largest difference from ddirmult(), theta 0.01 to e^9:", differ(p), "\n")
cat("the same when p sums to 1 + 1e-8:", differ(raw), "\n")
cat("multinomial", dmultinom(x, prob = p, log = TRUE), "and DM at theta 1e4, 1e6, 1e8:",
    sapply(c(1e4, 1e6, 1e8), function(t) dm(x, p, t)), "\n")

all <- as.matrix(expand.grid(0:3, 0:3, 0:3))
all <- all[rowSums(all) == 3, ]
q <- c(0.6, 0.3, 0.1)
cat("sum over all samples of 3 fish: multinomial", sum(apply(all, 1, dmultinom, prob = q)),
    " DM", sum(apply(all, 1, function(x) exp(dm(x, q, 5)))), "\n")
for (n in c(0.5, 2.5, 10.5)) {
  f <- function(x) exp(lgamma(n + 1) - lgamma(x + 1) - lgamma(n - x + 1) +
                         x * log(0.7) + (n - x) * log(0.3))
  cat("n =", n, ": integral of the two-bin multinomial over real counts",
      integrate(f, 0, n)$value, "\n")
}
for (n in c(1e3, 1e5, 1e7)) {
  cat("n =", n, ": lgamma(n + 1) times machine precision",
      lgamma(n + 1) * .Machine$double.eps, "\n")
}

cat("DM of (0.4, 2) on the tape at a small p of bin 1: value, gradient (log p, log theta)\n")
for (l in c(-10, -300, -700)) for (t in c(-9, 9)) {
  obj <- MakeADFun(function(par) {
    p <- c(exp(par$l), 1)
    p <- p / sum(p)
    -dm(c(0.4, 2), p, exp(par$t))
  }, list(l = l, t = t), silent = TRUE)
  cat(sprintf("log p %5g, log theta %2g:", l, t), obj$fn(), "|", obj$gr(), "\n")
}
