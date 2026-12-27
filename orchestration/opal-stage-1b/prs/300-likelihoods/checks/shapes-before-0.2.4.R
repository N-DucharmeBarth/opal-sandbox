# #300, SF-1: can opal 0.2.4 give a finite wrong residual by taking the shapes of the
# Dirichlet-multinomial at the random effects fitted to all data? Its own function
# .opal_osa_composition() on the toy model of Gemini's case 2 (the first and third sample as
# Dirichlet-multinomials with a concentration of 1e7, all but multinomial).
# Rscript --no-init-file shapes-before-0.2.4.R <directory of opal 0.2.4>
suppressMessages(pkgload::load_all(commandArgs(TRUE)[1], quiet = TRUE))
x <- rbind(c(970, 15, 15), c(90, 0, 10), c(30, 485, 485))
size <- c(1000, 100, 1000)
conc <- c(1e7, 1, 1e7)
share <- function(u, i) {
  "c" <- RTMB::ADoverload("c")
  y <- switch(i, c(exp(u), 1, 1), c(exp(11 * u), 1, 1), c(1, exp(-u), exp(-u)))
  y / sum(y)
}
flat <- as.numeric(t(x))
obj <- RTMB::MakeADFun(function(p) {
  flat <- flat
  flat <- RTMB::OBS(flat)
  out <- -RTMB::dnorm(p$u, 0, 3, log = TRUE) + p$fixed^2
  for (i in 1:3) {
    out <- out - .opal_ddirmult(flat[3 * i - 2:0], size[i], conc[i] * share(p$u, i), log = TRUE)
  }
  out
}, list(u = 0, fixed = 0), random = "u", silent = TRUE)
obj$fn()
u <- obj$env$last.par.best[["u"]]
rows <- lapply(1:3, function(i) list(family = 3L, include = TRUE, observation_index = 3 * i - 2:0,
  observed = x[i, ], predicted = share(u, i), concentration = conc[i], lambda = 1))
cat("fitted u", u, "\n")
# The residual of a count is a random point in its range: ten draws.
z <- vapply(1:10, function(seed) {
  set.seed(seed)
  .opal_osa_composition(obj, "flat", rows, c(1, 2, 4, 5, 7, 8))$residual[4]
}, 1)
cat("sample 2, bin 2, ten draws:", round(sort(z), 2), "\n")
grid <- seq(-15, 15, length.out = 60001)
log_beta <- function(y, n, a, b) lchoose(n, y) + lbeta(y + a, n - y + b) - lbeta(a, b)
part <- function(i, bin) t(vapply(grid, function(u) {
  a <- conc[i] * share(u, i)
  c(a[bin], sum(a[-seq_len(bin)]))
}, numeric(2)))
w <- dnorm(grid, 0, 3, log = TRUE)
for (s in list(c(1, 1), c(1, 2), c(2, 1))) {
  a <- part(s[1], s[2])
  w <- w + log_beta(x[s[1], s[2]], sum(x[s[1], s[2]:3]), a[, 1], a[, 2])
}
w <- exp(w - max(w))
a <- part(2, 2)
p0 <- sum(w * exp(log_beta(0, 10, a[, 1], a[, 2]))) / sum(w)
cat("sample 2, bin 2: exact P(X = 0)", p0, ", so an exact residual is at most", qnorm(p0), "\n")
