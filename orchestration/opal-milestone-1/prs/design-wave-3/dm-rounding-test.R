b <- 80:119; pr <- function(m,s){p <- pnorm(b+1,m,s)-pnorm(b,m,s); p/sum(p)}
int <- function(p,n){s <- floor(n+.5); x <- p/sum(p)*s; k <- floor(x); r <- s-sum(k); if(r>0){o <- order(-(x-k),seq_along(k))[seq_len(r)]; k[o] <- k[o]+1}; k}
# X: matrix obs x bin; joint fit of mean, sd, log theta (theta total concentration), nsamp per data set
nll <- function(q,X,a){p <- pr(q[1],exp(q[2])); p <- (p+a)/(1+40*a); al <- pmax(exp(q[3])*p,1e-300); A <- sum(al); n <- rowSums(X)
 -(sum(lgamma(A)-lgamma(n+A)) + sum(colSums(lgamma(sweep(X,2,al,"+")))-nrow(X)*lgamma(al)))}
fit <- function(X,a){X <- X[rowSums(X)>0,,drop=FALSE]; o <- nlminb(c(100,log(4),log(100)),nll,X=X,a=a,lower=c(85,log(.3),-2),upper=c(115,log(30),12)); c(exp(o$par[2]),exp(o$par[3]))}
rdm <- function(N,th){p <- pr(100,4); if(is.finite(th)){g <- rgamma(40,th*p); p <- g/sum(g)}; as.vector(rmultinom(1,N,p))}
set.seed(1); reps <- 40; ns <- 50
go <- function(lab,N,neff,th,a=1e-8){r <- replicate(reps,{X <- t(replicate(ns,rdm(N,th))); P <- X/N; A <- (P+a)/(1+40*a)
 c(fit(t(apply(A,1,int,n=neff)),a), fit(A*neff,a), fit(P*neff,a))}); m <- apply(r,1,median); s <- apply(r,1,mean); se <- apply(r,1,sd)/sqrt(reps)
 cat(sprintf("%-18s n %4d floor %g | today %.2f (%.3g) | unrounded, floor on data %.2f (%.3g) | unrounded, no floor on data %.2f (%.3g) se %.3f\n",lab,neff,a,s[1],m[2],s[3],m[4],s[5],m[6],se[5]))}
a <- commandArgs(TRUE)[1]
if(a=="1") for(n in c(5,20,200)) go("real, th=30",n,n,30)
if(a=="2") for(n in c(5,20,200)) go("scaled, multinom",1000,n,Inf)
if(a=="3") for(n in c(5,20,200)) go("scaled, th=30",1000,n,30)
if(a=="4") for(n in c(20,200)) go("real, th=30",n,n,30,1e-3)
