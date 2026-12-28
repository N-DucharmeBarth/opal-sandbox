library(RTMB)
# counts: binomial of 20 with logit u; the density is NaN when the count is 8 (a failed inner search)
run<-function(bad){ y<-c(10,10)
 d<-function(x,k,u){ q<-lgamma(21)-lgamma(x+1)-lgamma(21-x)+x*log(plogis(u))+(20-x)*log(plogis(-u)); if(k==2) q<-q+sqrt(abs(x-bad)-0.5)*1e-9; q}
 f<-function(p){ y<-OBS(y); u<-p$u; r<- -dnorm(u,0,1,log=TRUE)
  if(inherits(y,"osa")) {for(k in 1:2) r<-r-d(y@x[k],k,u)*y@keep[k,1]} else for(k in 1:2) r<-r-d(y[k],k,u); r+p$b^2}
 o<-MakeADFun(f,list(u=0,b=0),random="u",silent=TRUE); o$fn()
 oneStepPredict(o,observation.name="y",method="oneStepGeneric",discrete=TRUE,range=c(0,21),adaptive=FALSE,ytol=25,maxit=21,trace=FALSE) }
print(run(-50)); print(try(run(8))); 
