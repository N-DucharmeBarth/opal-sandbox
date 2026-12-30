# Index residuals of 0.2.4 against exact values where the mean bends sharply (found in the review of #300, 2026-12-25). Needs opal 0.2.4 installed and its test file test-osa-random-effects.R; adapt the two paths.
.libPaths(c("/tmp/claude-0/s/758324008892/scratchpad/lib393",.libPaths())); library(testthat); library(opal)
ex <- parse("/tmp/claude-0/s/758324008892/scratchpad/o393/tests/testthat/test-osa-random-effects.R")
for (e in ex) if (is.call(e) && identical(e[[1]], as.name("<-"))) try(eval(e, globalenv()), silent=TRUE)
u <- seq(-12,12,length.out=400001); w<-dnorm(u); w<-w/sum(w)
ex1 <- function(y,curve,sd) qnorm(sum(w*pnorm(y,curve(u),sd)))
run <- function(lab,curve,sd) for (z in c(0,.5,1,-1,1.9)) { y <- uniroot(function(y) ex1(y,curve,sd)-z,c(-6,14),tol=1e-10)$root; r <- index_toy(y,sd,1,curve=curve); cat(lab,"sd",sd,"exact",z,"0.2.4:",round(r$residual,3),r$reason,"\n") }
c1 <- function(u) log(0.2+0.8*exp(1.4*u)); run("log(.2+.8exp(1.4u))",c1,.02); run("log(.2+.8exp(1.4u))",c1,.2)
c2 <- function(u) log(0.2+0.8*exp(0.6*u)); run("log(.2+.8exp(.6u))",c2,.02); run("log(.2+.8exp(.6u))",c2,.1)
