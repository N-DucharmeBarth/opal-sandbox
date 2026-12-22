library(RTMB)
f <- function(p) { getAll(p)
  cat("class(r):", class(r), " length(r[1]):", length(r[1]), " length(exp(r[1])):", length(exp(r[1])), "\n")
  x <- numeric(3); x[1] <- exp(r[1])          # use before dnorm, as in opal's dynamics
  -sum(dnorm(r, 0, 1, log = TRUE)) }
obj <- MakeADFun(f, list(r = rep(0, 3)), random = "r", silent = TRUE)
cat("-- simulate() --\n"); print(tryCatch(obj$simulate(), error = function(e) conditionMessage(e)))
g <- function(p) { getAll(p); nll <- -sum(dnorm(r, 0, 1, log = TRUE)); x <- numeric(3); x[1] <- exp(r[1]); nll }
obj2 <- MakeADFun(g, list(r = rep(0, 3)), random = "r", silent = TRUE)
cat("-- simulate(), dnorm first --\n"); set.seed(1); print(obj2$simulate())
