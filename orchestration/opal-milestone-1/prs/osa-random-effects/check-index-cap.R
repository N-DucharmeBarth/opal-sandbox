suppressMessages(library(RTMB))
z <- c(0,1,-2,3,3.5,4,-4,5,6,8)
f <- function(p){ y <- OBS(y); -sum(dnorm(y, p$m, 0.2, log=TRUE)) - dnorm(p$m,0,1e-4,log=TRUE) }
y <- 0.2*z; o <- MakeADFun(f, list(m=0), silent=TRUE); invisible(o$fn())
r <- function(...) suppressWarnings(oneStepPredict(o, observation.name="y", method="oneStepGeneric", discrete=FALSE, trace=FALSE, ...))$residual
print(round(rbind(exact=z, today=r(range=c(-Inf,Inf)), ytol50=r(range=c(-Inf,Inf),ytol=50), ytol100=r(range=c(-Inf,Inf),ytol=100)),2))
