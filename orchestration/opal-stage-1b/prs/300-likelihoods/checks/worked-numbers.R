# The examples of Q1 and Q3.
# Q1: the concentration (n theta) that one sample with an empty fifth bin supports.
log_density <- function(x, p, A) lgamma(A) - sum(lgamma(A * p)) + sum((A * p - 1) * log(x))
best <- function(x, p) {
  exp(optimize(function(l) log_density(x, p, exp(l)), c(-5, 12), maximum = TRUE)$maximum)
}
expected <- c(0.10, 0.33, 0.41, 0.155, 0.005)
observed <- c(0.10, 0.35, 0.40, 0.15, 0)
for (a in c(1e-3, 1e-5, 1e-8)) {
  add <- function(p) (p + a) / (1 + 5 * a)
  cat("add_to_comp", a, ": best concentration", round(best(add(observed), add(expected))), "\n")
}
pool <- function(p) c(p[1:3], p[4] + p[5])
cat("last two bins pooled:", round(best(pool(observed), pool(expected))), "\n")
cat("residual of an empty bin, share 1e-8 expected and put in, concentration 100:",
    round(qnorm(pbeta(1e-8, 100 * 1e-8, 100 * (1 - 1e-8))), 2), "\n")

# Q3: residuals with lambda 0.25 ignored and followed.
cat("index, SD 0.2, deviation 0.4:", 0.4 / 0.2, "and", 0.4 / (0.2 / sqrt(0.25)), "\n")
z <- function(n, share, p) (n * share - n * p) / sqrt(n * p * (1 - p))
cat("multinomial, 30 of 100 fish where 20 are expected:", z(100, 0.3, 0.2), "and",
    z(25, 0.3, 0.2), "\n")
