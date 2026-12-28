# Legacy preset: a deviation shared by m steps, counted m times. b and the draws of simulate().
suppressMessages(library(RTMB)); s <- .6; m <- 4; y <- 0
f <- function(form) function(p){ z<-p$z; ns<-exp(p$ls)
 if(form=="copies"){ nl <- -dnorm(z,0,ns,log=TRUE); z<-p$z; nl <- nl+(m-1)*(0.5*log(2*pi)+log(ns)+0.5*z^2/ns^2) }
 else { nl <- -dnorm(z,0,ns/sqrt(m),log=TRUE); z<-p$z; nl <- nl+(m-1)*(0.5*log(2*pi)+log(ns))+0.5*log(m) }
 REPORT(z); y<-OBS(y); nl-dnorm(y,z,.2,log=TRUE) }
y <- .3
o <- lapply(c("copies","one"),function(k) MakeADFun(f(k),list(z=0,ls=log(s)),random="z",silent=TRUE)); names(o)<-c("copies","one")
cat("Laplace objective",sapply(o,function(x)x$fn(log(.7))),"gradient",sapply(o,function(x)x$gr(log(.7))),"\n")
for(k in names(o)){ o[[k]]$fn(log(s)); set.seed(1); z<-replicate(20000,o[[k]]$simulate()$z); cat(k,"SD of draws",sd(z),"(sigma/sqrt(m) =",s/sqrt(m),") mean of exp(z - b s^2/2): b=1",mean(exp(z-s^2/2)),"b=1/m",mean(exp(z-s^2/2/m)),"\n")}
