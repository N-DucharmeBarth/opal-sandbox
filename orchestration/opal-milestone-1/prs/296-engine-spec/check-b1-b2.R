suppressMessages(library(RTMB))
M <- diag(3); f <- function(late) function(p){ z <- p$z; if(!late) nl <- -sum(dnorm(z,0,.6,log=TRUE)); r <- M %*% z; if(late) nl <- -sum(dnorm(z,0,.6,log=TRUE)); nl + sum((p$m - r)^2) }
for(l in c(TRUE,FALSE)){o <- MakeADFun(f(l),list(z=rep(0,3),m=0),random="z",silent=TRUE); cat("B1 density", if(l) "after" else "before","the walk: simulate ->",tryCatch({o$simulate();"works"},error=function(e) paste("ERROR",conditionMessage(e))),"\n")}
cap1 <- function(h,e){hc <- 1-e*RTMB::logspace_add((1-h)/e,log(2)); (hc+1e-12)/(h+1e-12)}
cap2 <- function(h,e){hl <- 1-e*log(2); 1/(1+e*RTMB::logspace_add(0,(h/hl-1)/e))}
for(e in c(.001,.02,.05)) for(h in c(0,1e-13,1e-10,.5,.95,1,1e17)) cat(sprintf("B2 eps %.3f h %8.1e  spec cap %.10g  reciprocal %.10g  h*cap %.6g\n",e,h,cap1(h,e),cap2(h,e),h*cap2(h,e)))
