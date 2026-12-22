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
W <- t(replicate(50,rdm(100,30)))
cat("1 SS3 formula minus opal, whole fish, same constant on the prediction only:\n"); al <- 30*(pr(100,4)+1e-8)/(1+40e-8)
print(max(abs(apply(W,1,function(x) ss3(100,30,x/100,al/30) + osa(x,100,al,log=TRUE)))))
Fr <- W*0.137; nF <- rowSums(Fr); o <- mk(Fr,nF)
cat("2 fractional data marked OBS: tape minus SS3 formula", o$fn(o$par)-sum(sapply(1:50,function(i) ss3(nF[i],30,Fr[i,]/nF[i],al/30))),"\n")
h<-1e-5; num <- sapply(1:3,function(j){d<-replace(rep(0,3),j,h);(o$fn(o$par+d)-o$fn(o$par-d))/(2*h)}); cat("  gradient:",signif(as.vector(o$gr(o$par)),6)," numerical:",signif(num,6),"  Hessian finite:",all(is.finite(o$he(o$par))),"\n")
cat("  RTMBdist density as it is, outside the tape:", tryCatch(RTMBdist::ddirmult(Fr[1,],nF[1],al,log=TRUE),error=function(e) conditionMessage(e)),"\n")
fit <- nlminb(o$par,o$fn,o$gr); cat("  fit converged:",fit$convergence,"\n")
o <- mk(W,rowSums(W)); sims <- replicate(200,matrix(o$simulate(o$par)$xv,40)); cat("3 simulate: whole",all(sims==round(sims))," totals",unique(as.vector(apply(sims,3,colSums)))," mean length",round(sum(apply(sims,1,sum)*(b+.5))/sum(sims),2)," expected",round(sum(pr(100,4)*(b+.5)),2),"\n")
S1 <- t(sims[,,1]); est <- replicate(1,0); r <- sapply(1:40,function(i){X<-t(sims[,,i]); q<-mk(X,rowSums(X)); f<-nlminb(q$par,q$fn,q$gr); exp(f$par[2:3])}); cat("  refit of 40 simulated data sets: SD",round(mean(r[1,]),3)," theta",round(median(r[2,]),1)," (true 4, 30)\n")
S1 <- t(sims[,1:12,2]); q <- mk(S1,rowSums(S1)); q$fn(q$par)
cc <- as.vector(t(S1)); last <- as.vector(apply(S1,1,function(x) {e<-rev(cumsum(rev(x)))==0; e[40]<-TRUE; e})); pick <- which(!last)
t0<-system.time(z <- tryCatch(oneStepPredict(q,observation.name="xv",method="oneStepGeneric",discrete=TRUE,range=c(0,Inf),subset=pick,trace=FALSE,seed=1)$residual,error=function(e) conditionMessage(e)))
if(is.character(z)) cat("4",z,"\n") else {if(length(z)!=length(pick)) z<-z[pick]; cat("4 residuals from the OBS tape: n",length(z)," finite",all(is.finite(z))," mean",round(mean(z),3)," SD",round(sd(z),3)," normal test p",round(shapiro.test(z)$p.value,2)," s",t0[3],"\n")}
pit <- function(X,n,al) unlist(lapply(1:nrow(X),function(i){x<-X[i,];z<-opal:::.opal_composition_pit(x,al/sum(al),3L,sum(al)); e<-rev(cumsum(rev(x)))==0; e[40]<-TRUE; z[!e]}))
int <- function(x,n) opal:::.opal_integerize_composition(x,n)$counts
z <- pit(t(matrix(sims[,,1:20],40)),100,al); cat("5 opal's own residuals, whole fish: SD",round(sd(z),3)," mean",round(mean(z),3),"\n")
