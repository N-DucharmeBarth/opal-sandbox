# Gemini S1: one flat vector of composition observations, marked once with OBS(),
# records holding positions into it. Usage: Rscript --no-init-file flat-obs.R
suppressMessages({library(RTMB); library(RTMBdist)})
set.seed(1); p0 <- c(.1, .2, .3, .4)
dat <- list(comp_obs = c(rmultinom(1, 30, p0), rmultinom(1, 40, p0), { g <- rgamma(4, 50 * p0); g / sum(g) }),
            records = list(1:4, 5:8, 9:12), n = c(30, 40, 50))
f <- function(where) function(p) {
  getAll(dat, p); nll <- -sum(dnorm(z, 0, 0.3, log = TRUE))
  if (where == "once") comp_obs <- OBS(comp_obs)
  for (i in seq_along(records)) {
    x <- comp_obs[records[[i]]]; if (where == "per record") x <- OBS(x)
    pr <- exp(c(b, 0) + z[i] * (1:4) / 4); pr <- pr / sum(pr)
    nll <- nll - (if (i < 3) dmultinom(x, prob = pr, size = n[i], log = TRUE) else ddirichlet(x, n[i] * pr, log = TRUE))
  }
  nll
}
par <- list(b = c(-1, -.5, 0), z = numeric(3))
for (w in c("per record", "once")) cat("OBS()", w, ":", tryCatch({
  o <- MakeADFun(f(w), par, random = "z", silent = TRUE); s <- o$simulate()$comp_obs
  paste("fn", format(o$fn(o$par)), "| simulated totals", paste(tapply(s, rep(1:3, each = 4), sum), collapse = ", "))
}, error = function(e) paste("ERROR", conditionMessage(e))), "\n")
o <- MakeADFun(f("once"), par, random = "z", silent = TRUE); invisible(o$fn(o$par))
r <- function(sub, d) oneStepPredict(o, observation.name = "comp_obs", method = "oneStepGeneric", discrete = d, subset = sub,
  range = if (d) c(0, Inf) else c(0, 1), trace = FALSE, seed = 1)$residual
cat("residuals, multinomial records:", format(r(c(1:3, 5:7), TRUE), digits = 3), "\nresiduals, Dirichlet record:  ", format(r(9:11, FALSE), digits = 3), "\n")
