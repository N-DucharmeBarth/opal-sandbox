# Is method = "cdf" right for ordinary residuals? One observation y ~ N(u, sd), u ~ N(0, 1):
# exact residual y / sqrt(1 + sd^2). RTMB of renv.lock (2.0).
library(RTMB)
one <- function(z, sd, ...) {
  dat <- list(y = z * sqrt(1 + sd^2))
  y <- dat$y
  f <- function(p) { y <- OBS(y); -dnorm(p$u, p$m, 1, log = TRUE) - dnorm(y, p$u, sd, log = TRUE) }
  obj <- MakeADFun(f, list(u = 0, m = 0), random = "u", map = list(m = factor(NA)), silent = TRUE)
  oneStepPredict(obj, observation.name = "y", discrete = FALSE, seed = NULL, trace = FALSE, ...)$residual
}
out <- expand.grid(z = c(-3, -1, 0.5, 1, 3), sd = c(0.02, 0.1, 0.2, 0.5, 1))
for (i in seq_len(nrow(out))) {
  out$cdf[i] <- one(out$z[i], out$sd[i], method = "cdf")
  out$generic[i] <- one(out$z[i], out$sd[i], method = "oneStepGeneric")
}
print(round(out, 4)); print(packageVersion("RTMB"))
