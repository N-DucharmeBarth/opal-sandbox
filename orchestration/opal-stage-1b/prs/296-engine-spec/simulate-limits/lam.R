suppressMessages(library(RTMB))
# second density on a random vector in simulate(): error? then with the value kept apart
f <- function(two) function(p){ z<-p$z; nl <- -sum(dnorm(z,0,.6,log=TRUE)); if(two) nl <- nl - sum(dnorm(z,0.1,1,log=TRUE)); y <- OBS(y); nl - sum(dnorm(y,z,.2,log=TRUE)) }
y <- c(.1,.3,-.2)
for(two in c(FALSE,TRUE)){ o <- MakeADFun(f(two),list(z=rep(0,3)),random="z",silent=TRUE); cat(two, tryCatch({o$simulate();"works"},error=function(e) conditionMessage(e)),"\n")}
# multinomial with weight lambda: draw n*lambda fish and divide by lambda, refit with lambda
set.seed(1); p0 <- dnorm(1:15,8,2); p0 <- p0/sum(p0); n <- 200; lam <- .25
fit <- function(x,l) {nll<-function(t){p<-dnorm(1:15,t[1],exp(t[2]));p<-p/sum(p);-l*sum(x*log(p+1e-300))}; o<-optim(c(7,log(2.5)),nll,hessian=TRUE,method="BFGS"); c(o$par[1],sqrt(solve(o$hessian)[1,1]))}
r1 <- t(replicate(400,fit(as.vector(rmultinom(1,n,p0)),lam))); r2 <- t(replicate(400,fit(as.vector(rmultinom(1,n*lam,p0))/lam,lam)))
cat("unweighted draw: SD of estimates",sd(r1[,1]),"reported SE",mean(r1[,2]),"\nweighted draw:   SD of estimates",sd(r2[,1]),"reported SE",mean(r2[,2]),"\n")
