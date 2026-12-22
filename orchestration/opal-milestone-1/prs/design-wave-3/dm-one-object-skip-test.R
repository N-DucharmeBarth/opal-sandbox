.libPaths(c("memchk/lib-mrg",.libPaths())); suppressMessages({library(RTMB);library(RTMBdist);library(opal)})
b <- 80:119; pr <- function(m,s){p <- pnorm(b+1,m,s)-pnorm(b,m,s); p/sum(p)}
# SS3: SS_miscfxn.tpl Comp_logL_Dirichlet, SS_objfunc.tpl (gammln terms), SS_prelim.tpl offset_l. obs, exp proportions
ss3 <- function(N,A,obs,exp) -( lgamma(N+1)-sum(lgamma(1+N*obs)) + lgamma(A)-lgamma(N+A) + sum(lgamma(N*obs+A*exp))-sum(lgamma(A*exp)) )
osa <- opal:::.opal_ddirmult
SKIP <- TRUE; dens <- function(x,size,alpha,x0){ A0 <- sum(alpha)            # proposal
  if(inherits(x,"simref")) return(RTMBdist::ddirmult(x,floor(size+.5),alpha,log=TRUE)); if(inherits(x,"osa")) return(osa(x,size,alpha,log=TRUE))
  { k <- if(SKIP) which(x0>0) else seq_along(x); lgamma(size+1)+lgamma(A0)-lgamma(size+A0)+sum(lgamma(x[k]+alpha[k])-lgamma(alpha[k])-lgamma(x[k]+1)) } }
set.seed(3); rdm <- function(N,th){g<-rgamma(40,th*pr(100,4)); as.vector(rmultinom(1,N,g/sum(g)))}
mk <- function(xm,nv,random=NULL){ xv <- as.vector(t(xm)); k <- nrow(xm)
 f <- function(p){ xv <- OBS(xv); pp <- pr(p$m,exp(p$ls)); pp <- (pp+1e-8)/(1+40e-8); al <- exp(p$lt)*pp; nl <- 0
  for(i in 1:k) nl <- nl-dens(xv[(i-1)*40+1:40],nv[i],al,xm[i,]); REPORT(al); nl}
 MakeADFun(f,list(m=100,ls=log(4),lt=log(30)),silent=TRUE)}

W <- t(replicate(50,rdm(100,30))); Fr <- W; Fr[W>0] <- W[W>0]+runif(sum(W>0),-.3,.3); n <- rowSums(Fr)
SKIP<-FALSE; oa <- mk(Fr,n); SKIP<-TRUE; o <- mk(Fr,n); cat('skip against all cells: objective',o$fn(o$par)-oa$fn(oa$par),' gradient',max(abs(o$gr(o$par)-oa$gr(oa$par))),'\n'); invisible(capture.output(f <- nlminb(o$par,o$fn,o$gr))); cat("one object, fractional data: fit code",f$convergence,"SD",round(exp(f$par[2]),3),"theta",round(exp(f$par[3]),1),"\n")
s <- replicate(60,matrix(o$simulate(f$par)$xv,40)); cat("simulate from the SAME object: whole",all(s==round(s)),"| totals are the rounded sizes",all(apply(s,3,colSums)==floor(n+.5)),"\n")
r <- sapply(1:30,function(k){X<-t(s[,,k]);q<-mk(X,rowSums(X));invisible(capture.output(g<-nlminb(q$par,q$fn,q$gr)));exp(g$par[2:3])}); cat("refit simulated: SD",round(mean(r[1,]),3),"theta",round(median(r[2,]),1),"\n")

set.seed(9); a <- o$simulate(f$par)$xv; set.seed(9); b2 <- oa$simulate(f$par)$xv; cat("simulated data identical with and without the skip:",identical(as.numeric(a),as.numeric(b2)),"\n")
