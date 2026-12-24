suppressMessages(library(RTMB))
z <- c(0,1,2,3,3.5,4,5,6,8,-5)
f <- function(p){ y <- OBS(y); -sum(dnorm(y, p$m+p$u, 1, log=TRUE)) - sum(dnorm(p$u,0,1e-3,log=TRUE)) - dnorm(p$m,0,1e-3,log=TRUE)}
y <- z; o <- MakeADFun(f, list(m=0,u=rep(0,length(z))), random="u", silent=TRUE); o$fn()
r <- function(...) round(suppressWarnings(oneStepPredict(o,"y",method="oneStepGeneric",discrete=FALSE,trace=FALSE,...))$residual,3)
print(rbind(exact=z, today=r(), ytol50=r(ytol=50)))
