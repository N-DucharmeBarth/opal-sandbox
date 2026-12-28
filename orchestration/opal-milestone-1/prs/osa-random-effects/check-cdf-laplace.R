# P(Y<=y), Y=u+e, u~N(0,1), e~N(0,sd). Laplace over u of exp(log dnorm(u)+log Phi((y-u)/sd)), as cdf method does (both tails, normalised)
lap <- function(y, sd, s) { f <- function(u) -(dnorm(u,log=TRUE)+pnorm(s*(y-u)/sd,log.p=TRUE))
  o <- optimize(f, c(-10,10), tol=1e-12); u<-o$minimum; z<-s*(y-u)/sd; r<-exp(dnorm(z,log=TRUE)-pnorm(z,log.p=TRUE))
  h <- 1 + r*(z+r)/sd^2; exp(-f(u))*sqrt(2*pi/h) }
for (sd in c(.02,.2,.5,1,3)) for (r in c(.5,1)) { y <- r*sqrt(1+sd^2); a<-lap(y,sd,1); b<-lap(y,sd,-1)
 cat(sprintf("sd %.2f exact %.1f  cdf-laplace (one tail) %.2f  (normalised) %.2f\n", sd, r, qnorm(min(a,1)), qnorm(a/(a+b)))) }
