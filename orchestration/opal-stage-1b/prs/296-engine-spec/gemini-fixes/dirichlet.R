# Gemini B4: rules for simulating Dirichlet proportions and refitting them.
# Plain R, no opal. A normal length distribution (mean 10, SD 1.5, 20 bins), n = 200,
# theta = 10, 40 samples per data set; mean, SD and theta estimated together.
# Rules:
#  before     draw from p without the constant; setup adds the constant (R54 at 14d5618c)
#  again      draw with the constant in p, zeros raised to the smallest double; constant added again
#  as_drawn   the same draw, constant not added again
# Usage: Rscript --no-init-file dirichlet.R
K <- 20; n <- 200; th <- 10; S <- 40; tiny <- .Machine$double.xmin
prob <- function(mu, sd, keep) { e <- c(-Inf, keep[-1] - 0.5, Inf); diff(pnorm(e, mu, sd)) }   # tails pooled in the end bins
fl <- function(p, a) (p + a) / (1 + NCOL(rbind(p)) * a)   # a vector, or one sample per row
draw <- function(p) t(replicate(S, { g <- rgamma(length(p), n * th * p); x <- g / sum(g); x[x < tiny] <- tiny; x / sum(x) }))
fit <- function(x, a, keep) {
  sl <- colSums(log(x))
  f <- function(q) { al <- n * exp(q[3]) * fl(prob(q[1], exp(q[2]), keep), a)
    -(S * (lgamma(sum(al)) - sum(lgamma(al))) + sum((al - 1) * sl)) }
  o <- nlminb(c(10.3, log(1.7), log(5)), f, lower = c(5, log(0.5), log(1e-3)), upper = c(15, log(5), log(1e6)))
  c(mean = o$par[1], sd = exp(o$par[2]), theta = exp(o$par[3]))
}
one <- function(a, keep, reps = 60) {
  p0 <- prob(10, 1.5, keep); p <- fl(p0, a)
  R <- replicate(reps, { x0 <- draw(p0); x1 <- draw(p)
    c(before = fit(fl(x0, a), a, keep), again = fit(fl(x1, a), a, keep), as_drawn = fit(x1, a, keep), zero = mean(x1 <= 2 * tiny)) })
  list(R = R, p = p)
}
set.seed(1)
cat("Truth: mean 10, SD 1.500, theta 10.0. Means over 60 data sets (standard error of theta)\n")
for (pooled in c(FALSE, TRUE)) for (a in c(1e-8, 1e-3)) {
  keep <- if (pooled) 7:13 else 1:K; z <- one(a, keep); m <- rowMeans(z$R); se <- apply(z$R, 1, sd) / sqrt(ncol(z$R))
  cat(sprintf("\n%s, a = %g: smallest concentration n theta p = %.2g; drawn cells raised to the smallest double: %.1f%%\n",
    if (pooled) "tails pooled (7 bins)" else "empty tails (20 bins)", a, min(n * th * z$p), 100 * m[["zero"]]))
  for (r in c("before", "again", "as_drawn")) cat(sprintf("  %-9s mean %6.3f  SD %.3f  theta %6.2f (%.2f)\n", r, m[[paste0(r, ".mean")]], m[[paste0(r, ".sd")]], m[[paste0(r, ".theta")]], se[[paste0(r, ".theta")]]))
}
cat("\nWhen is theta recovered? Empty tails, rule as_drawn, by the concentration of an empty bin (n theta a):\n")
for (ca in c(1e-4, 5e-4, 1e-3, 2e-3, 5e-3, 1e-2, 2e-2, 0.1, 1)) { a <- ca / (n * th); z <- one(a, 1:K, 40); m <- rowMeans(z$R); se <- apply(z$R, 1, sd) / sqrt(40)
  cat(sprintf("  %6g: raised cells %5.1f%%  as_drawn theta %6.2f (%.2f) SD %.3f | before theta %6.2f SD %.3f | again theta %6.2f SD %.3f\n", ca, 100 * m[["zero"]],
    m[["as_drawn.theta"]], se[["as_drawn.theta"]], m[["as_drawn.sd"]], m[["before.theta"]], m[["before.sd"]], m[["again.theta"]], m[["again.sd"]])) }
