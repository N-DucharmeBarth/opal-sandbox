suppressMessages(library(RTMB))
y <- c(.1,.3,-.2)
g <- function(mode) function(p){ z<-p$z; nl <- -sum(dnorm(z,0,.6,log=TRUE))
 w <- if(mode=="orig") p$z else z            # orig: read the parameter again, as evaluate_priors() does
 nl <- nl - sum(dnorm(w,0.1,1,log=TRUE)); REPORT(z); y<-OBS(y); nl - sum(dnorm(y,z,.2,log=TRUE)) }
for(m in c("orig","same")){ o<-MakeADFun(g(m),list(z=rep(0,3)),random="z",silent=TRUE)
 cat(m, tryCatch({z<-replicate(4000,o$simulate()$z); sprintf("works, mean %.3f sd %.3f (first density 0, 0.6; product %.3f, %.3f)",mean(z),sd(z),.1/(1+1/.36),1/sqrt(1+1/.36))},error=function(e) conditionMessage(e)),"\n")}
