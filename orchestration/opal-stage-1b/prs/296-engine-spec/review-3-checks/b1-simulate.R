# Usage: Rscript --no-init-file <this file>
# Review 3, B1: density of random vectors before / after use, with a deviation map that has
# a fixed row (r0) and shared rows, random initial-age deviations, and pinned elements of z.
suppressMessages(library(RTMB))
n <- 8; A <- 4
M <- matrix(0, n, 5); M[cbind(c(1, 2, 4, 5, 6, 7, 8), c(1, 2, 3, 3, 4, 5, 5))] <- 1   # row 3 fixed, 4-5 and 7-8 shared
r0 <- replace(numeric(n), 3, 0.4); b <- rowSums(M^2)
set.seed(1); dat <- list(y = rnorm(n))
eng <- function(where) function(p) {
  getAll(dat, p); y <- OBS(y); "[<-" <- ADoverload("[<-"); s <- exp(ls)
  dz <- function() -sum(dnorm(z, 0, s, log = TRUE)); d0 <- function() -sum(dnorm(z0, 0, s, log = TRUE))
  nll <- 0
  if (where != "z after") nll <- nll + dz()
  if (where != "z0 after") nll <- nll + d0()
  rdev <- r0 + c(M %*% z)
  N <- sum(exp(m + z0 - 0.5 * s^2)); pred <- numeric(n)
  for (i in 1:n) { N <- 0.7 * N + exp(m + rdev[i] - b[i] * 0.5 * s^2); pred[i] <- log(N) }
  if (where == "z after") nll <- nll + dz()
  if (where == "z0 after") nll <- nll + d0()
  REPORT(rdev); nll - sum(dnorm(y, pred, 0.2, log = TRUE))
}
par <- list(z = rep(0.1, 5), z0 = rep(0, A), m = 0, ls = log(0.6))
for (w in c("both before", "z after", "z0 after")) {
  o <- MakeADFun(eng(w), par, random = c("z", "z0"), silent = TRUE); f <- o$fn(o$par)
  cat(sprintf("%-12s fn %.10f  simulate(): %s\n", w, f, tryCatch({ s <- o$simulate(); "works" }, error = function(e) paste("ERROR", conditionMessage(e)))))
}
o <- MakeADFun(eng("both before"), par, random = c("z", "z0"), silent = TRUE); invisible(o$fn(o$par))
R <- replicate(4000, { s <- o$simulate(); c(sd = unlist(s[c("z", "z0")]), y = s$y) })
cat("sd by element of z, z0 (0.6):", round(apply(R[1:9, ], 1, sd), 3), "\n")
cat("cor(y4, y5):", round(cor(R["y4", ], R["y5", ]), 2), "\n")
# pinned by a map inside a random vector (a phase, a profile)
mp <- list(z = factor(c(1, 2, NA, 4, 5)))
o <- MakeADFun(eng("both before"), par, map = mp, random = c("z", "z0"), silent = TRUE); invisible(o$fn(o$par))
cat("z[3] pinned at 0.1 by the map; simulate() draws z[3]:", paste(round(replicate(4, o$simulate()$z[3]), 3), collapse = " "), "\n")
# two elements of z tied by the map (legacy preset: M is the identity and ties stay in the map)
mp <- list(z = factor(c(1, 2, 3, 3, 4))); o <- MakeADFun(eng("both before"), par, map = mp, random = c("z", "z0"), silent = TRUE); invisible(o$fn(o$par))
cat("z[3], z[4] tied by the map; drawn:", paste(replicate(3, paste(round(o$simulate()$z[3:4], 3), collapse = "/")), collapse = "  "), "\n")
# the same model with the pinned value moved to r0 and its density kept as a term on r0
eng2 <- function(p) { getAll(dat, p); y <- OBS(y); "[<-" <- ADoverload("[<-"); s <- exp(ls)
  nll <- -sum(dnorm(z, 0, s, log = TRUE)) - sum(dnorm(z0, 0, s, log = TRUE)) - dnorm(0.1, 0, s, log = TRUE)
  rdev <- r0 + M[, 3] * 0.1 + c(M[, -3] %*% z); N <- sum(exp(m + z0 - 0.5 * s^2)); pred <- numeric(n)
  for (i in 1:n) { N <- 0.7 * N + exp(m + rdev[i] - b[i] * 0.5 * s^2); pred[i] <- log(N) }
  nll - sum(dnorm(y, pred, 0.2, log = TRUE)) }
o1 <- MakeADFun(eng("both before"), par, map = list(z = factor(c(1, 2, NA, 4, 5))), random = c("z", "z0"), silent = TRUE)
p2 <- par; p2$z <- par$z[-3]; o2 <- MakeADFun(eng2, p2, random = c("z", "z0"), silent = TRUE)
cat("pinned column in z against value in r0 with its density: Laplace objective", o1$fn(o1$par), o2$fn(o2$par), " gradient difference", max(abs(o1$gr(o1$par) - o2$gr(o2$par))), "\n")
