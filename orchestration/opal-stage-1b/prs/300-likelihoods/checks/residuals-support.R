suppressMessages(library(RTMB))
src <- deparse(RTMB:::oneStepPredict_patch); env <- environment(RTMB:::oneStepPredict_patch)
i <- grep("newobj$fn(observation(k, y))", src, fixed = TRUE); src[i] <- sub("newobj$fn(observation(k, y))", "{.GlobalEnv$n_f <- .GlobalEnv$n_f + 1L; newobj$fn(observation(k, y))}", src[i], fixed = TRUE)
p <- deparse(TMB::tmbprofile); j <- grep("y <- try(f.original(x)", p, fixed = TRUE); stopifnot(length(j) == 1); p[j] <- paste(".GlobalEnv$n_w <- .GlobalEnv$n_w + 1L;", p[j])
tp <- eval(parse(text = p)); environment(tp) <- asNamespace("TMB"); assignInNamespace("tmbprofile", tp, "TMB")
g <- eval(parse(text = src)); e2 <- new.env(parent = env); e2$tmbprofile <- tp; environment(g) <- e2; assignInNamespace("oneStepPredict_patch", g, "RTMB")
f0 <- function(fail) { y <- c(10, 10); f <- function(p) { y <- OBS(y); nll <- -dnorm(p$u, 0, 1, log = TRUE) - sum(dbinom(y, 20, plogis(p$u), log = TRUE)); if (fail && inherits(y, "osa")) nll <- nll + 1e-9 * sqrt(abs(y@x[2] - 8) - 0.5); nll }
  o <- MakeADFun(f, list(u = 0), random = "u", silent = TRUE); invisible(o$fn()); o }
for (fail in c(FALSE, TRUE)) { o <- f0(fail)
 run <- function(lab, ...) { n_f <<- n_w <<- 0L; w <- NULL; r <- withCallingHandlers(try(oneStepPredict(o, "y", method = "oneStepGeneric", discrete = TRUE, subset = 2, conditional = 1, trace = FALSE, ...), silent = TRUE), warning = function(x) { w <<- conditionMessage(x); invokeRestart("muffleWarning") })
  cat("fail", fail, lab, "| walk", n_w, "direct", n_f, "| residual", if (is.data.frame(r)) r$residual else as.character(r), "Fx", if (is.data.frame(r)) r$Fx, "|", w, "\n") }
 run("walk (today)", range = c(0, 21), adaptive = FALSE, ytol = 25)
 run("splineApprox FALSE, 0-20", range = c(0, 20), splineApprox = FALSE)
 run("splineApprox FALSE, 3-17", range = c(3, 17), splineApprox = FALSE)
 run("discreteSupport 0-20", discreteSupport = 0:20)
 run("discreteSupport 3-17", discreteSupport = 3:17) }
o <- f0(FALSE); r <- oneStepPredict(o, "y", method = "oneStepGeneric", discrete = TRUE, subset = 2, conditional = 1, trace = FALSE, discreteSupport = c(3L, 10L, 17L))
cat("ends only: density at 3 and 17 against 10:", exp(r$nll - r$nlcdf.lower) - 1, exp(r$nll - r$nlcdf.upper), "\n")
full <- sapply(c(3, 10, 17), function(k) integrate(function(u) dnorm(u) * dbinom(10, 20, plogis(u)) * dbinom(k, 20, plogis(u)), -9, 9)$value); cat("integration:", full[c(1, 3)] / full[2], "\n")
