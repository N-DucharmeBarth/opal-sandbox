# Gemini B1: where the density of a random vector stands decides whether simulate() works.
# ENGINE-SPEC 4.2: densities of z and of the initial-age deviations before the walk.
# Usage: Rscript --no-init-file simulate-order.R
suppressMessages(library(RTMB))
n <- 6; A <- 4                                       # steps, initial ages
M <- diag(n)
set.seed(1)
dat <- list(y = rnorm(n, 0, 1))
engine <- function(first) function(p) {
  getAll(dat, p); y <- OBS(y)
  densities <- function() -sum(dnorm(z, 0, 0.6, log = TRUE)) - sum(dnorm(z0, 0, 0.6, log = TRUE))
  nll <- if (first) densities() else 0
  rdev <- c(M %*% z)                                 # r0 + M z
  N <- sum(exp(m + z0))                              # initial numbers
  pred <- numeric(n)
  "[<-" <- ADoverload("[<-")
  for (i in seq_len(n)) { N <- 0.7 * N + exp(m + rdev[i]); pred[i] <- log(N) }
  if (!first) nll <- densities()
  nll - sum(dnorm(y, pred, 0.2, log = TRUE))
}
par <- list(z = rep(0, n), z0 = rep(0, A), m = 0)
fn <- NULL
for (first in c(FALSE, TRUE)) {
  o <- MakeADFun(engine(first), par, random = c("z", "z0"), silent = TRUE)
  fn[as.character(first)] <- o$fn(o$par)
  s <- tryCatch({ a <- o$simulate(); sprintf("works, sd of z %.2f, sd of y %.2f", sd(a$z), sd(a$y)) },
                error = function(e) paste("ERROR:", conditionMessage(e)))
  cat(if (first) "densities before the walk:" else "densities after the walk: ", s, "\n")
}
cat("same Laplace objective:", all.equal(fn[[1]], fn[[2]]), "\n")
o <- MakeADFun(engine(TRUE), par, random = c("z", "z0"), silent = TRUE)
r <- replicate(2000, unlist(o$simulate()[c("z", "z0")]))
cat(sprintf("2000 simulations: sd of z %.3f, of z0 %.3f (0.6)\n", sd(r[1:n, ]), sd(r[-(1:n), ])))
