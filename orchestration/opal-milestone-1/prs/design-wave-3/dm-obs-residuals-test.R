.libPaths(c("memchk/lib-mrg",.libPaths())); suppressMessages({library(RTMB);library(RTMBdist);library(opal)})
b <- 80:119; pr <- function(m,s){p <- pnorm(b+1,m,s)-pnorm(b,m,s); p/sum(p)}
# SS3: SS_miscfxn.tpl Comp_logL_Dirichlet, SS_objfunc.tpl (gammln terms), SS_prelim.tpl offset_l. obs, exp proportions
ss3 <- function(N,A,obs,exp) -( lgamma(N+1)-sum(lgamma(1+N*obs)) + lgamma(A)-lgamma(N+A) + sum(lgamma(N*obs+A*exp))-sum(lgamma(A*exp)) )
osa <- opal:::.opal_ddirmult
dens <- function(x,size,alpha){            # proposal
  if(inherits(x,c("osa","simref"))) return(osa(x,size,alpha,log=TRUE))
  lgamma(size+1)+lgamma(sum(alpha))-lgamma(size+sum(alpha))+sum(lgamma(x+alpha)-lgamma(alpha)-lgamma(x+1)) }
set.seed(3); rdm <- function(N,th){g<-rgamma(40,th*pr(100,4)); as.vector(rmultinom(1,N,g/sum(g)))}
mk <- function(xm,nv,random=NULL){ xv <- as.vector(t(xm)); k <- nrow(xm)
 f <- function(p){ xv <- OBS(xv); pp <- pr(p$m,exp(p$ls)); pp <- (pp+1e-8)/(1+40e-8); al <- exp(p$lt)*pp; nl <- 0
  for(i in 1:k) nl <- nl-dens(xv[(i-1)*40+1:40],nv[i],al); REPORT(al); nl}
 MakeADFun(f,list(m=100,ls=log(4),lt=log(30)),silent=TRUE)}

al <- 30*(pr(100,4)+1e-8)/(1+40e-8)
run <- function(S1,lab,...){q <- mk(S1,rowSums(S1)); invisible(capture.output(q$fn(q$par)))
last <- as.vector(apply(S1,1,function(x) {e<-rev(cumsum(rev(x)))==0; e[40]<-TRUE; e})); pick <- which(!last)
r <- suppressWarnings(oneStepPredict(q,observation.name="xv",method="oneStepGeneric",discrete=TRUE,subset=pick,trace=FALSE,seed=1,...)); z<-r$residual; g<-is.finite(z)
ex <- unlist(lapply(1:nrow(S1),function(i){x<-S1[i,];z<-opal:::.opal_composition_pit(x,al/sum(al),3L,sum(al)); e<-rev(cumsum(rev(x)))==0; e[40]<-TRUE; z[!e]})); cc<-as.vector(t(S1))[pick]
cat(lab,": n",length(z)," not finite",sum(!g)," mean",round(mean(z[g]),3)," SD",round(sd(z[g]),3)," vs exact at bins >5 fish, correlation",round(cor(z[g&cc>5],ex[g&cc>5]),4),"\n")}
W <- t(replicate(20,rdm(60,30)))
run(W,"whole, range 0 to Inf (opal today)",range=c(0,Inf))
run(W,"whole, whole-number support 0 to n ",discreteSupport=0:60)
Fr <- W*.93; Fr[Fr>0]<-pmax(.05,Fr[Fr>0]+runif(sum(Fr>0),-.3,.3))
R1 <- t(apply(Fr,1,function(x) opal:::.opal_integerize_composition(x,sum(x))$counts))
run(R1,"fractions made whole for residuals ",discreteSupport=0:70)
