library(RTMB)

osa <- function(fail, ...) {
  y <- c(10, 10)
  f <- function(p) {
    y <- OBS(y)
    nll <- -dnorm(p$u, 0, 1, log = TRUE) - sum(dbinom(y, 20, plogis(p$u), log = TRUE))
    if (fail && inherits(y, "osa")) nll <- nll + 1e-9 * sqrt(y@x[2] - 8.5)
    nll
  }
  obj <- MakeADFun(f, list(u = 0), random = "u", silent = TRUE)
  obj$fn()
  oneStepPredict(obj, "y", method = "oneStepGeneric", discrete = TRUE,
                 range = c(0, 20), trace = FALSE, ...)$residual[2]
}

print(osa(fail = FALSE))  # -0.0938557
print(osa(fail = TRUE))  # -0.2821266, no warning
print(osa(fail = TRUE, splineApprox = FALSE))  # NaN

y <- c(3, 3)
f <- function(p) {
  y <- OBS(y)
  -sum(dnorm(p$u, 0, 1, log = TRUE)) - sum(dpois(y, p$u^2, log = TRUE))
}
obj <- MakeADFun(f, list(u = c(1, 1)), random = "u", silent = TRUE)
obj$fn()
oneStepPredict(obj, "y", method = "oneStepGeneric", discrete = TRUE,
               range = c(0, Inf), trace = FALSE)$residual[1]  # 1.57183

g0 <- RTMB:::oneStepPredict_patch; src <- deparse(g0); i <- grep("spline <- splinefun(slice[[1]]", src, fixed=TRUE); stopifnot(length(i)==1)
src <- append(src, c("if (anyNA(slice[[2]]))","    warning(\"Observation \", index, \": integration stopped at \",","            paste(slice[[1]][is.na(slice[[2]])], collapse = \" and \"),","            \", where the objective is not finite.\")"), i-1); g <- eval(parse(text=src)); environment(g) <- environment(g0); assignInNamespace("oneStepPredict_patch", g, "RTMB")
cat("repaired\n"); print(osa(TRUE)); print(osa(FALSE)); print(oneStepPredict(obj,"y",method="oneStepGeneric",discrete=TRUE,range=c(0,Inf),trace=FALSE)$residual)
