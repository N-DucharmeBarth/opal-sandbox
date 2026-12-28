suppressMessages({library(RTMB);library(RTMBdist)}); source("osa-distributions.R")
K <- 8; p <- dnorm(1:K,4,1.6); p <- p/sum(p); th <- 20; al <- th*p; N <- 40
set.seed(1); X <- t(replicate(12,{g<-rgamma(K,al); as.vector(rmultinom(1,N,g/sum(g)))}))
# exact: sequential beta-binomials; for multinomial binomials
bb <- function(x,n,a,b) exp(lchoose(n,x)+lbeta(x+a,n-x+b)-lbeta(a,b))
ex <- function(x,dm){ n<-N; o<-matrix(NA,K-1,2); for(j in 1:(K-1)){ rest<-if(dm) sum(al[(j+1):K]) else sum(p[(j+1):K]); s<-0:n
  pr <- if(dm) bb(s,n,al[j],rest) else dbinom(s,n,p[j]/(p[j]+rest)); o[j,]<-c(sum(pr[s<x[j]]),sum(pr[s<=x[j]])); n<-n-x[j]}; o}
run <- function(dm,...){ xv<-as.vector(t(X)); f<-function(q){xv<-OBS(xv); nl<-0
   for(i in 1:nrow(X)){o<-xv[(i-1)*K+1:K]; nl<-nl- if(dm) .opal_ddirmult(o,N,exp(q$l)*p,log=TRUE) else dmultinom(o,N,p+0*q$l,log=TRUE)}; nl+ (q$l-log(th))^2*1e6}
  o<-MakeADFun(f,list(l=log(th)),silent=TRUE); invisible(o$fn())
  pick<-rep(c(rep(TRUE,K-1),FALSE),nrow(X))
  r<-suppressWarnings(oneStepPredict(o,observation.name="xv",method="oneStepGeneric",discrete=TRUE,subset=which(pick),trace=FALSE,seed=1,...)); u<-pnorm(r$residual)
  E<-do.call(rbind,lapply(1:nrow(X),function(i) ex(X[i,],dm))); out<- !is.finite(r$residual)| u<E[,1]-.01 | u>E[,2]+.01
  c(n=length(u),notfinite=sum(!is.finite(r$residual)),outside=sum(out),mean=round(mean(r$residual[is.finite(r$residual)]),2),sd=round(sd(r$residual[is.finite(r$residual)]),2))}
for(dm in c(FALSE,TRUE)){cat(if(dm)"DM" else "multinomial","\n"); print(rbind(range0Inf=run(dm,range=c(0,Inf)),support=run(dm,discreteSupport=0:N)))}
