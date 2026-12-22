.libPaths(c("/tmp/claude-0/s/758324008892/scratchpad/memchk/lib-combo",.libPaths())); suppressMessages(library(opal)); set.seed(1)
S<-opal:::sel_double_normal; n<-28; x<-1:n; s<-sd(x); m<-mean(x)
g<-function(lo,hi,pk,N=4000){ z<-numeric(N); for(i in 1:N){hwy<-runif(2,lo,hi)*4/sqrt(log(2)); c<-log(hwy^2/s^2); a<-(runif(1,pk[1],pk[2])*n-m)/s; p<-c(a,runif(1,-7,2),c,runif(1,-7,0),runif(1,-7,3)); z[i]<-max(abs(S(x,p)-S(x/4,p)))}; c(quantile(z,c(.5,.95)),max=max(z))}
r<-rbind("halfwidth 1.5-3 yr, peak middle"=g(1.5,3,c(.25,.7)),"1-1.5 yr, peak middle"=g(1,1.5,c(.25,.7)),"0.4-1 yr, peak middle"=g(.4,1,c(.25,.7)),"1.5-3 yr, peak in last 10%"=g(1.5,3,c(.9,1)))
print(signif(r,2))
