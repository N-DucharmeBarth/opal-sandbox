suppressMessages({library(RTMB);library(RTMBdist)}); source("osa-distributions.R")
bb <- function(x,n,a,b) exp(lchoose(n,x)+lbeta(x+a,n-x+b)-lbeta(a,b))
run <- function(K,N,th,seed=1){ p<-dnorm(1:K,K/2,K/5); p<-p/sum(p); al<-th*p; set.seed(seed)
 X<-t(replicate(12,{g<-rgamma(K,al); as.vector(rmultinom(1,N,g/sum(g)))}))
 E<-do.call(rbind,lapply(1:12,function(i){n<-N;x<-X[i,];t(sapply(1:(K-1),function(j){s<-0:n;pr<-bb(s,n,al[j],sum(al[(j+1):K]));r<-c(sum(pr[s<x[j]]),sum(pr[s<=x[j]]));n<<-n-x[j];r}))}))
 xv<-as.vector(t(X)); f<-function(q){xv<-OBS(xv);nl<-0;for(i in 1:12)nl<-nl-.opal_ddirmult(xv[(i-1)*K+1:K],N,exp(q$l)*p,log=TRUE);nl+(q$l-log(th))^2*1e6}
 o<-MakeADFun(f,list(l=log(th)),silent=TRUE);invisible(o$fn());pick<-which(rep(c(rep(TRUE,K-1),FALSE),12))
 r<-suppressWarnings(oneStepPredict(o,observation.name="xv",method="oneStepGeneric",discrete=TRUE,subset=pick,trace=FALSE,seed=1,range=c(0,Inf)))$residual;u<-pnorm(r)
 c(K=K,N=N,theta=th,n=length(u),blank=sum(!is.finite(r)),outside=sum(!is.finite(r)|u<E[,1]-.01|u>E[,2]+.01))}
print(rbind(run(8,40,20),run(8,40,200),run(8,40,2000),run(8,200,20),run(8,200,200),run(8,200,2000),run(15,100,50)))
