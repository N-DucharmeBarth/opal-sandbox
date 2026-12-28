suppressMessages(library(RTMB))
bin <- function(x, u) lgamma(21) - lgamma(x + 1) - lgamma(21 - x) + x * u - 20 * log(1 + exp(u))
make <- function(at, obs) { y <- c(10, obs); f <- function(p) { y <- OBS(y); u <- p$u
  nll <- -dnorm(u, 0, 1, log = TRUE) - sum(dbinom(y, 20, plogis(u), log = TRUE))
  if (length(at) && inherits(y, "osa")) for (a in at) nll <- nll + 1e-9 * sqrt(abs(y@x[2] - a) - 0.5)
  nll }
  o <- MakeADFun(f, list(u = 0), random = "u", silent = TRUE); invisible(o$fn()); o }
ask <- function(o, ...) { r <- NULL; out <- capture.output(r <- suppressWarnings(oneStepPredict(o, "y", method = "oneStepGeneric", discrete = TRUE, subset = 2, conditional = 1, range = c(0, 21), adaptive = FALSE, ytol = 25, maxit = 22, trace = FALSE, ...))); list(r = r, out = out) }
for (obs in c(10, 3)) { ref <- ask(make(NULL, obs))$r; for (at in list(NULL, obs, obs - 1, obs + 1, obs + 5, 0, 20)) { o <- make(at, obs); a <- try(ask(o), silent = TRUE); b <- try(ask(o, tra = 2), silent = TRUE)
  if (inherits(b, "try-error")) { cat("obs", obs, "fail at", at, "| error:", substr(b, 1, 90), "\n"); next }
  cat("obs", obs, "fail at", if (is.null(at)) "-" else at, "| residual", a$r$residual, "with trace", b$r$residual, "right", ref$residual, "| NA lines", sum(grepl("y is NA", b$out)), "| printed", length(b$out), "\n") } }
print(head(ask(make(8, 10), tra = 2)$out, 12)); print(tail(ask(make(8, 10), tra = 2)$out, 5))
# continuous, as the index
y <- c(0.3, 0.2); f <- function(p) { y <- OBS(y); n <- -dnorm(p$u, 0, 1, log = TRUE) - sum(dnorm(y, p$u, 1, log = TRUE)); if (inherits(y, "osa")) n <- n + 1e-9 * sqrt(y@x[2] + 0.8); n }
o <- MakeADFun(f, list(u = 0), random = "u", silent = TRUE); invisible(o$fn())
w <- capture.output(r <- oneStepPredict(o, "y", method = "oneStepGeneric", discrete = FALSE, trace = TRUE, tra = 2)); print(r); print(grep("NA|^[0-9]+$", w, value = TRUE))
