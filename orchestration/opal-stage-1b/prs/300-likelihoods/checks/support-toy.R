suppressMessages(library(RTMB))
# Two samples of 20 fish, one random effect; the inner search fails at the count `bad` of the second.
mk<-function(bad=NULL,ob=10,su=1){ y<-c(10,ob); f<-function(p){ y<-OBS(y); nll<- -dnorm(p$u,0,su,log=TRUE)-sum(dbinom(y,20,plogis(p$u),log=TRUE)); if(!is.null(bad)&&inherits(y,"osa")) nll<-nll+1e-9*sqrt(abs(y@x[2]-bad)-0.5); nll}; o<-MakeADFun(f,list(u=0),random="u",silent=TRUE); o$fn(); o}
q<-function(o,...) suppressWarnings(tryCatch(oneStepPredict(o,"y",method="oneStepGeneric",discrete=TRUE,subset=2,conditional=1,trace=FALSE,seed=1L,...),error=function(e) list(Fx=NaN)))
d<-function(ob,bad) {a<-q(mk(bad,ob),range=c(0,21),adaptive=FALSE,ytol=25)$Fx; b<-q(mk(bad,ob),discreteSupport=0:20)$Fx; r<-q(mk(bad,ob),discreteSupport=0:20,reverse=TRUE)$Fx; c(a,b,r)}
ex<-function(ob){f<-sapply(0:20,function(k) integrate(function(u) dnorm(u)*dbinom(10,20,plogis(u))*dbinom(k,20,plogis(u)),-9,9,rel.tol=1e-10)$value); sum(f[0:ob+1])/sum(f)}
cat("no failure: walk, support, reversed",d(10,NULL),"integration",ex(10),"\n")
for(b in c(10,9,11,5,15,0,20)) cat("failure at",b,"walk",d(10,b)[1],"support",d(10,b)[2],"reversed",d(10,b)[3],"\n")
# beta-binomial: a dip between the ends (counts less probable than both neighbours' sides)
gap<-function(a,b,n){l<-lchoose(n,0:n)+lbeta(0:n+a,n-0:n+b)-lbeta(a,b); s<-sign(diff(l)); s<-s[s!=0]; any(diff(s)>0)}
g<-expand.grid(a=c(1e-6,.01,.3,.7,.99,1,1.01,1.3,1.7,2,5,50),b=c(1e-6,.01,.3,.7,.99,1,1.01,1.3,1.7,2,5,50),n=c(2,5,30,300,3000)); g$gap<-mapply(gap,g$a,g$b,g$n)
cat("shapes with a dip:",sum(g$gap),"of",nrow(g),"| largest a + b among them",max((g$a+g$b)[g$gap]),"| largest min(a,b), max(a,b)",max(pmin(g$a,g$b)[g$gap]),max(pmax(g$a,g$b)[g$gap]),"\n")
# how much an end check would miss at a dip
a<-b<-.01; n<-300; f<-exp(lchoose(n,0:n)+lbeta(0:n+a,n-0:n+b)-lbeta(a,b)); cat("shapes 0.01, 300 fish: P(0)",f[1],"P(100)",f[101],"P(300)",f[301],"\n")
